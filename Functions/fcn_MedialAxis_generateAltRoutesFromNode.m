function [alternate_routes, alternate_routes_nodes, alternate_routes_chain_ids, smallest_corridors, route_lengths] = fcn_MedialAxis_generateAltRoutesFromNode(idx_of_start_node, adjacency_matrix, triangle_chains, nodes, xcc, ycc, finish_xy, finish_closest_tri, finish_closest_node, w, min_corridor_width, denylist_route_chain_ids, options)
% fcn_MedialAxis_generateAltRoutesFromNode
%
% This function wraps several functions from the voronoi/medial axis graph planning workflow
% to quickly and easily generate alternate routes branching off of a node on an existing route.
% Nominally, the medial axis graph nodes are 3 connected so this returns 3 paths leaving a given
% node, all going to the same finish.  However, there may be fewer routes if a less connected node
% is given as a start or if denylisting prevents certain avenues from having a possible route.
%
% FORMAT:
%
%       [alternate_routes, alternate_routes_nodes, alternate_routes_chain_ids, smallest_corridors, route_lengths] = ...
%           fcn_MedialAxis_generateAltRoutesFromNode(...
%           idx_of_start_node, adjacency_matrix, triangle_chains, ...
%           nodes, xcc, ycc, finish_xy, finish_closest_tri, ...
%           finish_closest_node, w, min_corridor_width, ...
%           denylist_route_chain_ids, (FigNum=figNum))
%
% INPUTS:
%
%    Useful variables for inputs: N - number of nodes, M - number of edges, P_M - number of triangles
%       in the Mth edge, Q - number of triangles in the triangulation, N_R - number of alt routes (usually 3)
%       R_P - number of xy points in the route.  R_N - number of nodes in the route.
%       R_N < R_P
%
%    idx_of_start_node: integer ID of node to start generating alternate routes from.  This is not the
%      triangle ID, i.e., this is the positon of the node in the 'nodes' array, not the value.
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
%    finish_xy: 1x2 double of the xy coordinates of the finish point.  This will be appended to the
%       route because the start_xy is note a node in the medial axis graph.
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
%    denylist_route_chain_ids: array of integer values of rows in triangle_chains that should not be
%       routeable.  This is useful for filtering out edges from the medial axis graph that you
%       do not wish to consider in path planning for arbitrary reasons such as not using edges
%       that have been previously used, manually marking edges block to "close a road" so to speak,
%       etc.of the minimum allowable corridor width.  Edges (triangle chains)
%
%
%
%    (OPTIONAL INPUTS, given as Name=Value pairs)
%
%    FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%
%    alternate_routes: 1xN_R cell array of the alternate routes.  Each cell contains a 2-column matrix.
%        The R_Px2 series of R_P-points making up the route where the first column is the x-coordinate
%        and the second column is the y-coordinate. Each route (cell) may have a different R_P.
%
%    alternate_routes_nodes: 1xN_R cell array where each cell contains the matrix of the nodes
%       along the route.  The matrix is R_Nx3.  Each row is a
%       node, and each column is x, y, and point ID.  Each route (cell) may have a different R_N.
%
%    alternate_routes_chain_ids: 1xN_R cell array where each cell contains the triangle chain
%        IDs for a single alt route.  The rows in the triangle_chains struct indicating which edges from the
%        medial axis graph were assembled into the route.  Each cell contains an array that has dimension 1x(R_N-1) as each
%        edge connected two nodes in the route.  Each route (cell) may have a different R_N.
%
%    smallest_corridors: 1xN_R double representing the narrowest estimated corridor width along each route
%
%    route_lengths: 1xN_R double representing the length of each alt. route from the start node to finish_xy along
%        the medial axis graph edges.  Note this does not include the distance along the initial route until the
%        node where the replanning (alternate route generation) was triggered from.  I.e., this is the distance
%        required to finish each alternate route, not the total distance from global start to global finish along
%        each alternate route.
%
% DEPENDENCIES:
%
%    fcn_MedialAxis_makeCostGraphAndAllPoints
%    fcn_PlannerTools_checkReachability
%    fcn_AStar_planPath
%    fcn_MedialAxis_processRoute
%    fcn_MedialAxis_plotGraph
%
% EXAMPLES:
%
%    See the script: script_test_fcn_MedialAxis_generateAltRoutesFromNode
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
% 2025_10_06 - S. Brennan
% -- removed calls to fcn_check_reachability,
%    % replaced with fcn_BoundedAStar_checkReachability
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Calls fcn_BoundedAStar_Astar instead of the deprecated fcn_algorithm_Astar
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Uses the PlannerTools library, where these functions live now:
%   % * fcn_PlannerTools_checkReachability
% - Calls the graph planners by their new names (IVSG template)
% - Moved from BoundedAStar to the MedialAxis repo. Plans with the AStar
%   % library's fcn_AStar_planPath, which knows the nodes by their numbers
% - In the IVSG template's form: input checks by MATLAB's own functions, fast
%   % mode, and one plot, asked for with FigNum. Plot labels name no units
% - Prints nothing. Leaves out every repeated route; before, a second
%   % repeat could take out the wrong one, and one single route was an error

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)

