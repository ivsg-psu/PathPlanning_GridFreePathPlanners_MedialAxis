function [route_full, route_length, route_choke] = fcn_MedialAxis_plannerWrapper(polytope_vertices, start_xy, finish_xy, boundary_verts, min_corridor_width, length_cost_weight, options)
% fcn_MedialAxis_plannerWrapper
%
% This function wraps the basic call stack to perform planning in the medial axis graph.
% The study script_study_voronoi_planning.m, in BoundedAStar, calls the same
% functions one by one.
%
% FORMAT:
%
%       [route_full, route_length, route_choke] = ...
%           fcn_MedialAxis_plannerWrapper(...
%           polytope_vertices, start_xy, finish_xy, boundary_verts, ...
%           min_corridor_width, length_cost_weight, (FigNum=figNum))
%
% INPUTS:
% All lengths and coordinates may be in any units, as long as they agree.
% polytope_vertices - 1xP cell array where P is the number of polytopes.
%   Each cell contains a Vx2 matrix of doubles where V is the number of vertices
%   in a polytope.  Column 1 contains x-values and column 2 contains y-values.
%
% start_xy - 1x2 vector of doubles defining the (x,y) coordinates of the start position
%
% finish_xy - 1x2 vector of doubles defining the (x,y) coordinates of the finish position
%
% boundary_verts - Bx2 matrix containing the (x,y) coordinates of the B-vertices forming a boundary
%   around the polytope obstacles in the map.  The boundary does not need to contain the start or finish.
%   The boundary is necessary as the medial axis is defined as the furthest distance from the obstacles in the
%   domain of the free space, thus the medial axis would be infinitely far from the obstacles on the edge of the map
%   without a boundary.
%
% min_corridor_width - double value of the narrowest corridor that should be routed through by the planner
%   setting to 0 will use all available corridors without restriction
% length_cost_weight - scalar relative weighting of cost function, cost = w*length_cost + (1-w)*corridor width
%   setting to 1 gives minimum distance path
%
%    (OPTIONAL INPUTS, given as Name=Value pairs)
%
%    FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%    Useful variables for outputs: R_P - number of xy points in the route.  R_N - number of nodes in the route.
%       R_N < R_P
%
%    route_full: the R_Px2 series of R_P-points making up the route where the first column is the x-coordinate
%        and the second column is the y-coordinate.
%
%    route_length: double representing the length of the full route from start_xy to finish_xy along
%        the medial axis graph edges
%
%    route_choke: double representing the narrowest estimated corridor width along the route
%
%
% DEPENDENCIES:
%
%    fcn_MapGen_polytopesFillFieldsFromVertices
%    fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains
%    fcn_MedialAxis_pruneGraph
%    fcn_MedialAxis_addCostsToTriangleChains
%    fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains
%    fcn_MedialAxis_makeCostGraphAndAllPoints
%    fcn_PlannerTools_checkReachability
%    fcn_AStar_planPath
%    fcn_MedialAxis_processRoute
%    fcn_MedialAxis_plotGraph
%
% EXAMPLES:
%
%    See the script: script_test_fcn_MedialAxis_plannerWrapper
%    for a full test suite. Documents/medial_axis_planning.pptx has a flow
%    chart of the planner.
%
% This function was written Nov 2024 by Steve Harnett
% Questions or comments? contact sjharnett@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2024, November by Steve Harnett
% - first write of function
% 2025_10_06 - S. Brennan
% - removed calls to fcn_check_reachability,
%    % replaced with fcn_BoundedAStar_checkReachability
% - removed calls to fcn_MapGen_fillPolytopeFieldsFromVertices,
%    % replaced with fcn_MapGen_polytopesFillFieldsFromVertices
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Calls fcn_BoundedAStar_Astar instead of the deprecated fcn_algorithm_Astar
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Uses the PlannerTools library, where these functions live now:
%   % * fcn_PlannerTools_checkReachability
% - Calls the graph planners by their new names (IVSG template)
% - Moved from BoundedAStar to the MedialAxis repo. Plans with the AStar
%   % library's fcn_AStar_planPath, which knows the nodes by their numbers
% - Fixed bug B001: a new plan forgets the corridors blocked by earlier
%   % replanning. It cleared only a variable of its own, not the global list
% - Keeps the places that corridors are reported blocked from, for
%   % fcn_MedialAxis_replanWrapper (its bug B002)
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
    polytope_vertices
    start_xy
    finish_xy
    boundary_verts
    min_corridor_width
    length_cost_weight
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
        if ~iscell(polytope_vertices) || isempty(polytope_vertices) || ~all(cellfun(@(v) isnumeric(v) && size(v,2)==2 && size(v,1)>=3, polytope_vertices))
            error('MedialAxis:plannerWrapper:badPolytopes','polytope_vertices must be a cell array with the corners of each obstacle, one row [x y] per corner, at least 3.');
        end
        if ~isnumeric(boundary_verts) || size(boundary_verts,2)~=2 || size(boundary_verts,1)<3
            error('MedialAxis:plannerWrapper:badPolytopes','boundary_verts must hold the corners of the room, one row [x y] per corner, at least 3.');
        end
        if ~isnumeric(start_xy) || ~isequal(size(start_xy),[1 2]) || any(~isfinite(start_xy))
            error('MedialAxis:plannerWrapper:badPoint','start_xy must be one point, [x y].');
        end
        if ~isnumeric(finish_xy) || ~isequal(size(finish_xy),[1 2]) || any(~isfinite(finish_xy))
            error('MedialAxis:plannerWrapper:badPoint','finish_xy must be one point, [x y].');
        end
        if ~isnumeric(length_cost_weight) || ~isscalar(length_cost_weight) || length_cost_weight<0 || length_cost_weight>1
            error('MedialAxis:plannerWrapper:badOption','length_cost_weight must be one number from 0 to 1.');
        end
        if ~isnumeric(min_corridor_width) || ~isscalar(min_corridor_width) || isnan(min_corridor_width)
            error('MedialAxis:plannerWrapper:badOption','min_corridor_width must be one number.');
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

