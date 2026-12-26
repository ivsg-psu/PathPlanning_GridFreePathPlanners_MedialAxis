function [triangle_chains, max_side_lengths_per_tri] = fcn_MedialAxis_addCostsToTriangleChains(triangle_chains, nodes, xcc, ycc, tr, shrunk_polytopes, flag_do_plot, options)
% fcn_MedialAxis_addCostsToTriangleChains
%
% This function appends triangle_chains data structure of the the medial axis graph
% (composed of an adjacency matrix and the triangle_chains structure describing
% the edges) so that the length and approximate corridor width of each edge (i.e., triangle chain)
% are included as a new 4th and 5th columns in the triangle_chains cell array
%
% FORMAT:
%
%       [triangle_chains, max_side_lengths_per_tri] = ...
%           fcn_MedialAxis_addCostsToTriangleChains(...
%           triangle_chains, nodes, xcc, ycc, tr, shrunk_polytopes, (FigNum=figNum))
%
% The older form, with a 1 or 0 by position after the last input for a plot or
% none (flag_do_plot), still works. It will be removed later.
%
% INPUTS:
%
%    Useful variables for inputs: N - number of nodes, M - number of edges, P_M - number of triangles
%       in the Mth edge, Q - number of triangles in the triangulation.
%
%    triangle_chains: an Mx3 cell array with a row for each edge in the medial axis graph.  The first
%      column contains an int for the node ID for the start of the chain.  The second is the end node.
%      The third column is a 1xP_M array of integers representing IDs of the triangles whose circumcenters
%      form the "chain of triangles" connecting the two nodes. P_M can be different for each row, M.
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
%    tr: Qx3 triangulation.  See: https://www.mathworks.com/help/matlab/ref/triangulation.html#d126e1402901
%
%    shrunk_polytopes: the polytope struct array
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
%    triangle_chains: an Mx5 cell array with a row for each edge in the medial axis graph.  The first
%      column contains an int for the node ID for the start of the chain.  The second is the end node.
%      The third column is a 1xP_M array of integers representing IDs of the triangles whose circumcenters
%      form the "chain of triangles" connecting the two nodes. P_M can be different for each row, M.
%      The 4th column contains the estimated corridor width (the minimum lateral free space a vehicle
%      would have when routing down the edge) and the 5th column contains the length of the edge.
%
%    max_side_lengths_per_tri: a Qx1 array of doubles.  The double is the length of the longest
%      side of each triangle.
%
%
% DEPENDENCIES:
%
%    fcn_MedialAxis_plotGraph
%
% EXAMPLES:
%
%    See the script: script_test_fcn_MedialAxis_addCostsToTriangleChains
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
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The color limits are given their axes, so they cannot change another figure
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved from BoundedAStar to the MedialAxis repo
% - In the IVSG template's form: input checks by MATLAB's own functions, fast
%   % mode, and one plot, asked for with FigNum. Plot labels name no units
% - The plot shows the corridor widths. fcn_MedialAxis_plotGraph shows the
%   % lengths too, with ColorBy='length'

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)

% Declare the inputs. This block only names the inputs and sets the option
% defaults. The real input checks are in the gated section below, which can be
% skipped with FigNum=-1 or with the MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS
% environment variable.
arguments
    triangle_chains
    nodes
    xcc
    ycc
    tr
    shrunk_polytopes
    flag_do_plot = [] % by position, as in older code: 1 to plot, 0 not to
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end

% The older form: a 1 asks for a plot, in a new figure
if isequal(flag_do_plot,1) && isempty(options.FigNum)
    newFigure = figure;
    options.FigNum = newFigure.Number;
elseif ~isempty(flag_do_plot) && ~isequal(flag_do_plot,0) && ~isequal(flag_do_plot,1)
    error('MedialAxis:addCostsToTriangleChains:badOption','flag_do_plot must be 1 or 0. Better: leave it out, and give FigNum.');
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
        if ~iscell(triangle_chains) || size(triangle_chains,2)<3
            error('MedialAxis:addCostsToTriangleChains:badGraph','triangle_chains must be a cell array of at least 3 columns.');
        end
        if ~isa(tr,'triangulation') || size(tr,1)~=numel(xcc) || numel(xcc)~=numel(ycc)
            error('MedialAxis:addCostsToTriangleChains:badGraph','tr must be a triangulation, with one entry of xcc and ycc per triangle.');
        end
        if ~isempty(shrunk_polytopes) && (~isstruct(shrunk_polytopes) || ~isfield(shrunk_polytopes,'vertices'))
            error('MedialAxis:addCostsToTriangleChains:badPolytopes','shrunk_polytopes must be a structure array with the field vertices, or [].');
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

% to get corridor width:
% (1) need to get triangle side lengths
% (2) need to store the max side length of each triangle
% (3) need to store the min of these max side lengths for each triangle chain
%% get max length side for each triangle
max_side_lengths_per_tri = nan(size(tr,1),1); % initialize array to store max side of each tri
for my_tri = 1:size(tr,1) % loop over each triangle in the triangulation
    my_connectivity = tr.ConnectivityList(my_tri,:); % find the 3 point IDs forming the tri
    my_points = tr.Points(my_connectivity,:); % extract the points forming the tri
    my_verts = [my_points; my_points(1,:)]; % duplicate first point to close the triangle
    side_deltas = diff([my_verts(:,1) my_verts(:,2)]); % find x and y difference between each vertex
    side_lengths = sqrt(side_deltas(:,1).^2 + side_deltas(:,2).^2); % find length from deltaX and deltaY
    max_side_lengths_per_tri(my_tri) = max(side_lengths); % only need to store max length
end
%% store route segment length and corridor width for each triangle chain
for i = 1:(size(triangle_chains,1)) % for each triangle chain
    % pop off a triangle chain
    chain_of_note = triangle_chains{i,3};
    if isempty(chain_of_note) % if the chain was deleted during pruning we skip it
        triangle_chains{i,4} = nan; % just store nan in the corridor width column
        triangle_chains{i,5} = nan; % just store nan in the chain length column
        continue
    end
    % the min of the triangle "sizes" should be the tightest choke in that triangle chain
    triangle_chains{i,4} = min(max_side_lengths_per_tri(chain_of_note));
    % the cumulative length of all the distance between circumcenters is the triangle chain length
    delta_x_and_y = diff([xcc(chain_of_note) ycc(chain_of_note)]);
    triangle_chain_length = sum(sqrt(sum(delta_x_and_y.*delta_x_and_y,2)));
    triangle_chains{i,5} = triangle_chain_length;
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

    axesHandle = fcn_MedialAxis_plotGraph(triangle_chains, nodes, xcc, ycc, Polytopes=shrunk_polytopes, ColorBy='width', FigNum=figNum);
    title(axesHandle,'Medial axis graph, colored by corridor width');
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

% (none)
