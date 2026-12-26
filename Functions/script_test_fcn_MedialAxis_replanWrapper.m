% script_test_fcn_MedialAxis_replanWrapper
% Tests: fcn_MedialAxis_replanWrapper
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of this test, with answers worked out by hand
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added the BUG cases for B002: replanning a second time
% - Added the BUG case for B003: which way was ahead
% - Added cases for the plot, a wrong input and fast mode (IVSG template)
% - Added cases for a finish in the blocked corridor (W006): stop, go around,
%   % drive on, the distance to the blockage, and a replan after a stop, which
%   % gives the same as without the stop

% TO DO:
% - (fill in items here)

%% Set up the workspace
close all

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Demos of code: figures start with 1
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% DEMO case: a blocked corridor, and the way around it
figNum = 10001;
global denylist_route_chain_ids % the functions keep blocked corridors in this variable
denylist_route_chain_ids = [];   % forget those of earlier runs
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
finish_xy = [7.5 5];
first_route = fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], finish_xy, boundary_verts, 0, 1);

% At (3.5, 5), in the middle corridor, the vehicle finds the way ahead blocked
replan_point = [3.5 5];
[route_full, route_length] = fcn_MedialAxis_replanWrapper(replan_point, finish_xy, 0, 1);

figure(figNum); clf; hold on; axis equal;
cellfun(@(v) fill(v(:,1),v(:,2),[0.7 0.7 1]), polytope_vertices);
plot(first_route(:,1),first_route(:,2),'k-','LineWidth',2);
plot(route_full(:,1),route_full(:,2),'g--','LineWidth',2);

assert(isequal(route_full(1,:),replan_point));
assert(isequal(route_full(end,:),finish_xy));
assert(fcn_INTERNAL_staysOutOfBlockedPart(route_full));
assert(route_length>19 && route_length<21); % back, around one box, and on

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Tests: figures start with 2
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% TEST case: the plot goes into the figure asked for
figNum = 20101;
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5]; % four equal boxes, with corridors 1 wide
boxes = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];
% each case first plans, then finds the way blocked at (3.5, 5)
fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=-1); % each case replans the same plan
[routeXY, routeLength, narrowest] = fcn_MedialAxis_replanWrapper([3.5 5], [7.5 5], 0, 1, FigNum=figNum);
figHandle = findall(groot,'Type','figure','Number',figNum);
assert(isscalar(figHandle) && ~isempty(findobj(figHandle,'Type','axes')));

%% TEST case: finish in the blocked corridor, no option given: stop (W006)
% The corridor from (0.5, 5) to (5, 5). The vehicle is at (1.5, 5), and the
% finish 2 ahead of it, at (3.5, 5)
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3.5 5], boundary_verts, 0, 1);
[route_full, route_length, route_choke, replan_outcome] = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1);
assert(isempty(route_full) && isnan(route_length) && isnan(route_choke));
assert(strcmp(replan_outcome,'stopped'));

%% TEST case: finish in the blocked corridor: go around
% Back 1, down 4.5, right 4.5, up 4.5, and left 1.5: about 16
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3.5 5], boundary_verts, 0, 1);
[route_full, route_length, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1, FinishInBlockedCorridor='go around');
assert(strcmp(replan_outcome,'new route'));
assert(isequal(route_full(end,:),[3.5 5]));
assert(route_length>15.5 && route_length<17.5);
assert(max(route_full(:,1))>4.5); % it comes back from the other end

%% TEST case: finish in the blocked corridor: drive on
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3.5 5], boundary_verts, 0, 1);
[route_full, route_length, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1, FinishInBlockedCorridor='drive on');
assert(strcmp(replan_outcome,'new route'));
assert(isequal(route_full(end,:),[3.5 5]));
assert(route_length>1.9 && route_length<2.3);

%% TEST case: the distance to the blockage settles it, whatever the option says
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
choices = {'stop','go around','drive on'};
for ith_choice = 1:3
    % 1 ahead, before the finish: go around
    fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3.5 5], boundary_verts, 0, 1);
    [~, route_length, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1, FinishInBlockedCorridor=choices{ith_choice}, BlockageDistance=1);
    assert(strcmp(replan_outcome,'new route') && route_length>15.5 && route_length<17.5);

    % 3 ahead, beyond the finish: drive on
    fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3.5 5], boundary_verts, 0, 1);
    [~, route_length, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1, FinishInBlockedCorridor=choices{ith_choice}, BlockageDistance=3);
    assert(strcmp(replan_outcome,'new route') && route_length>1.9 && route_length<2.3);
end

