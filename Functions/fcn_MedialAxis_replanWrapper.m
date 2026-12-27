function [route_full, route_length, route_choke, replan_outcome] = fcn_MedialAxis_replanWrapper(replan_point, finish_xy, min_corridor_width, length_cost_weight, options)
% fcn_MedialAxis_replanWrapper
%
% This function wraps the basic call stack to perform replanning in the medial axis graph.
% This function would typically be called after calling fcn_MedialAxis_plannerWrapper, which
% creates, prunes, and plans in the medial axis.  fcn_MedialAxis_replanWrapper does not form a medial
% axis graph, rather it replans in an existing medial axis graph, while blocking the currently occupied
% edge which is assumed to contain an issue rendering the remainder of the path infeasible.
% A corridor reported blocked stays closed until the next new plan, for driving through it from
% either end. The way back out of it stays open, and so does the way in from its other end to a
% finish inside it.
% This function uses global variables to allow the medial axis graph and the denylist of blocked
% triangle chains to persist from the call to fcn_MedialAxis_plannerWrapper
%
% The study script_study_voronoi_planning.m, in BoundedAStar, calls the same
% functions one by one.
%
% FORMAT:
%
%       [route_full, route_length, route_choke, replan_outcome] = ...
%           fcn_MedialAxis_replanWrapper(...
%           replan_point, finish_xy, min_corridor_width, ...
%           length_cost_weight, ...
%           (FinishInBlockedCorridor=choice), ...
%           (BlockageDistance=distance), (FigNum=figNum))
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
%    FinishInBlockedCorridor: what to do when the finish lies ahead of the
%      vehicle inside the corridor that is blocked. The vehicle then cannot
%      know whether the blockage is before the finish or beyond it.
%        'stop' (default): plan no new route. The outputs say so (see
%          replan_outcome); it is not an error. The caller then decides: end
%          there, or call again from the same place with 'go around' or
%          'drive on', or with BlockageDistance. That second call gives the
%          same route as if it had been the first.
%        'go around': take the blockage to be before the finish, and come to
%          the finish from the corridor's other end. If the blockage is in
%          fact beyond the finish, this way is not only longer: it meets the
%          blockage from the other side, and does not reach the finish.
%        'drive on': take the blockage to be beyond the finish, and go
%          straight on. If it is in fact before the finish, the route leads
%          into it.
%      When the finish is anywhere else, also at the corridor's far end, this
%      option changes nothing: the planner looks for a way around.
%
%    BlockageDistance: how far ahead of the vehicle the blockage is, measured
%      along the middle of the corridor, if known; [] (default) if not. It
%      settles the case above, whatever FinishInBlockedCorridor says: with
%      the blockage beyond the finish the route goes straight on, otherwise
%      around. When the finish is not in the blocked corridor, it does not
%      change this route, but it is remembered for later calls.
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
%    replan_outcome: what came of it, as text:
%        'new route': there is a route.
%        'stopped': the finish is in the blocked corridor, and the choice was to stop. To go on,
%          call again with FinishInBlockedCorridor or BlockageDistance.
%        'no way around': no open way leads to the finish.
%      For the last two, route_full is empty, route_length and route_choke are NaN. The
%      vehicle's old route is kept, so the function can be called again from the same place
%      with another choice. If this fourth output is not asked for, and no open way leads to
%      a finish outside the blocked corridor, the function stops with an error instead.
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
% - first write of function
% 2025_10_06 - S. Brennan
% - removed calls to fcn_check_reachability,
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
% - Fixed W006: with the finish in the blocked corridor, the route went
%   % through the blockage, or the function stopped with an error. New options
%   % FinishInBlockedCorridor and BlockageDistance, and output replan_outcome
% - Fixed bug B006: a later route could drive a blocked corridor from its
%   % other end
% - Fixed bug B007: with a corridor blocked from both ends, the last leg of a
%   % route could go into the blocked stretch

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)

