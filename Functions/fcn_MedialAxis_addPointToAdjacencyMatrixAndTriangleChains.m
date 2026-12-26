function [adjacency_matrix, triangle_chains, nodes, point_closest_tri, point_closest_node] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains(point_xy, adjacency_matrix, triangle_chains, nodes, xcc, ycc, max_side_lengths_per_tri, options)
% fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains
%
% This function is useful for adding arbitrary points (such as a start or finish)
% to the medial axis graph (composed of an adjacency matrix and the
% triangle_chains structure describing the edges).  The function places a node at
% the nearest point on the medial axis to the arbitrary point.  I.e., the closest
% edge to the new point is identified and a node is placed along that edge such
% that it is closest along the existing edge to the new point.
% This node can then be attached to the arbitrary point via a straight line which
% extends normally from the medial axes.  This creates a scenario where, if the
% vehicle starts at the new point, it can drive straight to the new node
% in the shortest distance possible to center in the corridor and route along
% medial axes.
%
%
% FORMAT:
%
%       [adjacency_matrix, triangle_chains, nodes, point_closest_tri, point_closest_node] = ...
%           fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains(...
%           point_xy, adjacency_matrix, triangle_chains, nodes, xcc, ...
%           ycc, max_side_lengths_per_tri, (FigNum=figNum))
%
% INPUTS:
%
%    Useful variables for inputs: N - number of nodes, M - number of edges, P_M - number of triangles
%       in the Mth edge, Q - number of triangles in the triangulation.
%
%    point_xy: 1x2 double of the xy coordinates of the point to add to the medial axis graph
%
%    adjacency_matrix: Like the visibility graph but rather than indicating 2 nodes are visible,
%       it indicates 2 nodes are connected by an edge.
%       This an NxN matrix where N is the number of nodes in the map.
%       A 1 is in position i,j if node j is visible from point i.  0 otherwise.
%
%    triangle_chains: an Mx5 cell array with a row for each edge in the medial axis graph.  The first
%      column contains an int for the node ID for the start of the chain.  The second is the end node.
%      The third column is a 1xP_M array of integers representing IDs of the triangles whose circumcenters
%      form the "chain of triangles" connecting the two nodes. P_M can be different for each row, M.
%      The 4th column contains the estimated corridor width (the minimum lateral free space a vehicle
%      would have when routing down the edge) and the 5th column contains the length of the edge.
%
%    nodes: a Nx1 array of integers.  The integers are the IDs of the triangles that are 3-connected,
%      i.e., their circumcenters are nodes in the medial axis graph.  The position in the nodes array
%      is the node ID and the value is the triangle ID.  E.g., if nodes(10)=146, then the 10th node
%      in the adjacency_matrix and triangle_chains struct is the 146th triangle in
%      the Delaunay triangulation.
%
%    xcc: Qx1 array of doubles.  The x positions of the circumcenters of the triangles.
%
%    ycc: Qx1 array of doubles.  The y positions of the circumcenters of the triangles.
%
%    max_side_lengths_per_tri: a Qx1 array of doubles.  The double is the length of the longest
%      side of each triangle.
%
%
%    (OPTIONAL INPUTS, given as Name=Value pairs)
%
%    FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%    Useful variables for outputs: N - number of nodes, M - number of edges, P_M - number of triangles
%       in the Mth edge, Q - number of triangles in the triangulation.
%
%    adjacency_matrix: same as the input but with an additional row and column for the added node
%
%    triangle_chains: same as the input but with 4 additional tri chains to connect the added node
%      which will be midway along an existing edge, the original 2 ends of that edge. I.e., if the
%      nearest edge to new point k is edge i-j, tri chains will be added for:
%        - i-k
%        - k-j
%        - k-i
%        - j-k
%      If the point is closest to an existing node, nothing is added and that node is returned.
%
%    nodes: same as the input but with an additional triangle added as a node, selected such that
%      it is added along an existing edge at the location on the
%      medial axis graph closest to the arbitrary point.
%
%    point_closest_tri: the ID of the triangle whose circumcenter is closest to the input point
%
%    point_closest_node: the ID of the new node added to be is closest to the input point
%
%
% DEPENDENCIES:
%
%    fcn_MedialAxis_plotGraph
%
% EXAMPLES:
%
%    See the script: script_test_fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains
%    for a full test suite. Documents/medial_axis_planning.pptx has a flow
%    chart of the planner.
%
% This function was written Spring 2024 by Steve Harnett
% Questions or comments? contact sjharnett@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2024, Spring by Steve Harnett
% -- first write of function
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed bug B009: a point closest to an existing node made a second node of
%   % the same triangle, and the planner stopped with an error
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved from BoundedAStar to the MedialAxis repo
% - In the IVSG template's form: input checks by MATLAB's own functions, fast
%   % mode, and one plot, asked for with FigNum. Plot labels name no units

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)

