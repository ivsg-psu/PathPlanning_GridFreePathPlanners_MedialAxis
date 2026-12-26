%% script_demo_MedialAxis_finishBlocked
% Demo: the finish lies inside the corridor that is found blocked. The vehicle
% cannot know whether the blockage is before the finish or beyond it, so the
% caller chooses: stop, go around, or drive on. If the distance to the
% blockage is known, it settles the case.
%
% How to run: first run script_demo_MedialAxis from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_MedialAxis_finishBlocked
% To open it at a chosen panel, set demoStartPanel first:
%       demoStartPanel = 4; script_demo_MedialAxis_finishBlocked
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
secondsPerStep = 4; % how long each step shows while playing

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
goalText = sprintf('%s: the finish is in the blocked corridor', demoLabel);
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
startXY = [0.5 2.5];
vehicleXY = [1.5 5]; % where the vehicle is when it finds the way ahead blocked
finishXY = [3.5 5];  % 2 ahead of it, in the same corridor

% Each choice starts from the same first route
firstRoute = fcn_MedialAxis_plannerWrapper(obstaclesXY, startXY, finishXY, roomXY, 0, 1);
[~, ~, ~, stopOutcome] = fcn_MedialAxis_replanWrapper(vehicleXY, finishXY, 0, 1);

% After a stop, the function can be asked again from the same place
[aroundRoute, aroundLength] = fcn_MedialAxis_replanWrapper(vehicleXY, finishXY, 0, 1, FinishInBlockedCorridor='go around');

fcn_MedialAxis_plannerWrapper(obstaclesXY, startXY, finishXY, roomXY, 0, 1);
[onRoute, onLength] = fcn_MedialAxis_replanWrapper(vehicleXY, finishXY, 0, 1, FinishInBlockedCorridor='drive on');

% The distance to the blockage is known: 1 ahead, then 3 ahead
fcn_MedialAxis_plannerWrapper(obstaclesXY, startXY, finishXY, roomXY, 0, 1);
[nearRoute, nearLength] = fcn_MedialAxis_replanWrapper(vehicleXY, finishXY, 0, 1, BlockageDistance=1);
fcn_MedialAxis_plannerWrapper(obstaclesXY, startXY, finishXY, roomXY, 0, 1);
[farRoute, farLength] = fcn_MedialAxis_replanWrapper(vehicleXY, finishXY, 0, 1, BlockageDistance=3);

% What the drawing function needs, in one structure
sceneData.RoomXY = roomXY;
sceneData.ObstaclesXY = obstaclesXY;
sceneData.StartXY = startXY;
sceneData.VehicleXY = vehicleXY;
sceneData.FinishXY = finishXY;
[~, lastPoint] = min(vecnorm(firstRoute - vehicleXY, 2, 2));
sceneData.DrivenXY = firstRoute(1:lastPoint,:);
beforeXY = vehicleXY + [1 0];
beyondXY = vehicleXY + [3 0];

%% The panels: one per step of the story
drawScene = @(routeXY, blockedXY, blockedName) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, routeXY, blockedXY, blockedName);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): the way ahead is blocked, and the finish is in that same corridor. What now?'}, secondsPerStep, drawScene([], [], '')); ...
	fcn_INTERNAL_makePanel({'Panel 2 (setup): the blockage can be at either cross. The vehicle does not know which'}, secondsPerStep, drawScene([], [beforeXY; beyondXY], 'Blocked at one of these')); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: with no option given, there is no new route. The function answers ''%s'', not with an error', stopOutcome)}, secondsPerStep, drawScene([], [beforeXY; beyondXY], 'Blocked at one of these')); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: ''go around'', %.1f long, comes to the finish from the other end. Right if the blockage is before the finish', aroundLength)}, secondsPerStep, drawScene(aroundRoute, beforeXY, 'Blocked')); ...
	fcn_INTERNAL_makePanel({'Panel 5: the same route fails if the blockage is beyond the finish: it meets the blockage from the other side'}, secondsPerStep, drawScene(aroundRoute, beyondXY, 'Blocked')); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6: ''drive on'', %.1f long, goes straight to the finish. Right only if the blockage is beyond the finish', onLength)}, secondsPerStep, drawScene(onRoute, beyondXY, 'Blocked')); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 7: the distance is known: 1 ahead, so before the finish. The route goes around, %.1f long', nearLength)}, secondsPerStep, drawScene(nearRoute, beforeXY, 'Blocked, 1 ahead')); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 8 (summary): known to be 3 ahead, so beyond the finish: straight on, %.1f long.', farLength); ...
	'Notice: with BlockageDistance the planner decides rightly by itself. Without it, stopping is the only choice that never meets the blockage.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, secondsPerStep, drawScene(farRoute, beyondXY, 'Blocked, 3 ahead'))];

%% Play the panels
fcn_MedialAxis_demoPanels(panels, Goal=goalText, FigureTag='script_demo_MedialAxis_finishBlocked', StartPanel=startPanel);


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
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, routeXY, blockedXY, blockedName)
% Draws the map, the way driven so far, a new route (if any) and the blockage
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

if ~isempty(routeXY)
	plot(demoAxes, routeXY(:,1), routeXY(:,2), 'b-', 'LineWidth', 4, 'DisplayName', 'New route');
end
plot(demoAxes, sceneData.DrivenXY(:,1), sceneData.DrivenXY(:,2), '-', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.5, 'DisplayName', 'Driven so far');
if ~isempty(blockedXY)
	plot(demoAxes, blockedXY(:,1), blockedXY(:,2), 'rx', 'MarkerSize', 20, 'LineWidth', 4, 'DisplayName', blockedName);
end
plot(demoAxes, sceneData.VehicleXY(1), sceneData.VehicleXY(2), 'o', 'MarkerSize', 11, 'MarkerFaceColor', [1 0.8 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'The vehicle');
plot(demoAxes, sceneData.StartXY(1), sceneData.StartXY(2), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 8, 'DisplayName', 'Start');
plot(demoAxes, sceneData.FinishXY(1), sceneData.FinishXY(2), 'rs', 'MarkerFaceColor', 'r', 'MarkerSize', 10, 'DisplayName', 'Finish');
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene
