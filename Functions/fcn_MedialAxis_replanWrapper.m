function [route_full, route_length, route_choke] = fcn_MedialAxis_replanWrapper(replan_point, finish_xy, min_corridor_width, length_cost_weight, options)
% fcn_MedialAxis_replanWrapper
%
% This function wraps the basic call stack to perform replanning in the medial axis graph.
% This function would typically be called after calling fcn_MedialAxis_plannerWrapper, which
% creates, prunes, and plans in the medial axis.  fcn_MedialAxis_replanWrapper does not form a medial
% axis graph, rather it replans in an existing medial axis graph, while blocking the currently occupied
% edge which is assumed to contain an issue rendering the remainder of the path infeasible.
% This function uses global variables to allow the medial axis graph and the denylist of blocked
% triangle chains to persist from the call to fcn_MedialAxis_plannerWrapper
%
% The study script_study_voronoi_planning.m, in BoundedAStar, calls the same
% functions one by one.
%
% FORMAT:
%
%       [route_full, route_length, route_choke] = ...
%           fcn_MedialAxis_replanWrapper(...
%           replan_point, finish_xy, min_corridor_width, ...
%           length_cost_weight, (FigNum=figNum))
%
% INPUTS:
% All lengths and coordinates may be in any units, as long as they agree.
%
% replan_point - 1x2 vector of doubles defining the (x,y) coordinates of the position from which to replan
%
% finish_xy - 1x2 vector of doubles defining the (x,y) coordinates of the finish position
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
%    fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains
%    fcn_MedialAxis_makeCostGraphAndAllPoints
%    fcn_PlannerTools_checkReachability
%    fcn_AStar_planPath
%    fcn_MedialAxis_processRoute
%    fcn_MedialAxis_plotGraph
%
% EXAMPLES:
%
%    See the script: script_test_fcn_MedialAxis_replanWrapper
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
% -- first write of function
% 2025_10_06 - S. Brennan
% -- removed calls to fcn_check_reachability,
%    % replaced with fcn_BoundedAStar_checkReachability
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed bug B010: the corridor was not blocked when the old route started
%   % inside it, so the new route could go back and drive through it
% - Replanning from a point at an existing node works (bug B009)
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Calls fcn_BoundedAStar_Astar instead of the deprecated fcn_algorithm_Astar
% - The header gives this function's right name
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Uses the PlannerTools library, where these functions live now:
%   % * fcn_PlannerTools_checkReachability
% - Calls the graph planners by their new names (IVSG template)
% - Moved from BoundedAStar to the MedialAxis repo. Plans with the AStar
%   % library's fcn_AStar_planPath, which knows the nodes by their numbers
% - Fixed bug B002: replanning a second time could stop although a way
%   % exists, or drive through a corridor already reported blocked. The list
%   % kept row numbers that mean other corridor pieces in the next call
% - Fixed bug B003: the corridor's wrong end was taken for the way ahead when
%   % the old route started in the corridor and passed its other end later
% - In the IVSG template's form: input checks by MATLAB's own functions, fast
%   % mode, and one plot, asked for with FigNum. Plot labels name no units

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - When the finish is in the blocked stretch of the corridor, the way straight
%   % to it is not blocked, and when the start is in that corridor too, the
%   % function stops with an error (W006)

% Declare the inputs. This block only names the inputs and sets the option
% defaults. The real input checks are in the gated section below, which can be
% skipped with FigNum=-1 or with the MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS
% environment variable.
arguments
    replan_point
    finish_xy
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
        if ~isnumeric(replan_point) || ~isequal(size(replan_point),[1 2]) || any(~isfinite(replan_point))
            error('MedialAxis:replanWrapper:badPoint','replan_point must be one point, [x y].');
        end
        if ~isnumeric(finish_xy) || ~isequal(size(finish_xy),[1 2]) || any(~isfinite(finish_xy))
            error('MedialAxis:replanWrapper:badPoint','finish_xy must be one point, [x y].');
        end
        if ~isnumeric(length_cost_weight) || ~isscalar(length_cost_weight) || length_cost_weight<0 || length_cost_weight>1
            error('MedialAxis:replanWrapper:badOption','length_cost_weight must be one number from 0 to 1.');
        end
        if ~isnumeric(min_corridor_width) || ~isscalar(min_corridor_width) || isnan(min_corridor_width)
            error('MedialAxis:replanWrapper:badOption','min_corridor_width must be one number.');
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

