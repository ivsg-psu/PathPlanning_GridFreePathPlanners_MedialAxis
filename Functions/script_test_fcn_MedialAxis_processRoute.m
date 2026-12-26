% script_test_fcn_MedialAxis_processRoute
% Tests: fcn_MedialAxis_processRoute
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of this test, with answers worked out by hand
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added cases for the plot, a wrong input and fast mode (IVSG template)

% TO DO:
% - (fill in items here)

%% Set up the workspace
close all

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Demos of code: figures start with 1
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% DEMO case: from nodes to a path of points
% A small graph made by hand. The triangles are only numbers here, and their
% centers are at (xcc, ycc). Nodes 1 and 2 are joined twice: by a short, narrow
% chain (width 2, length 2) and by a longer, wider one (width 4, length 3)
xcc = [0; 1; 2; 3; 1];
ycc = [0; 0; 0; 0; 1];
nodes = [1; 3; 4]; % triangle number of each node
adjacency_matrix = [1 1 0; 1 1 1; 0 1 1];
triangle_chains = {
    1, 2, [1 2 3], 2, 2
    2, 1, [3 2 1], 2, 2
    1, 2, [1 5 3], 4, 3
    2, 1, [3 5 1], 4, 3
    2, 3, [3 4],   1, 1
    3, 2, [4 3],   1, 1};
route = [0 0 1; 2 0 2; 3 0 3];                                  % x, y, node
best_chain_idx_matrix = [nan 1 nan; 2 nan 5; nan 6 nan];        % which chain to use
start_xy  = [-1 0];
finish_xy = [4 0];

[route_full, route_length, route_choke, route_triangle_chain, route_triangle_chain_ids] = fcn_MedialAxis_processRoute(route, triangle_chains, best_chain_idx_matrix, xcc, ycc, start_xy, finish_xy);

assert(isequal(route_full,[-1 0; 0 0; 1 0; 2 0; 3 0; 4 0]));
assert(abs(route_length-5)<1e-12);
assert(route_choke==1); % the narrowest of widths 2 and 1
assert(isequal(route_triangle_chain,[1 2 3 4])); % the shared node only once
assert(isequal(route_triangle_chain_ids,[1 5]));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Tests: figures start with 2
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% TEST case: two nodes that no chain joins give an error
% A small graph made by hand. The triangles are only numbers here, and their
% centers are at (xcc, ycc). Nodes 1 and 2 are joined twice: by a short, narrow
% chain (width 2, length 2) and by a longer, wider one (width 4, length 3)
xcc = [0; 1; 2; 3; 1];
ycc = [0; 0; 0; 0; 1];
nodes = [1; 3; 4]; % triangle number of each node
adjacency_matrix = [1 1 0; 1 1 1; 0 1 1];
triangle_chains = {
    1, 2, [1 2 3], 2, 2
    2, 1, [3 2 1], 2, 2
    1, 2, [1 5 3], 4, 3
    2, 1, [3 5 1], 4, 3
    2, 3, [3 4],   1, 1
    3, 2, [4 3],   1, 1};
flagWasRefused = false;
try
    fcn_MedialAxis_processRoute([0 0 1; 3 0 3], triangle_chains, nan(3), xcc, ycc, [-1 0], [4 0]);
catch ME
    flagWasRefused = contains(ME.message,'no triangle chain');
end
assert(flagWasRefused);

%% TEST case: the plot goes into the figure asked for
figNum = 20101;
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5]; % four equal boxes, with corridors 1 wide
boxes = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];
shapes = [{room}, boxes]; % the room comes first
clear polytopes
for ith_shape = numel(shapes):-1:1
    polytopes(ith_shape).vertices = shapes{ith_shape}([1:end 1],:);
