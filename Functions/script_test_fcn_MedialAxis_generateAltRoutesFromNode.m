% script_test_fcn_MedialAxis_generateAltRoutesFromNode
% Tests: fcn_MedialAxis_generateAltRoutesFromNode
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

%% DEMO case: three ways out of the junction on the left
shrunk_polytopes = fcn_INTERNAL_fourBoxPolytopes;
[adjacency_matrix, triangle_chains, nodes, xcc, ycc, tr] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(shrunk_polytopes, 0.5, 0);
[adjacency_matrix, triangle_chains, nodes] = fcn_MedialAxis_pruneGraph(adjacency_matrix, triangle_chains, nodes, xcc, ycc, shrunk_polytopes, 0);
[triangle_chains, max_side_lengths_per_tri] = fcn_MedialAxis_addCostsToTriangleChains(triangle_chains, nodes, xcc, ycc, tr, shrunk_polytopes, 0);
finish_xy = [7.5 5];
[adjacency_matrix, triangle_chains, nodes, finish_closest_tri, finish_closest_node] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains(finish_xy, adjacency_matrix, triangle_chains, nodes, xcc, ycc, max_side_lengths_per_tri);

% The junction on the left, where the middle corridor meets the outer one
kept = find(~isnan(nodes));
[~, nearest] = min(hypot(xcc(nodes(kept))-0.5, ycc(nodes(kept))-5));
idx_of_start_node = kept(nearest);

[alternate_routes, ~, ~, smallest_corridors, route_lengths] = fcn_MedialAxis_generateAltRoutesFromNode(idx_of_start_node, adjacency_matrix, triangle_chains, nodes, xcc, ycc, finish_xy, finish_closest_tri, finish_closest_node, 1, 0, []);

assert(length(alternate_routes)==3);
for ith_route = 1:3
    route = alternate_routes{ith_route};
    assert(hypot(route(1,1)-0.5,route(1,2)-5)<0.5);
    assert(isequal(route(end,:),finish_xy));
    assert(abs(route_lengths(ith_route)-sum(vecnorm(diff(route),2,2)))<1e-9);
end
% The shortest goes through the middle: about 7 long. The two around are longer
sortedLengths = sort(route_lengths);
assert(sortedLengths(1)>=7-0.5 && sortedLengths(1)<8);
assert(sortedLengths(2)>14);
assert(all(smallest_corridors>=1)); % no corridor is narrower than 1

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
[A3, chains3, nodes3, startTri, startNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([0.5 2.5], A1, chains2, nodes1, xcc, ycc, sideLengths, FigNum=-1);
[A4, chains4, nodes4, finishTri, finishNode] = fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains([7.5 5], A3, chains3, nodes3, xcc, ycc, sideLengths, FigNum=-1);
[routes, routeNodes, routeChains, narrowest, routeLengths] = fcn_MedialAxis_generateAltRoutesFromNode(find(~isnan(nodes1),1), A4, chains4, nodes4, xcc, ycc, [7.5 5], finishTri, finishNode, 1, 0, [], FigNum=figNum);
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
    fcn_MedialAxis_generateAltRoutesFromNode(0, A4, chains4, nodes4, xcc, ycc, [7.5 5], finishTri, finishNode, 1, 0, []);
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:generateAltRoutesFromNode:badNode'));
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
[routes, routeNodes, routeChains, narrowest, routeLengths] = fcn_MedialAxis_generateAltRoutesFromNode(find(~isnan(nodes1),1), A4, chains4, nodes4, xcc, ycc, [7.5 5], finishTri, finishNode, 1, 0, [], FigNum=[]);
results.routes = routes; results.routeNodes = routeNodes; results.routeChains = routeChains; results.narrowest = narrowest; results.routeLengths = routeLengths;
[routes, routeNodes, routeChains, narrowest, routeLengths] = fcn_MedialAxis_generateAltRoutesFromNode(find(~isnan(nodes1),1), A4, chains4, nodes4, xcc, ycc, [7.5 5], finishTri, finishNode, 1, 0, [], FigNum=-1);
assert(isequaln(routes,results.routes) && isequaln(routeNodes,results.routeNodes) && isequaln(routeChains,results.routeChains) && isequaln(narrowest,results.narrowest) && isequaln(routeLengths,results.routeLengths));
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
    [routes, routeNodes, routeChains, narrowest, routeLengths] = fcn_MedialAxis_generateAltRoutesFromNode(find(~isnan(nodes1),1), A4, chains4, nodes4, xcc, ycc, [7.5 5], finishTri, finishNode, 1, 0, [], FigNum=[]);
end
slowTime = toc;
tic;
for ith_test = 1:Niterations
    [routes, routeNodes, routeChains, narrowest, routeLengths] = fcn_MedialAxis_generateAltRoutesFromNode(find(~isnan(nodes1),1), A4, chains4, nodes4, xcc, ycc, [7.5 5], finishTri, finishNode, 1, 0, [], FigNum=-1);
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

function [polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes
% Four square boxes in a square room. Every corridor is 1 wide, and the two
% middle ones cross at (5,5)
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5];
polytope_vertices = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
boundary_verts = [0 0; 10 0; 10 10; 0 10];
end % Ends fcn_INTERNAL_fourBoxes

function shrunk_polytopes = fcn_INTERNAL_fourBoxPolytopes
% The same map as polytopes, with the room first
[polytope_vertices, boundary_verts] = fcn_INTERNAL_fourBoxes;
all_vertices = [{boundary_verts}, polytope_vertices];
for ith_poly = length(all_vertices):-1:1
    polytopes(ith_poly).vertices = all_vertices{ith_poly}([1:end 1],:); % close the shape
end
shrunk_polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
end % Ends fcn_INTERNAL_fourBoxPolytopes
