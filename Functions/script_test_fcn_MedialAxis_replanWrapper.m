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
