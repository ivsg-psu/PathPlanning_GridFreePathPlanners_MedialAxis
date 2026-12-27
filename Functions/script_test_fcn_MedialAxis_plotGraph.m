% script_test_fcn_MedialAxis_plotGraph
% Tests: fcn_MedialAxis_plotGraph
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of this test

%% Set up the workspace
close all

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Demos of code: figures start with 1
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% DEMO case: the corridors around four boxes
figNum = 10001;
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

% The call:
%   chains2, nodes1 - the graph, from fcn_MedialAxis_pruneGraph
%   xcc, ycc        - the triangles' circumcenters
%   Polytopes       - the room, then the boxes
%   FigNum          - the figure to plot into
axesHandle = fcn_MedialAxis_plotGraph(chains2, nodes1, xcc, ycc, Polytopes=polytopes, FigNum=figNum);

% For automatic testing only: the center lines, the junctions and the boxes
lineHandle = findobj(axesHandle,'DisplayName','Middle of the corridors');
numPoints = sum(cellfun(@numel,chains2(:,3)));
assert(nnz(~isnan(get(lineHandle,'XData')))==numPoints);
assert(numel(get(findobj(axesHandle,'DisplayName','Where corridors meet'),'XData'))==nnz(~isnan(nodes1)));
assert(numel(findall(axesHandle,'Type','patch'))==4);

%% DEMO case: colored by corridor width
figNum = 10002;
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
axesHandle = fcn_MedialAxis_plotGraph(chains2, nodes1, xcc, ycc, Polytopes=polytopes, ColorBy='width', FigNum=figNum);

% For automatic testing only: the color limits are the smallest and largest width
assert(abs(axesHandle.CLim(1)-min([chains2{:,4}]))<1e-9 && abs(axesHandle.CLim(2)-max([chains2{:,4}]))<1e-9);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Tests: figures start with 2
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% TEST case: a graph with no corridor left can be drawn too
axesHandle = fcn_MedialAxis_plotGraph({1, 2, []}, [NaN; NaN], [0; 1], [0; 1], FigNum=20001);
assert(isgraphics(axesHandle));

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
axesHandle = fcn_MedialAxis_plotGraph(chains2, nodes1, xcc, ycc, Polytopes=polytopes, FigNum=figNum);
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
    fcn_MedialAxis_plotGraph(chains2, nodes1, xcc, ycc, ColorBy='depth');
catch ME
    didError = true;
    assert(strcmp(ME.identifier,'MedialAxis:plotGraph:badOption'));
end
assert(didError);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Fast mode tests: figures start with 8
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% FAST case: with FigNum=-1 nothing is plotted
figNum = 80002;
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
numFigures = numel(findall(groot,'Type','figure'));
axesHandle = fcn_MedialAxis_plotGraph(chains2, nodes1, xcc, ycc, Polytopes=polytopes, FigNum=-1);
assert(isempty(axesHandle));
assert(numel(findall(groot,'Type','figure'))==numFigures);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Bug cases: figures start with 9
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% (none yet)

%% Fail conditions
if 1==0
    % (none yet)
end