% Declare the inputs. This block only names the inputs and sets the option
% defaults. The real input checks are in the gated section below, which can be
% skipped with FigNum=-1 or with the MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS
% environment variable.
arguments
    replan_point
    finish_xy
    min_corridor_width
    length_cost_weight
    options.FinishInBlockedCorridor = 'stop' % or 'go around', or 'drive on'
    options.BlockageDistance = [] % How far ahead the blockage is; [] if not known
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
        choice = options.FinishInBlockedCorridor;
        if ~(ischar(choice) || (isstring(choice) && isscalar(choice))) || ~any(strcmp(choice,{'stop','go around','drive on'}))
            error('MedialAxis:replanWrapper:badOption','FinishInBlockedCorridor must be ''stop'', ''go around'' or ''drive on''.');
        end
        distance = options.BlockageDistance;
        if ~isempty(distance) && (~isnumeric(distance) || ~isscalar(distance) || isnan(distance) || distance<0)
            error('MedialAxis:replanWrapper:badOption','BlockageDistance must be one number, 0 or more, or [].');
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

% Which corridor failed? The old route says it: the triangle that comes next on
% it says which corridor, and which way the vehicle was driving. If the vehicle
% is at the old route's last triangle, the one before it says the same
idx_chains_with_point = find(cellfun(@(chain) ismember(start_closest_tri,chain), triangle_chains(1:num_chains_before,3)));
edge_that_failed = [];
location_in_old_route = find(old_route_triangle_chain == start_closest_tri,1);
if isempty(location_in_old_route)
    % two triangles can have the same center: then the other one counts too
    center_distances = hypot(xcc(old_route_triangle_chain)-xcc(start_closest_tri), ycc(old_route_triangle_chain)-ycc(start_closest_tri));
    size_of_map = max(max(abs(xcc(old_route_triangle_chain))), max(abs(ycc(old_route_triangle_chain))));
    location_in_old_route = find(center_distances <= 1e-9*size_of_map,1);
