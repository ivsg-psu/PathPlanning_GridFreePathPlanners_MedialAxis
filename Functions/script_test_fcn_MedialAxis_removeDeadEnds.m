% script_test_fcn_MedialAxis_removeDeadEnds
% Tests: fcn_MedialAxis_removeDeadEnds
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

%% DEMO case: a node with one neighbor is removed
% Three nodes in a row: 1 - 2 - 3. Nodes 1 and 3 are dead ends
adjacency_matrix = [1 1 0; 1 1 1; 0 1 1];
triangle_chains = {1, 2, [10 11 12]; 2, 1, [12 11 10]; 2, 3, [12 13]; 3, 2, [13 12]};
nodes = [10; 12; 13];
max_branching_factor = [1; 2; 1]; % number of neighbors of each node

[adjacency_matrix, triangle_chains, nodes] = fcn_MedialAxis_removeDeadEnds(adjacency_matrix, triangle_chains, nodes, max_branching_factor);

assert(isequal(adjacency_matrix,[0 0 0; 0 1 0; 0 0 0]));
assert(isequaln(nodes,[nan; 12; nan]));
assert(isequal(size(triangle_chains),[4 3]));          % the rows stay ...
assert(all(cellfun(@isempty,triangle_chains(:,3))));   % ... but the chains are empty

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Tests: figures start with 2
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% TEST case: without dead ends, nothing changes
adjacency_matrix = ones(3);
triangle_chains = {1, 2, [1 2]; 2, 1, [2 1]; 2, 3, [2 3]; 3, 2, [3 2]; 1, 3, [1 3]; 3, 1, [3 1]};
nodes = [1; 2; 3];
[new_matrix, new_chains, new_nodes] = fcn_MedialAxis_removeDeadEnds(adjacency_matrix, triangle_chains, nodes, [2; 2; 2]);
assert(isequal(new_matrix,adjacency_matrix));
assert(isequal(new_chains,triangle_chains));
assert(isequal(new_nodes,nodes));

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
[A, chains, nodeList] = fcn_MedialAxis_removeDeadEnds(A0, chains0, nodes0, branching, FigNum=figNum);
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
didError = false;
try
    fcn_MedialAxis_removeDeadEnds(A0, chains0, nodes0, branching(1:2));
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:removeDeadEnds:badGraph'));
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
[A, chains, nodeList] = fcn_MedialAxis_removeDeadEnds(A0, chains0, nodes0, branching, FigNum=[]);
results.A = A; results.chains = chains; results.nodeList = nodeList;
[A, chains, nodeList] = fcn_MedialAxis_removeDeadEnds(A0, chains0, nodes0, branching, FigNum=-1);
assert(isequaln(A,results.A) && isequaln(chains,results.chains) && isequaln(nodeList,results.nodeList));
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
fprintf(1,'Timing %.0f calls in each of two modes (a few seconds at most)...\n', Niterations);
tic;
for ith_test = 1:Niterations
    [A, chains, nodeList] = fcn_MedialAxis_removeDeadEnds(A0, chains0, nodes0, branching, FigNum=[]);
end
slowTime = toc;
tic;
for ith_test = 1:Niterations
    [A, chains, nodeList] = fcn_MedialAxis_removeDeadEnds(A0, chains0, nodes0, branching, FigNum=-1);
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
