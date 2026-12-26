function [adjacency_matrix, cgraph, all_pts, start, finish, best_chain_idx_matrix] = fcn_MedialAxis_makeCostGraphAndAllPoints(adjacency_matrix, triangle_chains, nodes, xcc, ycc, start_closest_tri, start_closest_node, finish_closest_tri, finish_closest_node, w, min_corridor_width, denylist_route_chain_ids, options)
% fcn_MedialAxis_makeCostGraphAndAllPoints
%
% This function turns the medial axis graph (the adjacency matrix and triangle chains
% structure) into a cost graph (cgraph) and all points table (all_pts) for use in
% planning with Astar or Bounded Astar
%
%
% FORMAT:
%
%       [adjacency_matrix, cgraph, all_pts, start, finish, best_chain_idx_matrix] = ...
%           fcn_MedialAxis_makeCostGraphAndAllPoints(...
%           adjacency_matrix, triangle_chains, nodes, xcc, ycc, ...
%           start_closest_tri, start_closest_node, finish_closest_tri, ...
%           finish_closest_node, w, min_corridor_width, ...
%           denylist_route_chain_ids, (FigNum=figNum))
%
% INPUTS:
%
%    Useful variables for inputs: N - number of nodes, M - number of edges, P_M - number of triangles
%       in the Mth edge, Q - number of triangles in the triangulation.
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
%    start_closest_tri: the ID of the triangle whose circumcenter is closest to the start point
%
%    start_closest_node: the ID of the new node added to be is closest to the start point
%
%    finish_closest_tri: the ID of the triangle whose circumcenter is closest to the finish point
%
%    finish_closest_node: the ID of the new node added to be is closest to the finish point
%
%    w: scalar relative weighting of cost function, cost = w*length_cost + (1-w)*corridor width
%
%    min_corridor_width: scalar value of the minimum allowable corridor width.  Edges (triangle chains)
%      that have a smaller estimated corridor width will be filtered out
%
%    denylist_route_chain_ids: array of the numbers of the rows of triangle_chains that a route
%       may not use, [] for none. This is useful for corridors used before, or found blocked.
%
%    (OPTIONAL INPUTS, given as Name=Value pairs)
%
%    FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%    adjacency_matrix: the input, without the edges that may not be used.
%       Like the visibility graph but rather than indicating 2 nodes are visible,
%       it indicates 2 nodes are connected by an edge.
%       This an NxN matrix where N is the number of nodes in the map.
%       A 1 is in position i,j if node j is visible from point i.  0 otherwise.
%
%    cgraph: the cost graph matrix. A cost matrix is an nxn matrix where n is
%      the number of points (nodes) in the map including the start and goal.
%      The value of element i-j is the cost of routing from i to j.
%
%    all_pts: the point matrix of all nodes that the planner can consider, except the start and finish where
%       each row is a single point vector (x,y,id)
%
%    start: the start point vector (x,y,id)
%
%    finish: the finish point matrix of all valid finishes where each row is a single finish point vector (x,y,id)
%
%    best_chain_idx_matrix: Like the visibility graph but rather than indicating 2 nodes are visible,
%       it indicates the best (lowest cost) triangle chain (edge) connecting 2 nodes.
%       This an NxN matrix where N is the number of nodes in the map.
%       A 12 is in position i,j if the best triangle chain to the node in nodes(j) from the node in
%       nodes(i) is located in triangle_chains{12,:}. The reason this matrix exists is because there
%       may be multiple triangle chains connecting the same two nodes in the medial axis graph (unlike
%       in the visibility graph) so the planner needs to evaluate the cost from i to j by looking
%       at the optimal cost available.
%
%
% DEPENDENCIES:
%
%    fcn_MedialAxis_plotGraph
%
% EXAMPLES:
%
%    See the script: script_test_fcn_MedialAxis_makeCostGraphAndAllPoints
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
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved from BoundedAStar to the MedialAxis repo
% - In the IVSG template's form: input checks by MATLAB's own functions, fast
%   % mode, and one plot, asked for with FigNum. Plot labels name no units
% - The header lists the inputs and the outputs in their right places

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)