%% TEST case: after a stop, ask again from the same place, or from further on
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
finish_xy = [3.5 5];
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], finish_xy, boundary_verts, 0, 1);
[~, ~, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([1.5 5], finish_xy, 0, 1);
assert(strcmp(replan_outcome,'stopped'));
[~, route_length] = fcn_MedialAxis_replanWrapper([1.5 5], finish_xy, 0, 1, FinishInBlockedCorridor='drive on');
assert(route_length>1.9 && route_length<2.3);
[~, ~, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([2.5 5], finish_xy, 0, 1);
assert(strcmp(replan_outcome,'stopped'));
[~, route_length] = fcn_MedialAxis_replanWrapper([2.5 5], finish_xy, 0, 1, FinishInBlockedCorridor='go around');
assert(route_length>16.5 && route_length<18.5); % 1 longer than from (1.5, 5)

% After a stop, a finish elsewhere: the corridor is still blocked ahead
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], finish_xy, boundary_verts, 0, 1);
fcn_MedialAxis_replanWrapper([3 5], finish_xy, 0, 1);
[route_full, route_length, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([3 5], [7.5 5], 0, 1);
assert(strcmp(replan_outcome,'new route') && fcn_INTERNAL_staysOutOfBlockedPart(route_full));
assert(route_length>18 && route_length<21); % back 2.5, around 13.5, and on 2.5

%% TEST case: a stop, then a second call, equals that second call made first
% The same route, and the same memory for later calls. Tried without and with a
% corridor blocked earlier on the way
global medial_axis_graph denylist_route_chain_ids
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
finish_xy = [3.5 5];
secondCalls = {{'FinishInBlockedCorridor','stop'}, {'FinishInBlockedCorridor','go around'}, ...
    {'FinishInBlockedCorridor','drive on'}, {'BlockageDistance',1}, {'BlockageDistance',3}};
for flagBlockedEarlier = [false true]
    for ith_call = 1:numel(secondCalls)
        bothWays = cell(1,2);
        for flagStopFirst = [false true]
            if flagBlockedEarlier
                % the left corridor is blocked: over the top, and in from the right
                fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 7.5], [0.5 2.5], boundary_verts, 0, 1);
                fcn_MedialAxis_replanWrapper([0.5469 5.9375], finish_xy, 0, 1);
                vehicle_xy = [4.5 5];
            else
                fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], finish_xy, boundary_verts, 0, 1);
                vehicle_xy = [1.5 5];
            end
            if flagStopFirst
                [~, ~, ~, replan_outcome] = fcn_MedialAxis_replanWrapper(vehicle_xy, finish_xy, 0, 1);
                assert(strcmp(replan_outcome,'stopped'));
            end
            [route_full, route_length, route_choke, replan_outcome] = fcn_MedialAxis_replanWrapper(vehicle_xy, finish_xy, 0, 1, secondCalls{ith_call}{:});
            bothWays{1+flagStopFirst} = {route_full, route_length, route_choke, replan_outcome, medial_axis_graph, denylist_route_chain_ids};
        end
        assert(isequaln(bothWays{1}(1:4),bothWays{2}(1:4)), 'The routes differ, call %d', ith_call);
        assert(isequaln(bothWays{1}(5:6),bothWays{2}(5:6)), 'The memory differs, call %d', ith_call);
    end
end

%% TEST case: the finish so close ahead that no triangle is between
% Both (3, 5) and (3.5, 5) are nearest to the triangle center at (3.19, 5)
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
finish_xy = [3.5 5];
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], finish_xy, boundary_verts, 0, 1);
[~, ~, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([3 5], finish_xy, 0, 1);
assert(strcmp(replan_outcome,'stopped'));
[route_full, route_length] = fcn_MedialAxis_replanWrapper([3 5], finish_xy, 0, 1, FinishInBlockedCorridor='go around');
assert(route_length>17 && route_length<19); % back 2.5, around 13.5, and 1.5
assert(min(route_full(end-3:end,1))>=3.5); % it does not pass the finish
% plan anew: on the route that goes around, the vehicle would face back
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], finish_xy, boundary_verts, 0, 1);
[~, route_length] = fcn_MedialAxis_replanWrapper([3 5], finish_xy, 0, 1, FinishInBlockedCorridor='drive on');
assert(route_length<0.7);
% drive on, then find the way blocked again a little further: stop
[~, ~, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([3.2 5], finish_xy, 0, 1);
assert(strcmp(replan_outcome,'stopped'));

%% TEST case: the distance is compared with the finish's own place
% The finish is 2 ahead of the vehicle; its nearest triangle only 1.75
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3.5 5], boundary_verts, 0, 1);
[~, route_length] = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1, BlockageDistance=1.9);
assert(route_length>15.5 && route_length<17.5);
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3.5 5], boundary_verts, 0, 1);
[~, route_length] = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1, BlockageDistance=2.1);
assert(route_length>1.9 && route_length<2.3);

