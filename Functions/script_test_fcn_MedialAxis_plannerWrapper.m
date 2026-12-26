% script_test_fcn_MedialAxis_plannerWrapper
% Tests: fcn_MedialAxis_plannerWrapper
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of this test, with answers worked out by hand
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added the BUG case for B001: a new plan forgets blocked corridors
% - Added cases for the plot, a wrong input and fast mode (IVSG template)
% - Added the BUG case for B005: one or two obstacles

% TO DO:
% - (fill in items here)

%% Set up the workspace
close all

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Demos of code: figures start with 1
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% DEMO case: straight through the middle of four boxes
figNum = 10001;
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
start_xy  = [2.5 5];
finish_xy = [7.5 5];
min_corridor_width = 0; % every corridor is allowed
length_cost_weight = 1; % the shortest route

[route_full, route_length, route_choke] = fcn_MedialAxis_plannerWrapper(polytope_vertices, start_xy, finish_xy, boundary_verts, min_corridor_width, length_cost_weight);

figure(figNum); clf; hold on; axis equal;
cellfun(@(v) fill(v(:,1),v(:,2),[0.7 0.7 1]), polytope_vertices);
plot(route_full(:,1),route_full(:,2),'k-','LineWidth',2);

assert(isequal(route_full(1,:),start_xy));
assert(isequal(route_full(end,:),finish_xy));
assert(max(abs(route_full(:,2)-5))<1e-9); % on the center line
% The way is 5 long. The planner first goes to the nearest triangle center, at
% both ends, which adds less than 1
assert(route_length>=5 && route_length<6);
% The corridor is 1 wide; the estimate is the longest side of a triangle in it
assert(route_choke>=1 && route_choke<1.5);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Tests: figures start with 2
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% TEST case: no corridor is wide enough
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
flagWasRefused = false;
try
    fcn_MedialAxis_plannerWrapper(polytope_vertices, [2.5 5], [7.5 5], boundary_verts, 20, 1);
catch ME
    flagWasRefused = contains(ME.message,'not connected');
end
assert(flagWasRefused);

%% TEST case: the plot goes into the figure asked for
figNum = 20101;
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5]; % four equal boxes, with corridors 1 wide
boxes = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];
[routeXY, routeLength, narrowest] = fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=figNum);
figHandle = findall(groot,'Type','figure','Number',figNum);
assert(isscalar(figHandle) && ~isempty(findobj(figHandle,'Type','axes')));

%% TEST case: a wrong input is an error with its own ID
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5]; % four equal boxes, with corridors 1 wide
boxes = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];
didError = false;
try
    fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 NaN], room, 0, 1);
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:plannerWrapper:badPoint'));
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
[routeXY, routeLength, narrowest] = fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=[]);
results.routeXY = routeXY; results.routeLength = routeLength; results.narrowest = narrowest;
[routeXY, routeLength, narrowest] = fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=-1);
assert(isequaln(routeXY,results.routeXY) && isequaln(routeLength,results.routeLength) && isequaln(narrowest,results.narrowest));
assert(isempty(findall(groot,'Type','figure')));

%% FAST case: compare the speeds
figNum = 80003;
Niterations = 20;
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5]; % four equal boxes, with corridors 1 wide
boxes = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];
fprintf(1,'Timing %.0f calls in each of two modes (a few seconds at most)...\n', Niterations);
tic;
for ith_test = 1:Niterations
    [routeXY, routeLength, narrowest] = fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=[]);
end
slowTime = toc;
tic;
for ith_test = 1:Niterations
    [routeXY, routeLength, narrowest] = fcn_MedialAxis_plannerWrapper(boxes, [0.5 2.5], [7.5 5], room, 0, 1, FigNum=-1);
end
fastTime = toc;
fprintf(1,'Average time per call (ms): normal %.3f, fast mode %.3f\n',1000*slowTime/Niterations,1000*fastTime/Niterations);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Bug cases: figures start with 9
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% BUG case: the start is at a junction of corridors (B009)
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
[route_full, route_length] = fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 5], [7.5 5], boundary_verts, 0, 1);
assert(isequal(route_full(1,:),[0.5 5]));
assert(route_length>=7 && route_length<8);

%% BUG case: a new plan kept the corridors blocked on the last map (MEDAX B001)
% The row numbers of the old blocked corridors blocked unrelated corridors of
% the new map. A new plan must forget them, and callers change nothing.
global denylist_route_chain_ids %#ok<GVMIS>
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [7.5 5], boundary_verts, 0, 1);
fcn_MedialAxis_replanWrapper([3.5 5], [7.5 5], 0, 1);
assert(~isempty(denylist_route_chain_ids)); % the replan blocked a corridor
fcn_MedialAxis_plannerWrapper(polytope_vertices, [0.5 2.5], [7.5 5], boundary_verts, 0, 1);
assert(isempty(denylist_route_chain_ids));  % the new plan forgot it

%% BUG case: maps with one or two obstacles stopped the planner (MEDAX B005)
% Two long blocks: up 1 to the gap at y = 5, 8.4 along it, and down 1, about
% 10.4. Pruning took both junctions for dead ends, and removed everything
room = [0 0; 10 0; 10 10; 0 10];
twoBlocks = {[1.5 1.5; 8.5 1.5; 8.5 4.75; 1.5 4.75], [1.5 5.25; 8.5 5.25; 8.5 8.5; 1.5 8.5]};
[routeXY, routeLength] = fcn_MedialAxis_plannerWrapper(twoBlocks, [0.8 4], [9.2 4], room, 0, 1);
assert(isequal(routeXY(end,:),[9.2 4]));
assert(routeLength>10 && routeLength<11.2);

% One square: 0.7 to the middle of the left corridor, 2.5 down, 7 across, 2.5
% up and 0.7 to the finish: 13.4. The line goes from triangle to triangle, so
% it zigzags a little and is a few percent longer. Over the top: 17.4
oneSquare = {[3 3; 7 3; 7 7; 3 7]};
[routeXY, routeLength] = fcn_MedialAxis_plannerWrapper(oneSquare, [0.8 4], [9.2 4], room, 0, 1);
assert(isequal(routeXY(end,:),[9.2 4]));
assert(routeLength>12.4 && routeLength<15);
assert(min(routeXY(:,2))<2); % below the square, the shorter side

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
