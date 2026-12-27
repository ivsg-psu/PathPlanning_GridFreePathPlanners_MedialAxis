%% script_demo_MedialAxis_planRoute
% Demo: plan a route along the middle of the corridors between obstacles, one
% step of the planner at a time: the corridors' center lines, what pruning
% leaves of them, and the route.
%
% How to run: first run script_demo_MedialAxis from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_MedialAxis_planRoute
% To open it at a chosen panel, set demoStartPanel first:
%       demoStartPanel = 3; script_demo_MedialAxis_planRoute
%
% It shows its work as panels in one figure, played by
% fcn_MedialAxis_demoPanels: the text at the top narrates each panel, and the
% buttons along the bottom go back and forward, pause, and change speed. It
% ends when the reader presses Close (or q, or Escape) or closes the figure.
%
% This script was written on 2026_12_26 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 3; % how long each step shows while playing

%% Check that this repo is set up
if ~exist('fcn_MedialAxis_plannerWrapper','file') || ~exist('fcn_MapGen_polytopesFillFieldsFromVertices','file')
	error('Run script_demo_MedialAxis first, from the repo root: it installs the libraries and puts this repo''s folders on the path.');
end

%% The goal, and the panel to start at
if exist('demoMenuChoice','var')
	demoLabel = sprintf('Demo %s', demoMenuChoice);
	clear demoMenuChoice
else
	demoLabel = 'Demo';
end
goalText = sprintf('%s: plan a route along the middle of the corridors', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: a room and its obstacles, one row [x y] per corner
roomXY = [0 0; 12 0; 12 10; 0 10];
obstaclesXY = { ...
	[1.2 1.3; 4.6 1.0; 5.0 3.9; 1.6 4.4], ...
	[6.6 1.2; 10.8 1.5; 8.9 4.6], ...
	[1.1 5.9; 3.9 5.6; 5.2 8.9; 1.4 8.7], ...
	[6.4 6.1; 10.9 6.0; 10.6 8.8; 7.0 8.6]};
startXY = [0.5 2.0];
finishXY = [11.4 8.0];

% The planner's first steps, one by one, for the pictures
allShapes = [{roomXY}, obstaclesXY];
clear mapPolytopes
for ith_shape = numel(allShapes):-1:1
	mapPolytopes(ith_shape).vertices = allShapes{ith_shape}([1:end 1],:);
end
mapPolytopes = fcn_MapGen_polytopesFillFieldsFromVertices(mapPolytopes);
[adjacencyMatrix, allChains, allNodes, xCenters, yCenters] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(mapPolytopes, 0.5);
[~, keptChains, keptNodes] = fcn_MedialAxis_pruneGraph(adjacencyMatrix, allChains, allNodes, xCenters, yCenters, mapPolytopes);

% The whole planner in one call: any corridor width is allowed (0), and only
% the length counts (1)
[routeXY, routeLength, routeWidth] = fcn_MedialAxis_plannerWrapper(obstaclesXY, startXY, finishXY, roomXY, 0, 1);

% What the drawing function needs, in one structure
sceneData.RoomXY = roomXY;
sceneData.ObstaclesXY = obstaclesXY;
sceneData.StartXY = startXY;
sceneData.FinishXY = finishXY;
sceneData.Centers = [xCenters yCenters];
sceneData.AllChains = allChains(:,3);
sceneData.KeptChains = keptChains(:,3);
sceneData.JunctionsXY = [xCenters(keptNodes(~isnan(keptNodes))) yCenters(keptNodes(~isnan(keptNodes)))];
sceneData.RouteXY = routeXY;

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): get from the start to the finish, as far as possible from every obstacle'}, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): a room with %.0f obstacles. Between them are corridors', numel(obstaclesXY))}, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: the middle of the free space between the obstacles: the medial axis'}, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: pruning keeps only the points where the route has a choice: %.0f of %.0f junctions are left (black)', size(sceneData.JunctionsXY,1), nnz(~isnan(allNodes)))}, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: the shortest route along these lines, %.1f long', routeLength)}, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): the route stays in the middle; its narrowest corridor is about %.1f wide.', routeWidth); ...
	'Notice: the route is not the shortest of all. It gives up some length to stay clear of the obstacles.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_MedialAxis_demoPanels(panels, Goal=goalText, FigureTag='script_demo_MedialAxis_planRoute', StartPanel=startPanel);


%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, secondsPerStep, drawFunction)
% One panel of one step, with the fields fcn_MedialAxis_demoPanels reads
panel.Lines = lines;
panel.Nsteps = 1;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage)
% Draws the scene up to a stage (1 the start and finish, 2 the obstacles, 3
% the whole medial axis, 4 the pruned one, 5 the route) into cleared axes
stepLines = {};
axis(demoAxes,'equal');
xlim(demoAxes,[-0.5 12.5]);
ylim(demoAxes,[-0.5 10.5]);
xlabel(demoAxes,'x');
ylabel(demoAxes,'y');

plot(demoAxes, sceneData.RoomXY([1:end 1],1), sceneData.RoomXY([1:end 1],2), 'k-', 'LineWidth', 2, 'DisplayName', 'The room');
if stage >= 2
	for ith_obstacle = 1:numel(sceneData.ObstaclesXY)
		cornersXY = sceneData.ObstaclesXY{ith_obstacle};
		obstacleHandle = fill(demoAxes, cornersXY(:,1), cornersXY(:,2), [0.75 0.75 1], 'EdgeColor', [0.3 0.3 0.8], 'DisplayName', 'Obstacles');
		if ith_obstacle > 1
			set(obstacleHandle, 'HandleVisibility', 'off');
		end
	end
end
if stage == 3
	fcn_INTERNAL_plotChains(demoAxes, sceneData.AllChains, sceneData.Centers, 'Medial axis');
elseif stage >= 4
	fcn_INTERNAL_plotChains(demoAxes, sceneData.KeptChains, sceneData.Centers, 'Middle of the corridors');
	plot(demoAxes, sceneData.JunctionsXY(:,1), sceneData.JunctionsXY(:,2), 'k.', 'MarkerSize', 20, 'DisplayName', 'Junctions');
end
if stage >= 5
	plot(demoAxes, sceneData.RouteXY(:,1), sceneData.RouteXY(:,2), 'b-', 'LineWidth', 4, 'DisplayName', 'The route');
end
plot(demoAxes, sceneData.StartXY(1), sceneData.StartXY(2), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 10, 'DisplayName', 'Start');
plot(demoAxes, sceneData.FinishXY(1), sceneData.FinishXY(2), 'rs', 'MarkerFaceColor', 'r', 'MarkerSize', 10, 'DisplayName', 'Finish');
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_plotChains
function fcn_INTERNAL_plotChains(demoAxes, chains, centersXY, lineName)
% All corridors as one line, with a NaN between them to lift the pen
linePoints = cellfun(@(chain) [centersXY(chain,:); NaN NaN], chains(:), 'UniformOutput', false);
linePoints = vertcat(linePoints{:});
plot(demoAxes, linePoints(:,1), linePoints(:,2), '-', 'Color', [0.85 0.33 0.1], 'LineWidth', 1.5, 'DisplayName', lineName);
end % Ends fcn_INTERNAL_plotChains