%% TEST case: going around, no part of the route is between vehicle and finish
% The nearest triangle centers can lie between the two: at (2.31, 5) for the
% vehicle at (2.1, 5), and at (3.19, 5) for the finish at (3.5, 5)
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3.5 5], boundary_verts, 0, 1);
route_full = fcn_MedialAxis_replanWrapper([2.1 5], [3.5 5], 0, 1, FinishInBlockedCorridor='go around');
is_between = abs(route_full(:,2)-5)<0.5 & route_full(:,1)>2.1 & route_full(:,1)<3.5;
assert(~any(is_between));

%% TEST case: driving on, the route goes neither back nor past the finish
% The nearest triangle centers are at (1.44, 5), behind the vehicle at
% (1.7, 5), and at (3.19, 5), past the finish at (3, 5)
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3 5], boundary_verts, 0, 1);
[route_full, route_length] = fcn_MedialAxis_replanWrapper([1.7 5], [3 5], 0, 1, BlockageDistance=1.35);
assert(all(diff(route_full(:,1))>=0));
assert(route_length>=1.3 && route_length<1.5);

%% TEST case: gone around, and blocked from the other side too: no way around
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
finish_xy = [2.5 5];
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], finish_xy, boundary_verts, 0, 1);
fcn_MedialAxis_replanWrapper([1.5 5], finish_xy, 0, 1, FinishInBlockedCorridor='go around');
[route_full, route_length, route_choke, replan_outcome] = fcn_MedialAxis_replanWrapper([4 5], finish_xy, 0, 1, FinishInBlockedCorridor='go around');
assert(isempty(route_full) && isnan(route_length) && isnan(route_choke));
assert(strcmp(replan_outcome,'no way around'));

%% TEST case: a finish at the corridor's far end is not inside it
% Any blockage in the corridor is then before the finish: go around, as always
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [5 5], boundary_verts, 0, 1);
[~, route_length, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([1.5 5], [5 5], 0, 1);
assert(strcmp(replan_outcome,'new route') && route_length>14 && route_length<16);

%% TEST case: the plot of a stop
figNum = 20102;
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3.5 5], boundary_verts, 0, 1);
fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1, FigNum=figNum);
figHandle = findall(groot,'Type','figure','Number',figNum);
assert(isscalar(figHandle) && ~isempty(findobj(figHandle,'Type','axes')));

%% TEST case: wrong options are errors
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [3.5 5], boundary_verts, 0, 1);
wrongOptions = {{'FinishInBlockedCorridor','fly over'}, {'BlockageDistance',-1}, {'BlockageDistance',[1 2]}};
for ith_wrong = 1:numel(wrongOptions)
    errorID = '';
    try
        fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1, wrongOptions{ith_wrong}{:});
    catch ME
        errorID = ME.identifier;
    end
    assert(strcmp(errorID,'MedialAxis:replanWrapper:badOption'));
end

%% TEST case: a wrong input is an error with its own ID
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5]; % four equal boxes, with corridors 1 wide
boxes = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];
% each case first plans, then finds the way blocked at (3.5, 5)
didError = false;
try
    fcn_MedialAxis_replanWrapper([3.5 5 0], [7.5 5], 0, 1);
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:replanWrapper:badPoint'));
end
assert(didError);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Fast mode tests: figures start with 8
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% FAST case: no figure, and fast mode, give the same results
figNum = 80001;
close all;
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5]; % four equal boxes, with corridors 1 wide
boxes = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];
% each case first plans, then finds the way blocked at (3.5, 5)
fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=-1); % each case replans the same plan
[routeXY, routeLength, narrowest] = fcn_MedialAxis_replanWrapper([3.5 5], [7.5 5], 0, 1, FigNum=[]);
results.routeXY = routeXY; results.routeLength = routeLength; results.narrowest = narrowest;
fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=-1); % each case replans the same plan
[routeXY, routeLength, narrowest] = fcn_MedialAxis_replanWrapper([3.5 5], [7.5 5], 0, 1, FigNum=-1);
assert(isequaln(routeXY,results.routeXY) && isequaln(routeLength,results.routeLength) && isequaln(narrowest,results.narrowest));
assert(isempty(findall(groot,'Type','figure')));