end
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
[A0, chains0, nodes0, xcc, ycc, tr] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, 0.5, FigNum=-1);
branching = max(sum(A0,2),sum(A0,1)')-1; % how many nodes each node is joined to
[A1, chains1, nodes1] = fcn_MedialAxis_pruneGraph(A0, chains0, nodes0, xcc, ycc, polytopes, FigNum=-1);
[chains2, sideLengths] = fcn_MedialAxis_addCostsToTriangleChains(chains1, nodes1, xcc, ycc, tr, polytopes, FigNum=-1);
[A3, chains3, nodes3, startTri, startNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5], A1, chains2, nodes1, xcc, ycc, sideLengths, FigNum=-1);
[A4, chains4, nodes4, finishTri, finishNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([7.5 5], A3, chains3, nodes3, xcc, ycc, sideLengths, FigNum=-1);
[A5, costGraph, allPoints, ~, ~, bestChains] = fcn_MedialAxis_makeCostGraphAndAllPoints(A4, chains4, nodes4, xcc, ycc, startTri, startNode, finishTri, finishNode, 1, 0, [], FigNum=-1);
[~, routeNumbers] = fcn_AStar_planPath(A5, costGraph, [], startNode, finishNode, FigNum=-1);
route = allPoints(routeNumbers,:);
[routeXY, routeLength, narrowest] = fcn_MedialAxis_processRoute(route, chains4, bestChains, xcc, ycc, [0.5 2.5], [7.5 5], FigNum=figNum);
figHandle = findall(groot,'Type','figure','Number',figNum);
assert(isscalar(figHandle) && ~isempty(findobj(figHandle,'Type','axes')));

%% TEST case: a wrong input is an error with its own ID
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5]; % four equal boxes, with corridors 1 wide
boxes = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];
shapes = [{room}, boxes]; % the room comes first
clear polytopes
for ith_shape = numel(shapes):-1:1
    polytopes(ith_shape).vertices = shapes{ith_shape}([1:end 1],:);
end
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
[A0, chains0, nodes0, xcc, ycc, tr] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, 0.5, FigNum=-1);
branching = max(sum(A0,2),sum(A0,1)')-1; % how many nodes each node is joined to
[A1, chains1, nodes1] = fcn_MedialAxis_pruneGraph(A0, chains0, nodes0, xcc, ycc, polytopes, FigNum=-1);
[chains2, sideLengths] = fcn_MedialAxis_addCostsToTriangleChains(chains1, nodes1, xcc, ycc, tr, polytopes, FigNum=-1);
[A3, chains3, nodes3, startTri, startNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5], A1, chains2, nodes1, xcc, ycc, sideLengths, FigNum=-1);
[A4, chains4, nodes4, finishTri, finishNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([7.5 5], A3, chains3, nodes3, xcc, ycc, sideLengths, FigNum=-1);
[A5, costGraph, allPoints, ~, ~, bestChains] = fcn_MedialAxis_makeCostGraphAndAllPoints(A4, chains4, nodes4, xcc, ycc, startTri, startNode, finishTri, finishNode, 1, 0, [], FigNum=-1);
[~, routeNumbers] = fcn_AStar_planPath(A5, costGraph, [], startNode, finishNode, FigNum=-1);
route = allPoints(routeNumbers,:);
didError = false;
try
    fcn_MedialAxis_processRoute(route(:,1:2), chains4, bestChains, xcc, ycc, [0.5 2.5], [7.5 5]);
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:processRoute:badRoute'));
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
shapes = [{room}, boxes]; % the room comes first
clear polytopes
for ith_shape = numel(shapes):-1:1
    polytopes(ith_shape).vertices = shapes{ith_shape}([1:end 1],:);
end
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
[A0, chains0, nodes0, xcc, ycc, tr] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, 0.5, FigNum=-1);
branching = max(sum(A0,2),sum(A0,1)')-1; % how many nodes each node is joined to
[A1, chains1, nodes1] = fcn_MedialAxis_pruneGraph(A0, chains0, nodes0, xcc, ycc, polytopes, FigNum=-1);
[chains2, sideLengths] = fcn_MedialAxis_addCostsToTriangleChains(chains1, nodes1, xcc, ycc, tr, polytopes, FigNum=-1);
[A3, chains3, nodes3, startTri, startNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5], A1, chains2, nodes1, xcc, ycc, sideLengths, FigNum=-1);
[A4, chains4, nodes4, finishTri, finishNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([7.5 5], A3, chains3, nodes3, xcc, ycc, sideLengths, FigNum=-1);
[A5, costGraph, allPoints, ~, ~, bestChains] = fcn_MedialAxis_makeCostGraphAndAllPoints(A4, chains4, nodes4, xcc, ycc, startTri, startNode, finishTri, finishNode, 1, 0, [], FigNum=-1);
[~, routeNumbers] = fcn_AStar_planPath(A5, costGraph, [], startNode, finishNode, FigNum=-1);
route = allPoints(routeNumbers,:);
[routeXY, routeLength, narrowest] = fcn_MedialAxis_processRoute(route, chains4, bestChains, xcc, ycc, [0.5 2.5], [7.5 5], FigNum=[]);
results.routeXY = routeXY; results.routeLength = routeLength; results.narrowest = narrowest;
[routeXY, routeLength, narrowest] = fcn_MedialAxis_processRoute(route, chains4, bestChains, xcc, ycc, [0.5 2.5], [7.5 5], FigNum=-1);
assert(isequaln(routeXY,results.routeXY) && isequaln(routeLength,results.routeLength) && isequaln(narrowest,results.narrowest));
assert(isempty(findall(groot,'Type','figure')));

%% FAST case: compare the speeds
figNum = 80003;
Niterations = 20;
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5]; % four equal boxes, with corridors 1 wide
boxes = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];
shapes = [{room}, boxes]; % the room comes first
clear polytopes
for ith_shape = numel(shapes):-1:1
    polytopes(ith_shape).vertices = shapes{ith_shape}([1:end 1],:);