end
if ~isempty(location_in_old_route) && length(old_route_triangle_chain) > 1
    if location_in_old_route < length(old_route_triangle_chain)
        two_tris_on_route = old_route_triangle_chain(location_in_old_route + [0 1]);
    else
        two_tris_on_route = old_route_triangle_chain(location_in_old_route + [-1 0]);
    end
    for ith_chain = 1:length(idx_chains_with_point)
        chain = triangle_chains{idx_chains_with_point(ith_chain),3};
        if ~isempty(strfind(chain, two_tris_on_route(:)')) %#ok<STREMP> strfind works on numbers too
            edge_that_failed = idx_chains_with_point(ith_chain);
            break
        end
    end
end

% If the replanning point is not on the old route, the order of that route's
% nodes says it. This can mislead: a route that starts in a corridor, and goes
% around, may pass its other end later
if isempty(edge_that_failed)
    if size(triangle_chains,1) == num_chains_before
        % the replanning point is at an existing node, so the corridor that
        % failed is the one that the old route takes from this node
        departed_node = replanning_node;
        idx_of_departed_node_in_route = find(old_route(1:end-1,3) == departed_node,1);
        unreached_node = old_route(idx_of_departed_node_in_route+1,3);
    else
        % the nodes at the two ends of the corridor
        nodes_near_replanning_point = unique([triangle_chains{idx_chains_with_point,1:2}]);
        idx_of_unreached_node_in_route = find(ismember(old_route(:,3),nodes_near_replanning_point),1,'last');
        idx_of_departed_node_in_route = find(ismember(old_route(:,3),nodes_near_replanning_point),1);
        unreached_node = old_route(idx_of_unreached_node_in_route,3); % node at end of corridor containing replanning point
        departed_node = old_route(idx_of_departed_node_in_route,3); % node at beginning of corridor containing replanning point

        if isequal(unreached_node,departed_node) && ~isempty(departed_node)
            % only one end of the corridor is in the old route, so that route
            % started or finished inside the corridor
            other_node = setdiff(nodes_near_replanning_point,departed_node);
            tris_in_corridor = [triangle_chains{idx_chains_with_point,3}]';
            started_in_corridor = ismember(old_route(1,1:2), [xcc(tris_in_corridor) ycc(tris_in_corridor)],'rows');
            if started_in_corridor
                departed_node = other_node; % the end behind the old start
            else
                unreached_node = other_node; % the end beyond the old finish
            end
        end
    end
    if ~isempty(departed_node) && ~isempty(unreached_node)
        ends_match = [triangle_chains{idx_chains_with_point,1}]' == departed_node & [triangle_chains{idx_chains_with_point,2}]' == unreached_node;
        edge_that_failed = idx_chains_with_point(find(ends_match,1));
    end
end
if isempty(edge_that_failed)
    error('MedialAxis:replanWrapper:notOnRoute','replan_point is not on the last route, so it is not known which way the vehicle was driving, and which corridor is blocked.');
end

% Add the finish to the graph
adjacency_matrix_before_finish = adjacency_matrix;
triangle_chains_before_finish = triangle_chains;
nodes_before_finish = nodes;
[adjacency_matrix, triangle_chains, nodes, finish_closest_tri, finish_closest_node] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains(finish_xy, adjacency_matrix, triangle_chains, nodes, xcc, ycc, max_side_lengths_per_tri, FigNum=-1);

% Does the finish lie ahead of the vehicle, inside the corridor that failed?
% A finish nearest to one of the corridor's two end nodes is not inside it: at
% the far end, any blockage in the corridor is before the finish. Places are
% measured along the middle of the corridor, not counted in triangles, which
% can be far apart
failed_chain = triangle_chains{edge_that_failed,3};
failed_chain_xy = [xcc(failed_chain) ycc(failed_chain)];
places_of_tris = [0; cumsum(hypot(diff(failed_chain_xy(:,1)),diff(failed_chain_xy(:,2))))];
small_length = 1e-6*places_of_tris(end);
vehicle_place = fcn_INTERNAL_placeAlongLine(start_xy, failed_chain_xy);
finish_place = fcn_INTERNAL_placeAlongLine(finish_xy, failed_chain_xy);
vehicle_location = find(failed_chain == start_closest_tri,1);
finish_location = find(failed_chain == finish_closest_tri,1);
is_finish_in_blocked_corridor = ~isempty(finish_location) && ...
    finish_location > 1 && finish_location < length(failed_chain) && ...
    (finish_location > vehicle_location || finish_place > vehicle_place);

% What to do about it
flag_drive_on = false;
flag_stop = false;
if is_finish_in_blocked_corridor
    finish_place = max(finish_place, vehicle_place + 3*small_length);
    if ~isempty(options.BlockageDistance)
        flag_drive_on = finish_place - vehicle_place < options.BlockageDistance;
    else
        flag_drive_on = strcmp(options.FinishInBlockedCorridor,'drive on');
        flag_stop = ~flag_drive_on && ~strcmp(options.FinishInBlockedCorridor,'go around');
    end

    % The triangle nearest to the finish can be on the wrong side of it, or be
    % the vehicle's own. To come from the other end, the way to the finish must
    % end at a triangle beyond it, not between it and the vehicle
    wanted_location = finish_location;
    if ~flag_drive_on
        wanted_location = find(places_of_tris >= finish_place - small_length & places_of_tris > places_of_tris(vehicle_location) + small_length,1);
    elseif finish_location < vehicle_location
        wanted_location = vehicle_location;
    end
    if wanted_location ~= finish_location
        [adjacency_matrix, triangle_chains, nodes, finish_closest_tri, finish_closest_node] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains(failed_chain_xy(wanted_location,:), adjacency_matrix_before_finish, triangle_chains_before_finish, nodes_before_finish, xcc, ycc, max_side_lengths_per_tri, FigNum=-1);
        finish_location = find(failed_chain == finish_closest_tri,1,'last');
    end
end

% Up to which place is the corridor free? Without more information, only up to
% the vehicle. Never up to its end, since it is reported blocked
free_place = vehicle_place;
if ~isempty(options.BlockageDistance)
    free_place = max(vehicle_place, vehicle_place + options.BlockageDistance - 2*small_length);
end
if flag_drive_on
    free_place = max(free_place, finish_place);
end
free_place = min(free_place, places_of_tris(end) - 2*small_length);

% Remember the failed corridor for later calls: its row, the triangle it was
% reported from, and the place up to which it is free. Only row numbers of the
% saved graph may be remembered: the rows that addPoint added are made anew,
% for other points, next time. This report replaces an earlier one of the same
% corridor if the vehicle has passed that place on its route, or is still
% there, and also if the way to the finish is now said to be free
blocked_places = medial_axis_graph.blocked_places;
is_same_corridor = blocked_places(:,1) == edge_that_failed;
was_passed = false(size(is_same_corridor));
for ith_report = find(is_same_corridor)'
    reported_tri = blocked_places(ith_report,2);
    if isempty(location_in_old_route)
        was_passed(ith_report) = find(failed_chain == reported_tri,1) <= vehicle_location;
    else
        driven_tris = old_route_triangle_chain(1:location_in_old_route);
        was_passed(ith_report) = any(hypot(xcc(driven_tris)-xcc(reported_tri), ycc(driven_tris)-ycc(reported_tri)) <= small_length);
    end
end
blocked_places(is_same_corridor & (flag_drive_on | was_passed),:) = [];
medial_axis_graph.blocked_places = [blocked_places; edge_that_failed, start_closest_tri, free_place];
denylist_route_chain_ids = unique([denylist_route_chain_ids(:)', edge_that_failed],'stable'); % once, also when reported again after a stop

% Close what is blocked. The blockage is somewhere beyond the free part of the
% corridor, so whoever drives from the free part to the corridor's far end, or
% from the far end to the free part, must pass it. Every row that does so is
% closed, in both directions. The way back out of the free part stays open, and
% so does the way in from the far end to a finish beyond the free part. The
% start and the finish have split their corridors in pieces: these are checked
% too, with the true places of the start and the finish
blocked_pieces = [];
all_reports = medial_axis_graph.blocked_places;
is_finish_past_blockage = false;
for ith_report = 1:size(all_reports,1)
    chain = triangle_chains{all_reports(ith_report,1),3};
    free_place_here = all_reports(ith_report,3);
    [places, tolerance] = fcn_INTERNAL_placesOfPieceEnds(chain, xcc, ycc, start_closest_tri, start_xy, finish_closest_tri, finish_xy);
    if is_finish_in_blocked_corridor && all_reports(ith_report,1) == edge_that_failed && finish_location < length(chain)
        places(finish_location) = finish_place;
    end
    for ith_piece = 1:size(triangle_chains,1)
        piece = triangle_chains{ith_piece,3};
        if length(piece) < 2
            continue
        end
        first_location = strfind(chain, piece); %#ok<STRIFCND> strfind works on numbers too
        if isempty(first_location)
            first_location = strfind(chain, fliplr(piece)); %#ok<STRIFCND> the other way
        end
        if isempty(first_location)
            continue % a piece of another corridor
        end
        end_places = places(first_location(1) + [0, length(piece)-1]);
        if min(end_places) <= free_place_here + tolerance && max(end_places) > free_place_here + tolerance
            blocked_pieces = [blocked_pieces, ith_piece]; %#ok<AGROW>
        end
    end
end

% The way around can end at the corridor's far node, with the finish a short
% leg from there. Was the corridor reported blocked from that end too?
if is_finish_in_blocked_corridor && ~flag_drive_on && finish_location == length(failed_chain)
    for ith_report = 1:size(all_reports,1)
        if isequal(triangle_chains{all_reports(ith_report,1),3}, fliplr(failed_chain))
            place_from_far_end = places_of_tris(end) - finish_place;
            is_finish_past_blockage = is_finish_past_blockage || place_from_far_end > all_reports(ith_report,3) + small_length;
        end
    end
end

% A corridor that the user blocked by hand, in the denylist, has no report: it
% is closed in the direction of its row, all of it
for ith_blocked = setdiff(denylist_route_chain_ids(denylist_route_chain_ids <= num_chains_before), all_reports(:,1)')
    chain = triangle_chains{ith_blocked,3};
    for ith_piece = num_chains_before+1:size(triangle_chains,1)
        piece = triangle_chains{ith_piece,3};
        if length(piece) > 1 && ~isempty(strfind(chain, piece)) %#ok<STREMP>
            blocked_pieces = [blocked_pieces, ith_piece]; %#ok<AGROW>
        end
    end
end

% all that is blocked in this call
blocked_chain_ids = [denylist_route_chain_ids, blocked_pieces];

% loop over cost function weights
% make cost matrix
[adjacency_matrix, cgraph, all_pts, start, finish, best_chain_idx_matrix] = fcn_MedialAxis_makeCostGraphAndAllPoints(adjacency_matrix, triangle_chains, nodes, xcc, ycc, start_closest_tri, start_closest_node, finish_closest_tri, finish_closest_node, length_cost_weight, min_corridor_width, blocked_chain_ids, FigNum=-1);

%% adjacency matrix is vgraph
vgraph = adjacency_matrix;
num_nodes = length(nodes);
vgraph(1:num_nodes+1:end) = 1;
% check reachability
[is_reachable, num_steps, rgraph] = fcn_PlannerTools_checkReachability(vgraph,start(3),finish(3));
is_reachable = is_reachable && ~is_finish_past_blockage;
if ~is_reachable && ~is_finish_in_blocked_corridor && nargout < 4
    % the caller did not ask for the outcome, so must be told in another way
    error('start and finish are not connected in medial axis graph')
end

if flag_stop || ~is_reachable
    % no new route. The old one stays in the global variable, so the vehicle's
    % place and direction are known if the function is called again
    route_full = zeros(0,2);
    route_length = nan;
    route_choke = nan;
    if flag_stop
        replan_outcome = 'stopped';
    else
        replan_outcome = 'no way around';
    end
else
    replan_outcome = 'new route';

    % run Dijkstra's algorithm (no heuristic Astar)
    hvec = zeros(1,num_nodes);

    % plan a path
    [~, route_ids] = fcn_AStar_planPath(vgraph, cgraph, hvec, start(3), finish(3), FigNum=-1);
    route = all_pts(route_ids,:); % from node numbers to rows of x, y, node number

    % expand route nodes into actual path
    [route_full, route_length, route_choke, route_triangle_chain, route_triangle_chain_ids] = fcn_MedialAxis_processRoute(route, triangle_chains, best_chain_idx_matrix, xcc, ycc, start_xy, finish_xy, FigNum=-1);

    % The route starts at the triangle nearest to the vehicle. When it turns
    % back, and that triangle is ahead of the vehicle, leave it out: what is
    % ahead may be the blockage
    if vehicle_location > 1 && length(route_triangle_chain) > 1 && route_triangle_chain(2) == failed_chain(vehicle_location-1)
        [~, route_locations] = ismember(route_triangle_chain, failed_chain(1:vehicle_location));
        is_ahead = false(size(route_locations));
        is_ahead(route_locations>0) = places_of_tris(route_locations(route_locations>0)) > vehicle_place;
        num_ahead = find([~is_ahead(:); true],1) - 1; % only those at the route's start
        route_full(1+(1:num_ahead),:) = [];
        route_length = sum(hypot(diff(route_full(:,1)),diff(route_full(:,2))));
    end

    % The same when it drives straight on: leave out the triangles behind the
    % vehicle and those past the finish, where the blockage may be
    [is_in_corridor, route_locations] = ismember(route_triangle_chain, failed_chain);
    if flag_drive_on && all(is_in_corridor) && all(diff(route_locations) > 0)
        route_places = places_of_tris(route_locations);
        route_full([false; route_places(:) < vehicle_place | route_places(:) > finish_place; false],:) = [];
        route_length = sum(hypot(diff(route_full(:,1)),diff(route_full(:,2))));
    end

    % A later route can come to a finish in a corridor reported before. Leave
    % out the triangles past the finish there too
    for ith_report = 1:size(all_reports,1)
        chain = triangle_chains{all_reports(ith_report,1),3};
        [is_in_chain, route_locations] = ismember(route_triangle_chain, chain);
        if flag_drive_on || length(is_in_chain) < 2 || ~all(is_in_chain(end-1:end)) || ~any(chain(2:end-1) == finish_closest_tri)
            continue
        end
        direction = sign(route_locations(end) - route_locations(end-1));
        chain_xy = [xcc(chain) ycc(chain)];
        chain_places = [0; cumsum(hypot(diff(chain_xy(:,1)),diff(chain_xy(:,2))))];
        place_of_finish = fcn_INTERNAL_placeAlongLine(finish_xy, chain_xy);
        while size(route_full,1) > 2
            place_of_last = fcn_INTERNAL_placeAlongLine(route_full(end-1,:), chain_xy);
            if direction*(place_of_last - place_of_finish) <= 1e-6*chain_places(end)
                break
            end
            route_full(end-1,:) = [];
        end
        route_length = sum(hypot(diff(route_full(:,1)),diff(route_full(:,2))));
        break
    end

    % set globals. A route within one triangle has no direction: the old
    % route then stays, for later calls
    if length(route_triangle_chain) > 1
        medial_axis_graph.route = route;
        medial_axis_graph.route_triangle_chain = route_triangle_chain;
        medial_axis_graph.route_triangle_chain_ids = route_triangle_chain_ids;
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
    if flag_stop
        title(axesHandle,{'Stopped: the finish is in the blocked corridor','To go on: FinishInBlockedCorridor or BlockageDistance'});
    elseif isempty(route_full)
        title(axesHandle,sprintf('No new route: %s',replan_outcome));
    elseif flag_drive_on
        title(axesHandle,'New route, straight on to the finish');
    else
        title(axesHandle,'New route, around the blocked corridor');
    end
    if ~isempty(route_full)
        plot(axesHandle,route_full(:,1),route_full(:,2),'b-','LineWidth',3,'DisplayName','The new route');
    end
    plot(axesHandle,start_xy(1),start_xy(2),'go','MarkerFaceColor','g','MarkerSize',9,'DisplayName','Start');
    plot(axesHandle,finish_xy(1),finish_xy(2),'rs','MarkerFaceColor','r','MarkerSize',9,'DisplayName','Finish');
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

%% fcn_INTERNAL_placesOfPieceEnds
function [places, tolerance] = fcn_INTERNAL_placesOfPieceEnds(chain, xcc, ycc, start_tri, start_xy, finish_tri, finish_xy)
% The place of each triangle along its corridor. Inside the corridor, the
% triangles of the start and the finish get the places of these points
% themselves, since a triangle's center can be some way before or past them
chain_xy = [xcc(chain) ycc(chain)];
places = [0; cumsum(hypot(diff(chain_xy(:,1)),diff(chain_xy(:,2))))];
tolerance = 1e-6*places(end);
inside_location = find(chain(2:end-1) == start_tri,1) + 1;
places(inside_location) = fcn_INTERNAL_placeAlongLine(start_xy, chain_xy);
inside_location = find(chain(2:end-1) == finish_tri,1) + 1;
if finish_tri ~= start_tri
    places(inside_location) = fcn_INTERNAL_placeAlongLine(finish_xy, chain_xy);
end
end % Ends fcn_INTERNAL_placesOfPieceEnds

%% fcn_INTERNAL_placeAlongLine
function place = fcn_INTERNAL_placeAlongLine(point_xy, line_xy)
% How far along a line of points the place nearest to point_xy is
leg_vectors = diff(line_xy,1,1);
leg_lengths = hypot(leg_vectors(:,1),leg_vectors(:,2));
place = 0;
closest_distance = inf;
for ith_leg = 1:length(leg_lengths)
    fraction = 0;
    if leg_lengths(ith_leg) > 0
        fraction = dot(point_xy-line_xy(ith_leg,:),leg_vectors(ith_leg,:))/leg_lengths(ith_leg)^2;
        fraction = min(max(fraction,0),1);
    end
    distance = norm(point_xy - line_xy(ith_leg,:) - fraction*leg_vectors(ith_leg,:));
    if distance < closest_distance
        closest_distance = distance;
        place = sum(leg_lengths(1:ith_leg-1)) + fraction*leg_lengths(ith_leg);
    end
end
end % Ends fcn_INTERNAL_placeAlongLine
