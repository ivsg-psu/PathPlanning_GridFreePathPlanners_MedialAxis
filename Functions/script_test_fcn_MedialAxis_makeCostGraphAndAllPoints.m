% script_test_fcn_MedialAxis_makeCostGraphAndAllPoints
% Tests: fcn_MedialAxis_makeCostGraphAndAllPoints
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

%% DEMO case: the cheapest chain gives the cost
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
w = 1;                         % 1: only length counts
min_corridor_width = 0;        % 0: every width is allowed
denylist_route_chain_ids = []; % no chain is blocked

[new_matrix, cgraph, all_pts, start, finish, best_chain_idx_matrix] = fcn_MedialAxis_makeCostGraphAndAllPoints(adjacency_matrix, triangle_chains, nodes, xcc, ycc, 1, 1, 4, 3, w, min_corridor_width, denylist_route_chain_ids);

assert(isequal(new_matrix,adjacency_matrix));
assert(isequaln(cgraph,[0 2 nan; 2 0 1; nan 1 0]));
assert(isequaln(best_chain_idx_matrix,[nan 1 nan; 2 nan 5; nan 6 nan]));
assert(isequal(all_pts,[0 0 1; 2 0 2; 3 0 3]));
assert(isequal(start,[0 0 1]));
assert(isequal(finish,[3 0 3]));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Tests: figures start with 2
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% TEST case: weight, smallest width and blocked chains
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
% w = 0: only width counts, so the wide chain wins; its cost is 1/width
[~, cgraph, ~, ~, ~, best] = fcn_MedialAxis_makeCostGraphAndAllPoints(adjacency_matrix, triangle_chains, nodes, xcc, ycc, 1, 1, 4, 3, 0, 0, []);
assert(cgraph(1,2)==1/4 && best(1,2)==3);

% Only corridors wider than 1.5: nodes 2 and 3 are no longer joined
new_matrix = fcn_MedialAxis_makeCostGraphAndAllPoints(adjacency_matrix, triangle_chains, nodes, xcc, ycc, 1, 1, 4, 3, 1, 1.5, []);
assert(isequal(new_matrix,[1 1 0; 1 1 0; 0 0 1]));

% Chain 1 is blocked: from 1 to 2 the longer chain is used, back it is not
[~, cgraph, ~, ~, ~, best] = fcn_MedialAxis_makeCostGraphAndAllPoints(adjacency_matrix, triangle_chains, nodes, xcc, ycc, 1, 1, 4, 3, 1, 0, 1);
assert(cgraph(1,2)==3 && best(1,2)==3);
assert(cgraph(2,1)==2 && best(2,1)==2);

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
[A, costs, points] = fcn_MedialAxis_makeCostGraphAndAllPoints(A4, chains4, nodes4, xcc, ycc, startTri, startNode, finishTri, finishNode, 1, 0, [], FigNum=figNum);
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
didError = false;
try
    fcn_MedialAxis_makeCostGraphAndAllPoints(A4, chains4, nodes4, xcc, ycc, startTri, startNode, finishTri, finishNode, 2, 0, []);
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:makeCostGraphAndAllPoints:badOption'));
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
[A, costs, points] = fcn_MedialAxis_makeCostGraphAndAllPoints(A4, chains4, nodes4, xcc, ycc, startTri, startNode, finishTri, finishNode, 1, 0, [], FigNum=[]);
results.A = A; results.costs = costs; results.points = points;
[A, costs, points] = fcn_MedialAxis_makeCostGraphAndAllPoints(A4, chains4, nodes4, xcc, ycc, startTri, startNode, finishTri, finishNode, 1, 0, [], FigNum=-1);
assert(isequaln(A,results.A) && isequaln(costs,results.costs) && isequaln(points,results.points));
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
fprintf(1,'Timing %.0f calls in each of two modes (a few seconds at most)...\n', Niterations);
tic;
for ith_test = 1:Niterations
    [A, costs, points] = fcn_MedialAxis_makeCostGraphAndAllPoints(A4, chains4, nodes4, xcc, ycc, startTri, startNode, finishTri, finishNode, 1, 0, [], FigNum=[]);
end
slowTime = toc;
tic;
for ith_test = 1:Niterations
    [A, costs, points] = fcn_MedialAxis_makeCostGraphAndAllPoints(A4, chains4, nodes4, xcc, ycc, startTri, startNode, finishTri, finishNode, 1, 0, [], FigNum=-1);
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