%% turn vertices cell array into polytopes struct array
clear polytopes
for poly = 1:length(polytope_vertices)
    polytopes(poly).vertices = polytope_vertices{poly};
    polytopes(poly).vertices = [polytopes(poly).vertices; polytopes(poly).vertices(1,:)]; % repeat first vert at end
end
boundary.vertices = boundary_verts;
boundary.vertices = [boundary.vertices; boundary.vertices(1,:)]; % repeat first vert at end
boundary = fcn_MapGen_polytopesFillFieldsFromVertices(boundary); % fill polytope fields
shrunk_polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
shrunk_polytopes = [boundary, shrunk_polytopes]; % put the boundary polytope as the first polytope

%% assume necessary triangulation resolution
resolution_scale = 0.5;

%% constrained delaunay triangulation
[adjacency_matrix, triangle_chains, nodes, xcc, ycc, tr] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(shrunk_polytopes, resolution_scale, FigNum=-1);

%% prune graph
[adjacency_matrix, triangle_chains, nodes] = fcn_MedialAxis_pruneGraph(adjacency_matrix, triangle_chains, nodes, xcc, ycc, shrunk_polytopes, FigNum=-1);

%% get costs for navigating each triangle chain
% TODO add zcc as optional input
[triangle_chains, max_side_lengths_per_tri] = fcn_MedialAxis_addCostsToTriangleChains(triangle_chains, nodes, xcc, ycc, tr, shrunk_polytopes, FigNum=-1);

% return a struct to store medial axis graph in workspace
global medial_axis_graph;
medial_axis_graph.adjacency_matrix = adjacency_matrix;
medial_axis_graph.triangle_chains = triangle_chains;
medial_axis_graph.max_side_lengths_per_tri = max_side_lengths_per_tri;
medial_axis_graph.nodes = nodes;
medial_axis_graph.xcc = xcc;
medial_axis_graph.ycc = ycc;
medial_axis_graph.tr = tr;
%% planning through triangle graph
% add start and finish to nearest medial axis edge
% TODO add zcc as optional input
[adjacency_matrix, triangle_chains, nodes, start_closest_tri, start_closest_node] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains(start_xy, adjacency_matrix, triangle_chains, nodes, xcc, ycc, max_side_lengths_per_tri, FigNum=-1);
[adjacency_matrix, triangle_chains, nodes, finish_closest_tri, finish_closest_node] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains(finish_xy, adjacency_matrix, triangle_chains, nodes, xcc, ycc, max_side_lengths_per_tri, FigNum=-1);

% loop over cost function weights
% a new plan starts with every corridor open: the row numbers of corridors
% blocked earlier belong to the graph just replaced. This is the global list
% that fcn_MedialAxis_replanWrapper adds to
global denylist_route_chain_ids
denylist_route_chain_ids = [];
% for each blocked corridor: its row number, and the triangle the vehicle
% was at when it reported the way ahead blocked (filled in by replanning)
medial_axis_graph.blocked_places = zeros(0,3); % corridor, reported from, free up to
% make cost matrix
[adjacency_matrix, cgraph, all_pts, start, finish, best_chain_idx_matrix] = fcn_MedialAxis_makeCostGraphAndAllPoints(adjacency_matrix, triangle_chains, nodes, xcc, ycc, start_closest_tri, start_closest_node, finish_closest_tri, finish_closest_node, length_cost_weight, min_corridor_width, denylist_route_chain_ids, FigNum=-1);

%% adjacency matrix is vgraph
vgraph = adjacency_matrix;
num_nodes = length(nodes);
vgraph(1:num_nodes+1:end) = 1;
% check reachability
[is_reachable, num_steps, rgraph] = fcn_PlannerTools_checkReachability(vgraph,start(3),finish(3));
if ~is_reachable
    error('start and finish are not connected in medial axis graph')
end
% run Dijkstra's algorithm (no heuristic Astar)
hvec = zeros(1,num_nodes);

% plan a path
[~, route_ids] = fcn_AStar_planPath(vgraph, cgraph, hvec, start(3), finish(3), FigNum=-1);
route = all_pts(route_ids,:); % from node numbers to rows of x, y, node number
medial_axis_graph.route = route;
% expand route nodes into actual path
[route_full, route_length, route_choke, route_triangle_chain, route_triangle_chain_ids] = fcn_MedialAxis_processRoute(route, triangle_chains, best_chain_idx_matrix, xcc, ycc, start_xy, finish_xy, FigNum=-1);
medial_axis_graph.route_triangle_chain = route_triangle_chain;
medial_axis_graph.route_triangle_chain_ids = route_triangle_chain_ids;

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

    axesHandle = fcn_MedialAxis_plotGraph(triangle_chains, nodes, xcc, ycc, Polytopes=shrunk_polytopes, FigNum=figNum);
    title(axesHandle,'Route along the middle of the corridors');
    plot(axesHandle,route_full(:,1),route_full(:,2),'b-','LineWidth',3,'DisplayName','The route');
    plot(axesHandle,route_full(1,1),route_full(1,2),'go','MarkerFaceColor','g','MarkerSize',9,'DisplayName','Start');
    plot(axesHandle,route_full(end,1),route_full(end,2),'rs','MarkerFaceColor','r','MarkerSize',9,'DisplayName','Finish');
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
