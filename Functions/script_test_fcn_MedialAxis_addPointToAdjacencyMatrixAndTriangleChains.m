% script_test_fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains
% Tests: fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of this test, with answers worked out by hand
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - This script has the full name of its function (69 characters) now, so that a
%   % search by name finds it
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added cases for the plot, a wrong input and fast mode (IVSG template)

% TO DO:
% - (fill in items here)

%% Set up the workspace
close all

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Demos of code: figures start with 1
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% DEMO case: a point beside the middle of a corridor
% One corridor along the x-axis: five triangles, with a node at each end
xcc = (0:4)';
ycc = zeros(5,1);
nodes = [1; 5];
adjacency_matrix = ones(2);
triangle_chains = {1, 2, 1:5, 1, 4; 2, 1, 5:-1:1, 1, 4};
max_side_lengths_per_tri = ones(5,1);
point_xy = [2.1 1]; % nearest to triangle 3, at (2,0)

[adjacency_matrix, triangle_chains, nodes, point_closest_tri, point_closest_node] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains(point_xy, adjacency_matrix, triangle_chains, nodes, xcc, ycc, max_side_lengths_per_tri);

assert(point_closest_tri==3);
assert(point_closest_node==3);
assert(isequal(nodes,[1; 5; 3]));
assert(isequal(adjacency_matrix,ones(3)));
assert(size(triangle_chains,1)==6); % four new chains, from and to both ends
assert(isequal([triangle_chains{3:6,5}],[2 2 2 2])); % each half is 2 long

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Tests: figures start with 2
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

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
[A, chains, nodeList, closestTri, closestNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5], A1, chains2, nodes1, xcc, ycc, sideLengths, FigNum=figNum);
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
didError = false;
try
    fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5 1], A1, chains2, nodes1, xcc, ycc, sideLengths);
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:addPointToAdjacencyMatrixAndTriangleChains:badPoint'));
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
[A, chains, nodeList, closestTri, closestNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5], A1, chains2, nodes1, xcc, ycc, sideLengths, FigNum=[]);
results.A = A; results.chains = chains; results.nodeList = nodeList; results.closestTri = closestTri; results.closestNode = closestNode;
[A, chains, nodeList, closestTri, closestNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5], A1, chains2, nodes1, xcc, ycc, sideLengths, FigNum=-1);
assert(isequaln(A,results.A) && isequaln(chains,results.chains) && isequaln(nodeList,results.nodeList) && isequaln(closestTri,results.closestTri) && isequaln(closestNode,results.closestNode));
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
fprintf(1,'Timing %.0f calls in each of two modes (a few seconds at most)...\n', Niterations);
tic;
for ith_test = 1:Niterations
    [A, chains, nodeList, closestTri, closestNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5], A1, chains2, nodes1, xcc, ycc, sideLengths, FigNum=[]);
end
slowTime = toc;
tic;
for ith_test = 1:Niterations
    [A, chains, nodeList, closestTri, closestNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5], A1, chains2, nodes1, xcc, ycc, sideLengths, FigNum=-1);
end
fastTime = toc;
fprintf(1,'Average time per call (ms): normal %.3f, fast mode %.3f\n',1000*slowTime/Niterations,1000*fastTime/Niterations);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Bug cases: figures start with 9
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% BUG case: a point nearest to an existing node adds nothing (B009)
xcc = (0:4)';
ycc = zeros(5,1);
nodes = [1; 5];
triangle_chains = {1, 2, 1:5, 1, 4; 2, 1, 5:-1:1, 1, 4};

[new_matrix, new_chains, new_nodes, point_closest_tri, point_closest_node] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([4.2 1], ones(2), triangle_chains, nodes, xcc, ycc, ones(5,1));

assert(point_closest_tri==5);
assert(point_closest_node==2); % one node, not two
assert(isequal(new_nodes,nodes));
assert(isequal(new_matrix,ones(2)));
assert(isequal(new_chains,triangle_chains));

%% Fail conditions
if 1==0
    % (none yet)
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% (none yet)