% Declare the inputs. This block only names the inputs and sets the option
% defaults. The real input checks are in the gated section below, which can be
% skipped with FigNum=-1 or with the MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS
% environment variable.
arguments
    idx_of_start_node
    adjacency_matrix
    triangle_chains
    nodes
    xcc
    ycc
    finish_xy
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
        if ~isnumeric(idx_of_start_node) || ~isscalar(idx_of_start_node) || ~ismember(idx_of_start_node,find(~isnan(nodes)))
            error('MedialAxis:generateAltRoutesFromNode:badNode','idx_of_start_node must be the number of one node that is still in the graph.');
        end
        if ~isnumeric(finish_xy) || ~isequal(size(finish_xy),[1 2]) || any(~isfinite(finish_xy))
            error('MedialAxis:generateAltRoutesFromNode:badPoint','finish_xy must be one point, [x y].');
        end
        if ~isnumeric(w) || ~isscalar(w) || w<0 || w>1
            error('MedialAxis:generateAltRoutesFromNode:badOption','w must be one number from 0 to 1.');
        end
        if ~isnumeric(min_corridor_width) || ~isscalar(min_corridor_width) || isnan(min_corridor_width)
            error('MedialAxis:generateAltRoutesFromNode:badOption','min_corridor_width must be one number.');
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

% data for all routes
alternate_routes = {};
alternate_routes_nodes = {}; % ids of the nodes in the each route
alternate_routes_chain_ids = {}; % ids of the edges in each route
smallest_corridors = [];
route_lengths = [];

start_closest_node = idx_of_start_node;
start_closest_tri = nodes(idx_of_start_node);
start_xy = [xcc(start_closest_tri) ycc(start_closest_tri)];
% find list of edges leaving node
idx_chain_leaving_node = find([triangle_chains{:,1}]'== idx_of_start_node);
possible_ids = 1:length(idx_chain_leaving_node); % might be 1,2,3
for iterations = 1:length(idx_chain_leaving_node)
    if isempty(triangle_chains{idx_chain_leaving_node(iterations),3})
        continue
    end
    ids_to_denylist = setdiff(possible_ids,iterations); % so at step 1 this should be 2,3
    denylist_route_chain_ids_incl_chains_leaving_node = [denylist_route_chain_ids; idx_chain_leaving_node(ids_to_denylist)];% so at step 1, we would block 2, 3, plus whatever user input denlylist we're given

    [adjacency_matrix_small, cgraph, all_pts, start, finish, best_chain_idx_matrix_small] = fcn_MedialAxis_makeCostGraphAndAllPoints(adjacency_matrix, triangle_chains, nodes, xcc, ycc, start_closest_tri, start_closest_node, finish_closest_tri, finish_closest_node, w, min_corridor_width, denylist_route_chain_ids_incl_chains_leaving_node, FigNum=-1);

    % adjacency matrix is vgraph
    vgraph = adjacency_matrix_small;
    num_nodes = length(nodes);
    vgraph(1:num_nodes+1:end) = 1;
    % check reachability
    [is_reachable, num_steps, rgraph] = fcn_PlannerTools_checkReachability(vgraph,start(3),finish(3));
    if ~is_reachable
        % if this iteration is not possible, issue a warning and try again
        warning('MedialAxis:generateAltRoutesFromNode:noRoute','alternate route %i planning not possible',iterations)
        %% update for next iteration of alt route
        alternate_routes_nodes{end+1}  = nan;
        alternate_routes_chain_ids{end+1}  = nan;
        alternate_routes{end+1}  = nan;
        smallest_corridors = [smallest_corridors, nan];
        route_lengths = [route_lengths, nan];
        continue
    end
    % run Dijkstra's algorithm (no heuristic)
    hvec = zeros(1,num_nodes);

    % plan a path
    [~, route_ids] = fcn_AStar_planPath(vgraph, cgraph, hvec, start(3), finish(3), FigNum=-1);
    route = all_pts(route_ids,:); % from node numbers to rows of x, y, node number

    [route_full, route_length, route_choke, route_triangle_chain, route_triangle_chain_ids] = fcn_MedialAxis_processRoute(route, triangle_chains, best_chain_idx_matrix_small, xcc, ycc, start_xy, finish_xy, FigNum=-1);

    %% update for next iteration of alt route
    alternate_routes_nodes{end+1}  = route;
    alternate_routes_chain_ids{end+1}  = route_triangle_chain_ids;
    alternate_routes{end+1}  = route_full;
    smallest_corridors = [smallest_corridors, route_choke];
    route_lengths = [route_lengths, route_length];
end % end loop over departing edges
% leave out any route that is the same as one before it
num_routes = length(alternate_routes);
is_duplicate = false(1,num_routes);
for i = 2:num_routes
    for j = 1:i-1
        is_duplicate(i) = is_duplicate(i) || isequal(alternate_routes{i}, alternate_routes{j});
    end
end
alternate_routes_nodes(is_duplicate) = [];
alternate_routes_chain_ids(is_duplicate) = [];
alternate_routes(is_duplicate) = [];
smallest_corridors(is_duplicate) = [];
route_lengths(is_duplicate) = [];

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
    title(axesHandle,'Alternate routes from one node');
    route_colors = lines(max(length(alternate_routes),1));
    for ith_route = 1:length(alternate_routes)
        one_route = alternate_routes{ith_route};
        if size(one_route,2)==2 % NaN stands for a route that is not possible
            plot(axesHandle,one_route(:,1),one_route(:,2),'-','Color',route_colors(ith_route,:),'LineWidth',3,'DisplayName',sprintf('Route %.0f, %.1f long',ith_route,route_lengths(ith_route)));
        end
    end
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
    error('MedialAxis:generateAltRoutesFromNode:badGraph','adjacency_matrix must be square, with one row per entry of nodes.');
end
if ~iscell(triangle_chains) || size(triangle_chains,2)<3
    error('MedialAxis:generateAltRoutesFromNode:badGraph','triangle_chains must be a cell array of at least 3 columns.');
end
if ~isnumeric(xcc) || ~isnumeric(ycc) || numel(xcc)~=numel(ycc)
    error('MedialAxis:generateAltRoutesFromNode:badGraph','xcc and ycc must be numbers, one of each per triangle.');
end
end % Ends fcn_INTERNAL_checkGraph