global medial_axis_graph; % grab the global medial axis graph so we don't have to recalculate it
if isempty(medial_axis_graph)
    error('Medial axis graph is not created yet.  Please call fcn_MedialAxis_plannerWrapper before calling fcn_MedialAxis_replanWrapper.')
end

global denylist_route_chain_ids % allow the denylist to persist and grow between calls so previously blocked edges are not reused

% unpack medial axis graph struct
adjacency_matrix = medial_axis_graph.adjacency_matrix;
triangle_chains = medial_axis_graph.triangle_chains;
max_side_lengths_per_tri = medial_axis_graph.max_side_lengths_per_tri;
nodes = medial_axis_graph.nodes;
xcc = medial_axis_graph.xcc;
ycc = medial_axis_graph.ycc;
tr = medial_axis_graph.tr;
old_route = medial_axis_graph.route;
old_route_triangle_chain = medial_axis_graph.route_triangle_chain;
old_route_triangle_chain_ids = medial_axis_graph.route_triangle_chain_ids;

start_xy = replan_point; % the new start is the replanning point

num_chains_before = size(triangle_chains,1);
[adjacency_matrix, triangle_chains, nodes, start_closest_tri, start_closest_node] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains(start_xy, adjacency_matrix, triangle_chains, nodes, xcc, ycc, max_side_lengths_per_tri, FigNum=-1);
replanning_node = start_closest_node;

if size(triangle_chains,1) == num_chains_before
    % the replanning point is at an existing node, so the corridor that
    % failed is the one that the old route takes from this node
    departed_node = replanning_node;
    idx_of_departed_node_in_route = find(old_route(1:end-1,3) == departed_node,1);
    unreached_node = old_route(idx_of_departed_node_in_route+1,3);
else
    % this line is weird: the last 4 triangle chains  in the cell array will go from the replanning
    % point to two existing nodes
    nodes_near_replanning_point_incl_replan_point = unique([triangle_chains{end-3:end,1:2}]);
    % we can ditch the highest node ID as this is the replanning point, keeping only the two
    % nodes that were bookending the replanning point
    nodes_near_replanning_point = nodes_near_replanning_point_incl_replan_point(1:2);
    % then we want to prevent planning to that node
    idx_of_unreached_node_in_route = max(find(ismember(old_route(:,3),nodes_near_replanning_point)));
    idx_of_departed_node_in_route = min(find(ismember(old_route(:,3),nodes_near_replanning_point)));
    unreached_node = old_route(idx_of_unreached_node_in_route,3); % node at end of corridor containing replanning point
    departed_node = old_route(idx_of_departed_node_in_route,3); % node at beginning of corridor containing replanning point

    if isequal(unreached_node,departed_node) && ~isempty(departed_node)
        % only one end of the corridor is in the old route, so that route
        % started or finished inside the corridor
        other_node = setdiff(nodes_near_replanning_point,departed_node);
        idx_corridor = find([triangle_chains{:,1}]' == departed_node & [triangle_chains{:,2}]' == other_node);
        tris_in_corridor = [triangle_chains{idx_corridor,3}]';
        started_in_corridor = ismember(old_route(1,1:2), [xcc(tris_in_corridor) ycc(tris_in_corridor)],'rows');
        if started_in_corridor
            departed_node = other_node; % the end behind the old start
        else
            unreached_node = other_node; % the end beyond the old finish
        end
    end
end

% the edge that we couldn't route is the edge representing the corridor containing the replanning point
edge_that_failed = find([triangle_chains{:,1}]' == departed_node & [triangle_chains{:,2}]' == unreached_node);

% the edge from the replanning point to the end of that corridor is likely to have the same issue as the above edge
edge_that_will_fail = find([triangle_chains{:,1}]' == replanning_node & [triangle_chains{:,2}]' == unreached_node);