%% FAST case: compare the speeds
figNum = 80003;
Niterations = 20;
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5]; % four equal boxes, with corridors 1 wide
boxes = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];
% each case first plans, then finds the way blocked at (3.5, 5)
fprintf(1,'Timing %.0f calls in each of two modes (a few seconds at most)...\n', Niterations);
fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=-1); % each case replans the same plan
tic;
for ith_test = 1:Niterations
    fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=-1);
    [routeXY, routeLength, narrowest] = fcn_MedialAxis_replanWrapper([3.5 5], [7.5 5], 0, 1, FigNum=[]);
end
slowTime = toc;
fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=-1); % each case replans the same plan
tic;
for ith_test = 1:Niterations
    fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=-1);
    [routeXY, routeLength, narrowest] = fcn_MedialAxis_replanWrapper([3.5 5], [7.5 5], 0, 1, FigNum=-1);
end
fastTime = toc;
fprintf(1,'Average time per call (ms): (planning anew each time) normal %.3f, fast mode %.3f\n',1000*slowTime/Niterations,1000*fastTime/Niterations);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Bug cases: figures start with 9
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% BUG case: the first route started inside the blocked corridor (B010)
% The new route went back to the junction and through the blocked corridor
global denylist_route_chain_ids
denylist_route_chain_ids = [];
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [2.5 5], [7.5 5], boundary_verts, 0, 1);
[route_full, route_length] = fcn_MedialAxis_replanWrapper([3.5 5], [7.5 5], 0, 1);
assert(fcn_INTERNAL_staysOutOfBlockedPart(route_full));
assert(route_length>19 && route_length<21);

%% BUG case: replanning at a junction (B009)
global denylist_route_chain_ids
denylist_route_chain_ids = [];
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [7.5 5], boundary_verts, 0, 1);
route_full = fcn_MedialAxis_replanWrapper([0.6 5], [7.5 5], 0, 1);
assert(fcn_INTERNAL_staysOutOfBlockedPart(route_full));

%% BUG case: a second replan stopped, although a way exists (MEDAX B002)
% From the upper left, down to the lower left. The left corridor is blocked at
% (0.5, 5.9), so the way goes over the top and down the middle, which is
% blocked too, at (5, 7.7). What is left: back up, right, down the right side,
% left through the middle, and down: 1.8 + 4.5 + 4.5 + 9 + 2.5, about 22.3
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
finish_xy = [0.5 2.5];
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 7.5], finish_xy, boundary_verts, 0, 1);
fcn_MedialAxis_replanWrapper([0.5469 5.9375], finish_xy, 0, 1);
[route_full, route_length] = fcn_MedialAxis_replanWrapper([5 7.6875], finish_xy, 0, 1);
assert(isequal(route_full(end,:),finish_xy));
assert(route_length>21.8 && route_length<23.3);
assert(max(route_full(:,1))>9); % down the right side

%% BUG case: a corridor stays blocked also when a later replan starts in it (B002)
% The left corridor, which goes around the lower left corner, is blocked at
% (0.4, 3.4). The vehicle turns back and is stopped again near (4.8, 0.5), at
% the other end of the same corridor. Both ways out are blocked: no route
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [2.5 5], boundary_verts, 0, 1);
fcn_MedialAxis_replanWrapper([0.4219 3.4375], [2.5 5], 0, 1);
flagWasRefused = false;
try
    fcn_MedialAxis_replanWrapper([4.8125 0.4531], [2.5 5], 0, 1);
catch ME
    flagWasRefused = contains(ME.message,'not connected');
end
assert(flagWasRefused);

%% BUG case: the wrong end of the corridor was taken for the way ahead (B003)
% From the left to the lower right, along the bottom. Blocked at (3.1, 0.5),
% the vehicle turns back, to go around by the left and the middle, and is
% stopped again at (2.3, 0.5), driving left. Both ways out of this corridor
% are blocked: no route. The second route starts in this corridor and later
% passes its right end, which was mistaken for the end behind the vehicle
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
finish_xy = [7.5 0.4];
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.4 2.5], finish_xy, boundary_verts, 0, 1);
fcn_MedialAxis_replanWrapper([3.0625 0.4531], finish_xy, 0, 1);
flagWasRefused = false;
try
    fcn_MedialAxis_replanWrapper([2.3125 0.5469], finish_xy, 0, 1);
catch ME
    flagWasRefused = contains(ME.message,'not connected');
end
assert(flagWasRefused);