end
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
[A0, chains0, nodes0, xcc, ycc, tr] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, 0.5, FigNum=-1);
branching = max(sum(A0,2),sum(A0,1)')-1; % how many nodes each node is joined to
[A1, chains1, nodes1] = fcn_MedialAxis_pruneGraph(A0, chains0, nodes0, xcc, ycc, polytopes, FigNum=-1);
[chains2, sideLengths] = fcn_MedialAxis_addCostsToTriangleChains(chains1, nodes1, xcc, ycc, tr, polytopes, FigNum=-1);
[A3, chains3, nodes3, startTri, startNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5], A1, chains2, nodes1, xcc, ycc, sideLengths, FigNum=-1);
[A4, chains4, nodes4, finishTri, finishNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([7.5 5], A3, chains3, nodes3, xcc, ycc, sideLengths, FigNum=-1);
[A5, costGraph, allPoints, ~, ~, bestChains] = fcn_MedialAxis_makeCostGraphAndAllPoints(A4, chains4, nodes4, xcc, ycc, startTri, startNode, finishTri, finishNode, 1, 0, [], FigNum=-1);
[~, routeNumbers] = fcn_AStar_planPath(A5, costGraph, [], startNode, finishNode, FigNum=-1);
route = allPoints(routeNumbers,:);
fprintf(1,'Timing %.0f calls in each of two modes (a few seconds at most)...\n', Niterations);
tic;
for ith_test = 1:Niterations
    [routeXY, routeLength, narrowest] = fcn_MedialAxis_processRoute(route, chains4, bestChains, xcc, ycc, [0.5 2.5], [7.5 5], FigNum=[]);
end
slowTime = toc;
tic;
for ith_test = 1:Niterations
    [routeXY, routeLength, narrowest] = fcn_MedialAxis_processRoute(route, chains4, bestChains, xcc, ycc, [0.5 2.5], [7.5 5], FigNum=-1);
end
fastTime = toc;
fprintf(1,'Average time per call (ms): normal %.3f, fast mode %.3f\n',1000*slowTime/Niterations,1000*fastTime/Niterations);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Bug cases: figures start with 9
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% (none yet)

%% Fail conditions
if 1==0
    % (none yet)
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% (none yet)
