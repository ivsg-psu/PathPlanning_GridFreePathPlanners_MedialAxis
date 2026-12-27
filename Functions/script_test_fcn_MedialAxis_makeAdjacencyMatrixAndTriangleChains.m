% script_test_fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains
% Tests: fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of this test, with answers worked out by hand
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added the BUG case for B004: two junctions side by side
% - Added cases for the plot, a wrong input and fast mode (IVSG template)

% TO DO:
% - (fill in items here)

%% Set up the workspace
close all

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Demos of code: figures start with 1
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% DEMO case: four boxes in a room
shrunk_polytopes = fcn_INTERNAL_fourBoxPolytopes; % the room is the first polytope
resolution_scale = 0.5; % smaller: more triangles
flag_do_plot = 0;

[adjacency_matrix, triangle_chains, nodes, xcc, ycc, tr] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(shrunk_polytopes, resolution_scale, flag_do_plot);

Nnodes = length(nodes);
assert(isequal(size(adjacency_matrix),[Nnodes Nnodes]));
assert(isequal(adjacency_matrix,adjacency_matrix')); % joined both ways
assert(length(xcc)==size(tr.ConnectivityList,1) && length(ycc)==length(xcc));
for ith_chain = 1:size(triangle_chains,1)
    chain = triangle_chains{ith_chain,3};
    assert(chain(1)  ==nodes(triangle_chains{ith_chain,1})); % starts at its first node
    assert(chain(end)==nodes(triangle_chains{ith_chain,2})); % ends at its second node
end

% The middle corridor from left to right has its center line at y = 5
allTriangles = unique([triangle_chains{:,3}]);
x = xcc(allTriangles); y = ycc(allTriangles);
inCorridor = x>1.2 & x<4.3 & abs(y-5)<0.5;
assert(nnz(inCorridor)>=2);
assert(max(abs(y(inCorridor)-5))<1e-9);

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
[A, chains, nodeList, x, y] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, 0.5, FigNum=figNum);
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
didError = false;
try
    fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, -1);
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:makeAdjacencyMatrixAndTriangleChains:badOption'));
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
[A, chains, nodeList, x, y] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, 0.5, FigNum=[]);
results.A = A; results.chains = chains; results.nodeList = nodeList; results.x = x; results.y = y;
[A, chains, nodeList, x, y] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, 0.5, FigNum=-1);
assert(isequaln(A,results.A) && isequaln(chains,results.chains) && isequaln(nodeList,results.nodeList) && isequaln(x,results.x) && isequaln(y,results.y));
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
fprintf(1,'Timing %.0f calls in each of two modes (a few seconds at most)...\n', Niterations);
tic;
for ith_test = 1:Niterations
    [A, chains, nodeList, x, y] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, 0.5, FigNum=[]);
end
slowTime = toc;
tic;
for ith_test = 1:Niterations
    [A, chains, nodeList, x, y] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, 0.5, FigNum=-1);
end
fastTime = toc;
fprintf(1,'Average time per call (ms): normal %.3f, fast mode %.3f\n',1000*slowTime/Niterations,1000*fastTime/Niterations);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Bug cases: figures start with 9
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% BUG case: two junction triangles side by side stopped the function (MEDAX B004)
% On this map the first corridor explored has no triangle between its two
% junctions, and the function stopped with "Unrecognized function or variable
% 'is_dead_end'"
lows  = [1.3 1.4; 6.2 1.1; 1.5 5.6; 6.3 6.1]; % each box's lower left corner
highs = [4.0 3.8; 8.8 4.5; 4.1 8.9; 8.6 8.6]; % and its upper right one
all_vertices = {[0 0; 10 0; 10 10; 0 10]};
for ith_box = 1:4
    all_vertices{ith_box+1} = [lows(ith_box,:); highs(ith_box,1) lows(ith_box,2); highs(ith_box,:); lows(ith_box,1) highs(ith_box,2)];
end
clear polytopes
for ith_poly = length(all_vertices):-1:1
    polytopes(ith_poly).vertices = all_vertices{ith_poly}([1:end 1],:); % close the shape
end
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
[adjacency_matrix, triangle_chains, nodes] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, 0.5, 0);
assert(length(triangle_chains{1,3})==2); % the first corridor: just its two junctions
assert(isequal(adjacency_matrix,adjacency_matrix'));
for ith_chain = 1:size(triangle_chains,1)
    chain = triangle_chains{ith_chain,3};
    assert(chain(1)==nodes(triangle_chains{ith_chain,1}) && chain(end)==nodes(triangle_chains{ith_chain,2}));
end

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