% Declare the inputs. This block only names the inputs and sets the option
% defaults. The real input checks are in the gated section below, which can be
% skipped with FigNum=-1 or with the MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS
% environment variable.
arguments
    point_xy
    adjacency_matrix
    triangle_chains
    nodes
    xcc
    ycc
    max_side_lengths_per_tri
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS");
    MATLABFLAG_MEDIALAXIS_FLAG_DO_DEBUG = getenv("MATLABFLAG_MEDIALAXIS_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_MEDIALAXIS_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_MEDIALAXIS_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS);
    end
end

% flag_do_debug = 1;

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
    debug_figNum = 999978; %#ok<NASGU>
else
    debug_figNum = []; %#ok<NASGU>
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 0==flag_max_speed
    if flag_check_inputs
        if ~isnumeric(point_xy) || ~isequal(size(point_xy),[1 2]) || any(~isfinite(point_xy))
            error('MedialAxis:addPointToAdjacencyMatrixAndTriangleChains:badPoint','point_xy must be one point, [x y].');
        end
        fcn_INTERNAL_checkGraph(adjacency_matrix, triangle_chains, nodes, xcc, ycc);
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed) && ~isempty(options.FigNum)
    figNum = options.FigNum;
    flag_do_plots = 1;
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% don't want to look at all triangles in constrained triangulation, TR as not all of them are medial axis edges
tris_in_graph = unique([triangle_chains{:,3}]');
% find distance from arbitrary point to circumcenters of all triangles in graph
point_delta_from_all_tris = point_xy - [xcc(tris_in_graph), ycc(tris_in_graph)];
point_dist_from_all_tris = (point_delta_from_all_tris(:,1).^2 + point_delta_from_all_tris(:,2).^2).^0.5;
[~, point_closest_tri_loc] = min(point_dist_from_all_tris); % find closest circumcenter
point_closest_tri = tris_in_graph(point_closest_tri_loc); % note the closest triangle circumcenter
% find which chains the closest tri is in (should really only be 2)
idx_chains_containing_point = [];
for i = 1:(size(triangle_chains,1))
    % pop off a triangle chain
    chain_of_note = triangle_chains{i,3};
    if ismember(point_closest_tri, chain_of_note)
        idx_chains_containing_point = [idx_chains_containing_point i];
    end
end
existing_node = find(nodes == point_closest_tri,1);
if ~isempty(existing_node)
    % the closest triangle is a node already: there is nothing to add
    point_closest_node = existing_node;
else
    % make point closest tri a node
    nodes = [nodes; point_closest_tri];
    point_closest_node = find(nodes == point_closest_tri);
    % make a new adjacency matrix row and column for the point triangle
    adjacency_matrix = [adjacency_matrix, zeros(size(adjacency_matrix,2),1); zeros(1,size(adjacency_matrix,1)+1)];
    for i = 1:length(idx_chains_containing_point)
        % pop off the triangle chain containing the point triangle
        first_node = triangle_chains{idx_chains_containing_point(i),1};
        last_node = triangle_chains{idx_chains_containing_point(i),2};
        chain_of_note = triangle_chains{idx_chains_containing_point(i),3};
        % find where the point triangle is in the chain
        point_tri_location = find(chain_of_note == point_closest_tri);
        % make two new chains from beginning to point tri and point tri to end
        first_chain = chain_of_note(1:point_tri_location);
        last_chain = chain_of_note(point_tri_location:end);
        triangle_chains{end+1,1} = first_node;
        triangle_chains{end,2} = point_closest_node;
        triangle_chains{end,3} = first_chain;
        triangle_chains{end,4} = min(max_side_lengths_per_tri(first_chain)); % add min corridor width
        % the cumulative length of all the distance between circumcenters is the triangle chain length
        delta_x_and_y = diff([xcc(first_chain) ycc(first_chain)]);
        triangle_chain_length = sum(sqrt(sum(delta_x_and_y.*delta_x_and_y,2)));
        triangle_chains{end,5} = triangle_chain_length;
        triangle_chains{end+1,1} = point_closest_node;
        triangle_chains{end,2} = last_node;
        triangle_chains{end,3} = last_chain;
        triangle_chains{end,4} = min(max_side_lengths_per_tri(last_chain)); % add min corridor width
        % the cumulative length of all the distance between circumcenters is the triangle chain length
        delta_x_and_y = diff([xcc(last_chain) ycc(last_chain)]);
        triangle_chain_length = sum(sqrt(sum(delta_x_and_y.*delta_x_and_y,2)));
        triangle_chains{end,5} = triangle_chain_length;
        % add the new chains to adjacency
        adjacency_matrix(point_closest_node,point_closest_node) = 1;
        adjacency_matrix(first_node,point_closest_node) = 1;
        adjacency_matrix(point_closest_node,last_node) = 1;
    end
end

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots

    axesHandle = fcn_MedialAxis_plotGraph(triangle_chains, nodes, xcc, ycc, FigNum=figNum);
    title(axesHandle,'Medial axis graph with the added point');
    closest_xy = [xcc(point_closest_tri) ycc(point_closest_tri)];
    plot(axesHandle,[point_xy(1) closest_xy(1)],[point_xy(2) closest_xy(2)],'r.-','MarkerSize',20,'LineWidth',2,'DisplayName','The point, joined to the graph');
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_checkGraph
function fcn_INTERNAL_checkGraph(adjacency_matrix, triangle_chains, nodes, xcc, ycc)
% Stops with an error if the parts of a medial axis graph do not fit together
numNodes = numel(nodes);
if ~(isnumeric(adjacency_matrix) || islogical(adjacency_matrix)) || ~isequal(size(adjacency_matrix),[numNodes numNodes])
    error('MedialAxis:addPointToAdjacencyMatrixAndTriangleChains:badGraph','adjacency_matrix must be square, with one row per entry of nodes.');
end
if ~iscell(triangle_chains) || size(triangle_chains,2)<3
    error('MedialAxis:addPointToAdjacencyMatrixAndTriangleChains:badGraph','triangle_chains must be a cell array of at least 3 columns.');
end
if ~isnumeric(xcc) || ~isnumeric(ycc) || numel(xcc)~=numel(ycc)
    error('MedialAxis:addPointToAdjacencyMatrixAndTriangleChains:badGraph','xcc and ycc must be numbers, one of each per triangle.');
end
end % Ends fcn_INTERNAL_checkGraph