% Better, when the replanning point is on the old route: the triangle that
% comes next on that route says which corridor failed, and which way the
% vehicle was driving. The order of the nodes above can mislead: a route
% that starts in a corridor, and goes around, may pass its other end later
idx_chains_with_point = find(cellfun(@(chain) ismember(start_closest_tri,chain), triangle_chains(1:num_chains_before,3)));
location_in_old_route = find(old_route_triangle_chain == start_closest_tri,1);
if ~isempty(location_in_old_route) && location_in_old_route < length(old_route_triangle_chain)
    next_tri = old_route_triangle_chain(location_in_old_route+1);
    for ith_chain = 1:length(idx_chains_with_point)
        chain = triangle_chains{idx_chains_with_point(ith_chain),3};
        if ~isempty(strfind(chain, [start_closest_tri next_tri])) %#ok<STREMP> strfind works on numbers too
            edge_that_failed = idx_chains_with_point(ith_chain);
            if size(triangle_chains,1) == num_chains_before
                edge_that_will_fail = edge_that_failed; % the point is at the corridor's first node
            else
                edge_that_will_fail = num_chains_before + 2*ith_chain; % addPoint adds two pieces per split chain, this one second
            end
            break
        end
    end
end

% TODO do we need to remove the backwards version of the above two edges as well? Recall this is a directed graph
% edge_that_failed_bw = find([triangle_chains{:,2}]' == departed_node & [triangle_chains{:,1}]' == unreached_node);
% edge_that_will_fail_bw = find([triangle_chains{:,2}]' == replanning_node & [triangle_chains{:,1}]' == unreached_node);
% denylist_route_chain_ids = [edge_that_failed, edge_that_will_fail, edge_that_failed_bw, edge_that_will_fail_bw]

% The corridors blocked by earlier calls. When the replanning point lies in
% one of them, addPoint has just split it in two pieces, with new row
% numbers, so the piece that leads to the blocked place is blocked here.
% The way back out of the corridor stays open.
blocked_pieces = [];
if size(triangle_chains,1) > num_chains_before
    for ith_split = 1:length(idx_chains_with_point)
        idx_chain = idx_chains_with_point(ith_split);
        if ~ismember(idx_chain, denylist_route_chain_ids)
            continue
        end
        piece_to_corridor_end = num_chains_before + 2*ith_split;
        chain = triangle_chains{idx_chain,3};
        point_location = find(chain == start_closest_tri,1);
        % where the vehicle was when it reported this corridor. What is
        % blocked is ahead of that place
        reported_tris = medial_axis_graph.blocked_places(medial_axis_graph.blocked_places(:,1)==idx_chain,2);
        [~, reported_locations] = ismember(reported_tris, chain);
        % an empty list: the user blocked this corridor by hand, all of it
        if isempty(reported_locations) || any(reported_locations >= point_location)
            blocked_pieces = [blocked_pieces, piece_to_corridor_end]; %#ok<AGROW>
        end
    end
end

% Remember the failed corridor for later calls, with the place it was
% reported from. Only row numbers of the saved graph may be remembered:
% the rows that addPoint added are made anew, for other points, next time
edge_to_remember = edge_that_failed(edge_that_failed <= num_chains_before);
denylist_route_chain_ids = [denylist_route_chain_ids(:)', edge_to_remember(:)'];
medial_axis_graph.blocked_places = [medial_axis_graph.blocked_places; ...
    edge_to_remember(:), repmat(start_closest_tri,numel(edge_to_remember),1)];

% all that is blocked in this call
blocked_chain_ids = [denylist_route_chain_ids, edge_that_will_fail(:)', blocked_pieces];

[adjacency_matrix, triangle_chains, nodes, finish_closest_tri, finish_closest_node] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains(finish_xy, adjacency_matrix, triangle_chains, nodes, xcc, ycc, max_side_lengths_per_tri, FigNum=-1);
% loop over cost function weights
% make cost matrix
[adjacency_matrix, cgraph, all_pts, start, finish, best_chain_idx_matrix] = fcn_MedialAxis_makeCostGraphAndAllPoints(adjacency_matrix, triangle_chains, nodes, xcc, ycc, start_closest_tri, start_closest_node, finish_closest_tri, finish_closest_node, length_cost_weight, min_corridor_width, blocked_chain_ids, FigNum=-1);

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

% expand route nodes into actual path
[route_full, route_length, route_choke, route_triangle_chain, route_triangle_chain_ids] = fcn_MedialAxis_processRoute(route, triangle_chains, best_chain_idx_matrix, xcc, ycc, start_xy, finish_xy, FigNum=-1);

% set globals:
medial_axis_graph.route = route;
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

    axesHandle = fcn_MedialAxis_plotGraph(triangle_chains, nodes, xcc, ycc, FigNum=figNum);
    title(axesHandle,'New route, around the blocked corridor');
    plot(axesHandle,route_full(:,1),route_full(:,2),'b-','LineWidth',3,'DisplayName','The new route');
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