%% BUG case: first start, vehicle and finish all in one corridor (W006)
% It stopped with "Arrays have incompatible sizes"
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
finish_xy = [3.5 5];
fcn_MedialAxis_plannerWrapper(polytope_vertices, [1 5], finish_xy, boundary_verts, 0, 1);
[~, ~, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([1.5 5], finish_xy, 0, 1);
assert(strcmp(replan_outcome,'stopped'));
[~, route_length] = fcn_MedialAxis_replanWrapper([1.5 5], finish_xy, 0, 1, FinishInBlockedCorridor='go around');
assert(route_length>15.5 && route_length<17.5);

%% BUG case: two triangles with one center, and only one is on the route (W006)
% The vehicle was then taken to be off its route, although it is on it
lows = [1.36 1.07; 5.76 1.46; 1.25 5.98; 5.57 5.98]; % lower left corners of four boxes
highs = [4.32 4.18; 8.98 4.47; 4.22 8.88; 8.63 8.65]; % upper right corners
polytope_vertices = cell(1,4);
for ith_box = 1:4
    polytope_vertices{ith_box} = [lows(ith_box,:); highs(ith_box,1) lows(ith_box,2); highs(ith_box,:); lows(ith_box,1) highs(ith_box,2)];
end
for finish_y = [6.66 6.7 6.74]
    finish_xy = [4.89 finish_y];
    fcn_MedialAxis_plannerWrapper(polytope_vertices, [4.89 8.2], finish_xy, [0 0; 10 0; 10 10; 0 10], 0, 1);
    [~, ~, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([4.89 7.1], finish_xy, 0, 1);
    assert(strcmp(replan_outcome,'stopped'));
end

%% BUG case: a route drove a blocked corridor from its other end (B006)
% In the left middle corridor, going right, the way is blocked at (2.5, 5). The
% vehicle goes around, and is right of the center when it is blocked again and
% sent back to the left side. Straight there, through the first blocked
% corridor from its other end, is 6 long. Around it is 1.5 + 3 times 4.5 = 15
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [2 5], [7.5 5], boundary_verts, 0, 1);
fcn_MedialAxis_replanWrapper([2.5 5], [7.5 5], 0, 1);
[route_full, route_length] = fcn_MedialAxis_replanWrapper([6.5 5], [0.5 5], 0, 1);
assert(route_length>14.5 && route_length<16.5);
assert(~any(abs(route_full(:,2)-5)<0.3 & route_full(:,1)>1 & route_full(:,1)<4.5));

%% BUG case: blocked from both ends, and the finish close to one place (B007)
% The finish is 0.2 past the first place, nearer to that triangle than to the
% next. The second route went back there and into the blocked stretch
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
finish_xy = [1.7 5];
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], finish_xy, boundary_verts, 0, 1);
[~, ~, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([1.5 5], finish_xy, 0, 1, FinishInBlockedCorridor='go around');
assert(strcmp(replan_outcome,'new route'));
[route_full, ~, ~, replan_outcome] = fcn_MedialAxis_replanWrapper([3.5 5], finish_xy, 0, 1, FinishInBlockedCorridor='go around');
assert(isempty(route_full) && strcmp(replan_outcome,'no way around'));

%% TEST case: no way left to a finish elsewhere, with and without output 4
% As in the case for B002 above. With the fourth output it is a result;
% without it, an error, as before that output existed
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [2.5 5], boundary_verts, 0, 1);
fcn_MedialAxis_replanWrapper([0.4219 3.4375], [2.5 5], 0, 1);
[route_full, route_length, route_choke, replan_outcome] = fcn_MedialAxis_replanWrapper([4.8125 0.4531], [2.5 5], 0, 1);
assert(isempty(route_full) && isnan(route_length) && isnan(route_choke));
assert(strcmp(replan_outcome,'no way around'));

%% Fail conditions
if 1==0
    % (none yet)
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes
% Four square boxes in a square room. Every corridor is 1 wide, and the two
% middle ones cross at (5,5)
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5];
polytope_vertices = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
boundary_verts = [0 0; 10 0; 10 10; 0 10];
end % Ends fcn_INTERNAL_fourBoxes

function isOut = fcn_INTERNAL_staysOutOfBlockedPart(route)
% True if no leg of the route crosses the line x = 4.2 in the middle corridor,
% which is ahead of the point where the way was blocked
isOut = true;
for ith_leg = 1:size(route,1)-1
    x = route(ith_leg:ith_leg+1,1); y = route(ith_leg:ith_leg+1,2);
    if (x(1)-4.2)*(x(2)-4.2)<=0 && x(1)~=x(2)
        yThere = interp1(x,y,4.2);
        if abs(yThere-5)<0.5, isOut = false; end
    end
end
end % Ends fcn_INTERNAL_staysOutOfBlockedPart
