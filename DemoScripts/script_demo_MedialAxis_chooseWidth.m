%% script_demo_MedialAxis_chooseWidth
% Demo: a short way through a narrow corridor, or a longer one through wide
% corridors? Two inputs of the planner decide: the narrowest corridor allowed,
% and how much the length counts against the width.
%
% How to run: first run script_demo_MedialAxis from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_MedialAxis_chooseWidth
% To open it at a chosen panel, set demoStartPanel first:
%       demoStartPanel = 4; script_demo_MedialAxis_chooseWidth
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
goalText = sprintf('%s: a short narrow way, or a longer wide one', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: one long block below two others, with a gap of 0.5 between, and
% corridors 1.5 wide around them
roomXY = [0 0; 10 0; 10 10; 0 10];
obstaclesXY = {[1.5 1.5; 8.5 1.5; 8.5 4.75; 1.5 4.75], [1.5 5.25; 4.5 5.25; 4.5 8.5; 1.5 8.5], [5.5 5.25; 8.5 5.25; 8.5 8.5; 5.5 8.5]};
startXY = [0.8 4.0];
finishXY = [9.2 4.0];

% Three plans that differ in two inputs only: the narrowest corridor allowed,
% and the weight of the length (1: only the length counts)
narrowestAllowed = [0 1 0];
lengthWeights    = [1 1 0.05];
numPlans = numel(lengthWeights);
routes = cell(numPlans,1);
routeLengths = zeros(numPlans,1);
routeWidths = zeros(numPlans,1);
for ith_plan = 1:numPlans
	[routes{ith_plan}, routeLengths(ith_plan), routeWidths(ith_plan)] = fcn_MedialAxis_plannerWrapper( ...
		obstaclesXY, startXY, finishXY, roomXY, narrowestAllowed(ith_plan), lengthWeights(ith_plan));
end

% What the drawing function needs, in one structure
sceneData.RoomXY = roomXY;
sceneData.ObstaclesXY = obstaclesXY;
sceneData.StartXY = startXY;
sceneData.FinishXY = finishXY;
sceneData.Routes = routes;
sceneData.RouteNames = {'Shortest','Corridors above 1 only','Width counts too'};

%% The panels: one per step of the story
drawRoutes = @(shownRoutes) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, shownRoutes);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): choose between a short way that is narrow and a longer one that is wide'}, secondsPerStep, drawRoutes([])); ...
	fcn_INTERNAL_makePanel({'Panel 2 (setup): the gap above the long block is 0.5 wide, the corridors around the blocks 1.5'}, secondsPerStep, drawRoutes([])); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: only the length counts (weight 1): %.1f long, and as narrow as %.1f', routeLengths(1), routeWidths(1))}, secondsPerStep, drawRoutes(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: with corridors of 1 or less ruled out: %.1f long, nowhere narrower than %.1f', routeLengths(2), routeWidths(2))}, secondsPerStep, drawRoutes(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: nothing ruled out, but the length counts little (weight %.2f): %.1f long, nowhere narrower than %.1f', lengthWeights(3), routeLengths(3), routeWidths(3))}, secondsPerStep, drawRoutes(3)); ...
	fcn_INTERNAL_makePanel({'Panel 6 (summary): the narrowest corridor allowed is a hard limit; the weight is a preference.'; ...
	'Notice: the widths are estimates, from the triangles between the obstacles, so leave some margin in the limit.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, secondsPerStep, drawRoutes([1 2]))];

%% Play the panels
fcn_MedialAxis_demoPanels(panels, Goal=goalText, FigureTag='script_demo_MedialAxis_chooseWidth', StartPanel=startPanel);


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
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, shownRoutes)
% Draws the map, and the routes whose numbers are in shownRoutes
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
routeColors = [0 0 1; 0 0.55 0; 0.75 0 0.75];
for ith_route = shownRoutes
	routeXY = sceneData.Routes{ith_route};
	plot(demoAxes, routeXY(:,1), routeXY(:,2), '-', 'Color', routeColors(ith_route,:), 'LineWidth', 4, 'DisplayName', sceneData.RouteNames{ith_route});
end
plot(demoAxes, sceneData.StartXY(1), sceneData.StartXY(2), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 10, 'DisplayName', 'Start');
plot(demoAxes, sceneData.FinishXY(1), sceneData.FinishXY(2), 'rs', 'MarkerFaceColor', 'r', 'MarkerSize', 10, 'DisplayName', 'Finish');
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene
