% script_test_fcn_MedialAxis_addCostsToTriangleChains
% Tests: fcn_MedialAxis_addCostsToTriangleChains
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

%% DEMO case: width and length of a chain of two triangles
% A rectangle of 2 by 1, cut into two triangles: the longest side of both is
% its diagonal
tr = triangulation([1 2 3; 2 4 3],[0 0; 2 0; 0 1; 2 1]);
% The centers are set by hand, 5 apart (3-4-5)
xcc = [0; 3];
ycc = [0; 4];
nodes = [1; 2];
triangle_chains = {1, 2, [1 2]; 2, 1, [2 1]};

[triangle_chains, max_side_lengths_per_tri] = fcn_MedialAxis_addCostsToTriangleChains(triangle_chains, nodes, xcc, ycc, tr, []);

assert(max(abs(max_side_lengths_per_tri-sqrt(5)))<1e-12);
assert(max(abs([triangle_chains{:,4}]-sqrt(5)))<1e-12); % corridor width
assert(max(abs([triangle_chains{:,5}]-5))<1e-12);       % length

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Tests: figures start with 2
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% TEST case: a chain that was removed gets NaN
tr = triangulation([1 2 3; 2 4 3],[0 0; 2 0; 0 1; 2 1]);
triangle_chains = {1, 2, [1 2]; 2, 1, []};
triangle_chains = fcn_MedialAxis_addCostsToTriangleChains(triangle_chains, [1; 2], [0; 3], [0; 4], tr, []);
assert(~isnan(triangle_chains{1,4}));
assert(isnan(triangle_chains{2,4}) && isnan(triangle_chains{2,5}));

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
[chains, sides] = fcn_MedialAxis_addCostsToTriangleChains(chains1, nodes1, xcc, ycc, tr, polytopes, FigNum=figNum);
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
didError = false;
try
    fcn_MedialAxis_addCostsToTriangleChains(chains1, nodes1, xcc(1:3), ycc, tr, polytopes);
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:addCostsToTriangleChains:badGraph'));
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
[chains, sides] = fcn_MedialAxis_addCostsToTriangleChains(chains1, nodes1, xcc, ycc, tr, polytopes, FigNum=[]);
results.chains = chains; results.sides = sides;
[chains, sides] = fcn_MedialAxis_addCostsToTriangleChains(chains1, nodes1, xcc, ycc, tr, polytopes, FigNum=-1);
assert(isequaln(chains,results.chains) && isequaln(sides,results.sides));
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
fprintf(1,'Timing %.0f calls in each of two modes (a few seconds at most)...\n', Niterations);
tic;
for ith_test = 1:Niterations
    [chains, sides] = fcn_MedialAxis_addCostsToTriangleChains(chains1, nodes1, xcc, ycc, tr, polytopes, FigNum=[]);
end
slowTime = toc;
tic;
for ith_test = 1:Niterations
    [chains, sides] = fcn_MedialAxis_addCostsToTriangleChains(chains1, nodes1, xcc, ycc, tr, polytopes, FigNum=-1);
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