% Declare the inputs. This block only names the inputs and sets the option
% defaults. The real input checks are in the gated section below, which can be
% skipped with FigNum=-1 or with the MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS
% environment variable.
arguments
    adjacency_matrix
    triangle_chains
    nodes
    xcc
    ycc
    start_closest_tri
    start_closest_node
    finish_closest_tri
    finish_closest_node
    w
    min_corridor_width
    denylist_route_chain_ids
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
        fcn_INTERNAL_checkGraph(adjacency_matrix, triangle_chains, nodes, xcc, ycc);
        if size(triangle_chains,2)<5
            error('MedialAxis:makeCostGraphAndAllPoints:badGraph','triangle_chains needs its columns 4 and 5, from fcn_MedialAxis_addCostsToTriangleChains.');
        end
        if ~isnumeric(w) || ~isscalar(w) || w<0 || w>1
            error('MedialAxis:makeCostGraphAndAllPoints:badOption','w must be one number from 0 to 1.');
        end
        if ~isnumeric(min_corridor_width) || ~isscalar(min_corridor_width) || isnan(min_corridor_width)
            error('MedialAxis:makeCostGraphAndAllPoints:badOption','min_corridor_width must be one number.');
        end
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

num_nodes = length(nodes);
all_pts = nan(num_nodes,3);
for i = 1:num_nodes
    if isnan(nodes(i))
        continue
    end
    all_pts(i,:) = [xcc(nodes(i)), ycc(nodes(i)), i]; % use the circumcenter of triangle node(i) as the position
end
%% form cost graph from triangle_chains
% cost is of the form: total cost = w*length + (1-w)*corridor_width
cgraph = nan(size(adjacency_matrix)); % initialize cgraph
% since there can be multiple chains between two nodes, we need to note which one we are using
best_chain_idx_matrix = nan(size(adjacency_matrix));
% for every one in the adjacency matrix, i.e., every connected pair of nodes
[r, c] = find((adjacency_matrix));
for i = 1:length(r)
    % if this is the self adjacent node...
    if r(i) == c(i)
        cgraph(r(i),c(i)) = 0; % it's always free to stay still
        continue
    end
    % find all the chains connecting r and c in adjacency that also meet minimum corridor width requirement
    idx_chain_rc = find([triangle_chains{:,1}]'== r(i) & [triangle_chains{:,2}]'== c(i) & [triangle_chains{:,4}]' > min_corridor_width);
    % also need to allow for filtering on banned chains
    % in case we want to not use triangle chains that were in previous routes or we noticed a route was blocked and want to manually denylist it
    idx_chain_rc = setdiff(idx_chain_rc, denylist_route_chain_ids);
    % if there are no matches meeting the start, goal, and min corridor width, set adjacency to zero and move on
    if isempty(idx_chain_rc)
        adjacency_matrix(r(i),c(i)) = 0;
        continue
    end
    % we want to only use the chain with the lowest total cost form r to c
    corridor_widths = [triangle_chains{idx_chain_rc, 4}]; % the corridor width of all valid chains
    lengths = [triangle_chains{idx_chain_rc, 5}]; % the length of all valid chains
    possible_costs = w*lengths + (1-w)*(corridor_widths).^(-1); % vectorized total cost (note we use inverse of width because width is good and length is bad)
    [min_cost, min_cost_location] = min(possible_costs); % the min cost is what we use as cost
    cgraph(r(i),c(i)) = min_cost;
    best_chain_idx_matrix(r(i),c(i)) = idx_chain_rc(min_cost_location); % need to remember which chain we want to use
end
%  set the start for the planner as the start node not the startxy
start = [xcc(start_closest_tri) ycc(start_closest_tri) start_closest_node];
finish = [xcc(finish_closest_tri) ycc(finish_closest_tri) finish_closest_node];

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
    title(axesHandle,'Medial axis graph: the corridors that can be planned through');
    [from_node, to_node] = find(adjacency_matrix & ~eye(num_nodes));
    leg_x = [all_pts(from_node,1) all_pts(to_node,1) nan(numel(from_node),1)]';
    leg_y = [all_pts(from_node,2) all_pts(to_node,2) nan(numel(from_node),1)]';
    plot(axesHandle,leg_x(:),leg_y(:),'-','Color',[0 0.6 0],'LineWidth',1.5,'DisplayName','Nodes joined by an open corridor');
    plot(axesHandle,start(1),start(2),'go','MarkerFaceColor','g','MarkerSize',9,'DisplayName','Start');
    plot(axesHandle,finish(1),finish(2),'rs','MarkerFaceColor','r','MarkerSize',9,'DisplayName','Finish');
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
    error('MedialAxis:makeCostGraphAndAllPoints:badGraph','adjacency_matrix must be square, with one row per entry of nodes.');
end
if ~iscell(triangle_chains) || size(triangle_chains,2)<3
    error('MedialAxis:makeCostGraphAndAllPoints:badGraph','triangle_chains must be a cell array of at least 3 columns.');
end
if ~isnumeric(xcc) || ~isnumeric(ycc) || numel(xcc)~=numel(ycc)
    error('MedialAxis:makeCostGraphAndAllPoints:badGraph','xcc and ycc must be numbers, one of each per triangle.');
end
end % Ends fcn_INTERNAL_checkGraph
