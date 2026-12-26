%% script_demo_MedialAxis_replanRoute
% Demo: a vehicle follows its route, finds the corridor ahead blocked, and plans
% again from where it is. It happens twice; the planner remembers both blocked
% corridors.
%
% How to run: first run script_demo_MedialAxis from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_MedialAxis_replanRoute
% To open it at a chosen panel, set demoStartPanel first:
%       demoStartPanel = 4; script_demo_MedialAxis_replanRoute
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
if ~exist('fcn_MedialAxis_replanWrapper','file') || ~exist('fcn_MapGen_polytopesFillFieldsFromVertices','file')
	error('Run script_demo_MedialAxis first, from the repo root: it installs the libraries and puts this repo''s folders on the path.');
end

%% The goal, and the panel to start at
if exist('demoMenuChoice','var')
	demoLabel = sprintf('Demo %s', demoMenuChoice);
	clear demoMenuChoice
else
	demoLabel = 'Demo';
end
goalText = sprintf('%s: plan again when a corridor is blocked', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: four equal boxes in a room, with corridors 1 wide
roomXY = [0 0; 10 0; 10 10; 0 10];
boxXY = [0 0; 3.5 0; 3.5 3.5; 0 3.5];
obstaclesXY = {boxXY+[1 1], boxXY+[5.5 1], boxXY+[1 5.5], boxXY+[5.5 5.5]};
startXY = [0.5 7.5];
finishXY = [0.5 2.5];

% Plan, then plan again from each place where the way ahead is blocked. The
% planner remembers the map and the blocked corridors between these calls
blockedFromXY = [0.5469 5.9375; 5 7.6875]; % where the vehicle is when it finds out
routes = cell(3,1);
routeLengths = zeros(3,1);
[routes{1}, routeLengths(1)] = fcn_MedialAxis_plannerWrapper(obstaclesXY, startXY, finishXY, roomXY, 0, 1);
[routes{2}, routeLengths(2)] = fcn_MedialAxis_replanWrapper(blockedFromXY(1,:), finishXY, 0, 1);
[routes{3}, routeLengths(3)] = fcn_MedialAxis_replanWrapper(blockedFromXY(2,:), finishXY, 0, 1);

% The part of the first two routes that the vehicle has driven
drivenXY = cell(2,1);
for ith_route = 1:2
	[~, lastPoint] = min(vecnorm(routes{ith_route} - blockedFromXY(ith_route,:), 2, 2));
	drivenXY{ith_route} = routes{ith_route}(1:lastPoint,:);
end

% What the drawing function needs, in one structure
sceneData.RoomXY = roomXY;
sceneData.ObstaclesXY = obstaclesXY;
sceneData.StartXY = startXY;
sceneData.FinishXY = finishXY;
sceneData.Routes = routes;
sceneData.DrivenXY = drivenXY;
sceneData.BlockedXY = [0.5 5.4; 5 6.6]; % where the crosses are drawn, just ahead

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): reach the finish, although corridors turn out to be blocked on the way'}, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): the first route is the shortest, %.1f long, straight down the left side', routeLengths(1))}, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: on the way, the corridor ahead is found blocked (red cross)'}, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: a new route from here: back, over the top and down the middle, %.1f long', routeLengths(2))}, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({'Panel 5: the middle corridor is blocked too'}, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6: a third route avoids both: down the right side and back through the middle, %.1f long', routeLengths(3))}, secondsPerStep, drawStage(6)); ...
	fcn_INTERNAL_makePanel({'Panel 7 (summary): each call to fcn_MedialAxis_replanWrapper adds one blocked corridor to the planner''s memory.'; ...
	'Notice: the way back out of a blocked corridor stays open. A new plan forgets all blocked corridors.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, secondsPerStep, drawStage(6))];

%% Play the panels
fcn_MedialAxis_demoPanels(panels, Goal=goalText, FigureTag='script_demo_MedialAxis_replanRoute', StartPanel=startPanel);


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
% Draws the scene at a stage (1 the map, 2 the first route, 3 the first block,
% 4 the second route, 5 the second block, 6 the third route)
stepLines = {};
axis(demoAxes,'equal');
xlim(demoAxes,[-0.5 10.5]);
ylim(demoAxes,[-0.5 10.5]);
xlabel(demoAxes,'x');
ylabel(demoAxes,'y');

plot(demoAxes, sceneData.RoomXY([1:end 1],1), sceneData.RoomXY([1:end 1],2), 'k-', 'LineWidth', 2, 'DisplayName', 'The room');
for ith_obstacle = 1:numel(sceneData.ObstaclesXY)
	cornersXY = sceneData.ObstaclesXY{ith_obstacle};
	obstacleHandle = fill(demoAxes, cornersXY(:,1), cornersXY(:,2), [0.75 0.75 1], 'EdgeColor', [0.3 0.3 0.8], 'DisplayName', 'Obstacles');
	if ith_obstacle > 1
		set(obstacleHandle, 'HandleVisibility', 'off');
	end
end

% The route being followed: 1 on stages 2 and 3, 2 on 4 and 5, 3 on 6
routeNumber = floor(stage/2);
numBlocked = floor((stage-1)/2);
if routeNumber >= 1
	routeXY = sceneData.Routes{routeNumber};
	plot(demoAxes, routeXY(:,1), routeXY(:,2), 'b-', 'LineWidth', 4, 'DisplayName', sprintf('Route %.0f', routeNumber));
end

% What has been driven, and what was found blocked
if numBlocked >= 1
	allDrivenXY = vertcat(sceneData.DrivenXY{1:numBlocked});
	plot(demoAxes, allDrivenXY(:,1), allDrivenXY(:,2), '-', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.5, 'DisplayName', 'Driven so far');
	plot(demoAxes, sceneData.BlockedXY(1:numBlocked,1), sceneData.BlockedXY(1:numBlocked,2), 'rx', 'MarkerSize', 20, 'LineWidth', 4, 'DisplayName', 'Blocked');
	plot(demoAxes, allDrivenXY(end,1), allDrivenXY(end,2), 'o', 'MarkerSize', 11, 'MarkerFaceColor', [1 0.8 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'The vehicle');
end
plot(demoAxes, sceneData.StartXY(1), sceneData.StartXY(2), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 8, 'DisplayName', 'Start');
plot(demoAxes, sceneData.FinishXY(1), sceneData.FinishXY(2), 'rs', 'MarkerFaceColor', 'r', 'MarkerSize', 10, 'DisplayName', 'Finish');
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene
