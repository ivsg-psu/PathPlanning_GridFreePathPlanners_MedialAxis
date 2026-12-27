% script_test_fcn_MedialAxis_pruneGraph
% Tests: fcn_MedialAxis_pruneGraph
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

%% DEMO case: through nodes and dead ends are both removed
% Nodes 1 to 4 are all joined to each other, except 1 and 3. Node 5 lies
% between 1 and 3, so it offers no choice (a through node)
nodes = (1:5)';
pairs = [1 2; 1 4; 2 3; 2 4; 3 4; 1 5; 5 3];
pairs = [pairs; fliplr(pairs)];
adjacency_matrix = eye(5);
adjacency_matrix(sub2ind([5 5],pairs(:,1),pairs(:,2))) = 1;
triangle_chains = [num2cell(pairs), num2cell(pairs,2)]; % each chain is just its two ends
% Add node 6, a dead end at node 2
nodes = [nodes; 6];
adjacency_matrix(6,6) = 1; adjacency_matrix(2,6) = 1; adjacency_matrix(6,2) = 1;
triangle_chains = [triangle_chains; {2, 6, [2 6]; 6, 2, [6 2]}];
xcc = (1:6)'; ycc = zeros(6,1); % only used for plots

[adjacency_matrix, triangle_chains, nodes] = fcn_MedialAxis_pruneGraph(adjacency_matrix, triangle_chains, nodes, xcc, ycc, []);

assert(isequaln(nodes,[1; 2; 3; 4; nan; nan]));
assert(isequal(adjacency_matrix(1:4,1:4),ones(4)));
assert(nnz(adjacency_matrix(5:6,:))==0 && nnz(adjacency_matrix(:,5:6))==0);
isKept = ~cellfun(@isempty,triangle_chains(:,3));
assert(nnz(isKept)==12); % six pairs of nodes, in both directions

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Tests: figures start with 2
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% TEST case: a graph without anything to remove stays the same
nodes = (1:4)';
[to, from] = find(~eye(4));
triangle_chains = [num2cell([from to]), num2cell([from to],2)];
[new_matrix, new_chains, new_nodes] = fcn_MedialAxis_pruneGraph(ones(4), triangle_chains, nodes, (1:4)', zeros(4,1), []);
assert(isequal(new_matrix,ones(4)));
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
[A, chains, nodeList] = fcn_MedialAxis_pruneGraph(A0, chains0, nodes0, xcc, ycc, polytopes, FigNum=figNum);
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
    fcn_MedialAxis_pruneGraph(A0(1:2,1:2), chains0, nodes0, xcc, ycc, polytopes);
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:pruneGraph:badGraph'));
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
[A, chains, nodeList] = fcn_MedialAxis_pruneGraph(A0, chains0, nodes0, xcc, ycc, polytopes, FigNum=[]);
results.A = A; results.chains = chains; results.nodeList = nodeList;
[A, chains, nodeList] = fcn_MedialAxis_pruneGraph(A0, chains0, nodes0, xcc, ycc, polytopes, FigNum=-1);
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
    [A, chains, nodeList] = fcn_MedialAxis_pruneGraph(A0, chains0, nodes0, xcc, ycc, polytopes, FigNum=[]);
end
slowTime = toc;
tic;
for ith_test = 1:Niterations
    [A, chains, nodeList] = fcn_MedialAxis_pruneGraph(A0, chains0, nodes0, xcc, ycc, polytopes, FigNum=-1);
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
