%% script_demo_VGraph_seeFromPoint
% Demo: see which points of a map are visible from one point: from the
% start, look at every obstacle corner and the finish, one at a time.
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_seeFromPoint
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_seeFromPoint
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_seeFromPoint.md
%
% This script was written on 2026_12_23 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script, in the style of the Templates repo's demos

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 2; % how long each step shows while playing

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_VGraph_clearAndBlockedPoints','file') || ~exist('fcn_VGraph_demoPanels','file') || ...
        ~exist('fcn_MapGen_polytopesFillFieldsFromVertices','file')
    error('Run script_demo_VGraph first, from the repo root: it installs the libraries and puts this repo''s folders on the path.');
end

%% The goal, and the panel to start at
% The menu sets demoMenuChoice just before it runs this script, so the
% figure carries the option's number. A reader (or an explanation file)
% may set demoStartPanel to open the demo at that panel.
if exist('demoMenuChoice','var')
    demoLabel = sprintf('Demo %s', demoMenuChoice);
    clear demoMenuChoice
else
    demoLabel = 'Demo';
end
goalText = sprintf('%s: see which points are visible from one point', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: three obstacles, a start and a finish
clear polytopes
polytopes(1).vertices = [1 1; 3 0.5; 3.5 2.5; 1.5 3; 1 1];
polytopes(2).vertices = [5 3; 7 2.5; 7.5 4.5; 5.5 5; 5 3];
polytopes(3).vertices = [4.5 -1.5; 6.5 -1; 6 0.5; 4 0; 4.5 -1.5];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
startXY  = [-0.5 1];
finishXY = [9 2];

% The points table: every obstacle corner, then the start and the finish
[pointsWithData, startPointData] = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
targetPoints = pointsWithData(pointsWithData(:,3)~=startPointData(3), :);
numTargets = size(targetPoints,1);

% The function this demo shows: which targets are clear, seen from the
% start, and how many obstacle sides each line crosses
isConcave = [];
[clear_pts, blocked_pts, ~, ~, ~, num_int] = ...
    fcn_VGraph_clearAndBlockedPoints(polytopes, startPointData, targetPoints, (isConcave), (-1));
isClear = ismember(targetPoints(:,3), clear_pts(:,3));

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.StartXY = startXY;
sceneData.FinishXY = finishXY;
sceneData.TargetPoints = targetPoints;
sceneData.IsClear = isClear;
sceneData.NumCrossed = num_int;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): stand at the start, look at every other point of the map, and see which ones no obstacle hides'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): %.0f obstacles, and %.0f points to look at: every corner, and the finish', length(polytopes), numTargets)}, ...
    1, secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({'Panel 3: one line of sight at a time. It is clear if it crosses no side of an obstacle.'}, ...
    numTargets, 0.5*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 4: from the start, %.0f points are visible and %.0f are blocked', size(clear_pts,1), size(blocked_pts,1))}, ...
    1, secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 5 (summary): %.0f of %.0f points are visible. These clear lines are the only straight moves a planner can make from here.', size(clear_pts,1), numTargets); ...
    'Notice: the finish is hidden, so a path to it must first go to a visible corner, then look again from there.'; ...
    closingLine}, 1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_seeFromPoint', StartPanel=startPanel);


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
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction)
% One panel, with the fields fcn_VGraph_demoPanels reads
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws the scene up to a stage (1 the goal, 2 the map and the points, 3
% the lines of sight up to this step, 4 all of them, 5 the clear ones).
stepLines = {};
targetPoints = sceneData.TargetPoints;
clearColor = [0 0.6 0];
blockedColor = [0.85 0.33 0.1];
fcn_INTERNAL_setAxes(demoAxes, [-1.5 10 -2.8 6]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes, [0.6 0.7 0.9], 'Obstacles');

% Stage 3 and later: the lines of sight
if stage >= 3
    isShown = true(size(targetPoints,1),1);
    if 3 == stage
        isShown(stepIndex+1:end) = false;
    end
    lookX = [sceneData.StartXY(1)*ones(1,size(targetPoints,1)); targetPoints(:,1)'; nan(1,size(targetPoints,1))];
    lookY = [sceneData.StartXY(2)*ones(1,size(targetPoints,1)); targetPoints(:,2)'; nan(1,size(targetPoints,1))];
    isClear = sceneData.IsClear & isShown;
    isBlocked = ~sceneData.IsClear & isShown;
    if any(isBlocked) && stage < 5
        plot(demoAxes, reshape(lookX(:,isBlocked),[],1), reshape(lookY(:,isBlocked),[],1), ':', ...
            'Color', blockedColor, 'LineWidth', 1.5, 'DisplayName', 'Blocked');
    end
    if any(isClear)
        plot(demoAxes, reshape(lookX(:,isClear),[],1), reshape(lookY(:,isClear),[],1), '-', ...
            'Color', clearColor, 'LineWidth', 2, 'DisplayName', 'Clear');
    end
    plot(demoAxes, targetPoints(isClear,1), targetPoints(isClear,2), 'o', 'MarkerFaceColor', clearColor, ...
        'MarkerEdgeColor', 'k', 'HandleVisibility', 'off');
end

% Stage 2: the points and their names
if stage >= 2
    fcn_INTERNAL_labelCorners(demoAxes, targetPoints, 'k');
end
fcn_INTERNAL_drawEnds(demoAxes, sceneData.StartXY, sceneData.FinishXY);

% The step's own line, for the point just looked at
if 3 == stage
    if targetPoints(stepIndex,4) > 0
        pointName = sprintf('corner %.0f', targetPoints(stepIndex,3));
    else
        pointName = 'the finish';
    end
    if sceneData.IsClear(stepIndex)
        stepLines = {sprintf('From the start to %s: clear', pointName)};
    else
        stepLines = {sprintf('From the start to %s: blocked', pointName)};
    end
end
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_drawEnds
function fcn_INTERNAL_drawEnds(demoAxes, startXY, finishXY)
% The start (green) and the finish (red), each with its name
plot(demoAxes, startXY(1), startXY(2), 'o', 'MarkerSize', 9, 'MarkerFaceColor', [0 0.6 0], ...
    'MarkerEdgeColor', 'k', 'HandleVisibility', 'off');
plot(demoAxes, finishXY(1), finishXY(2), 'o', 'MarkerSize', 9, 'MarkerFaceColor', [0.8 0 0], ...
    'MarkerEdgeColor', 'k', 'HandleVisibility', 'off');
text(demoAxes, startXY(1), startXY(2)+0.45, 'start', 'HorizontalAlignment', 'center');
text(demoAxes, finishXY(1), finishXY(2)+0.45, 'finish', 'HorizontalAlignment', 'center');
end % Ends fcn_INTERNAL_drawEnds

%% fcn_INTERNAL_labelCorners
function fcn_INTERNAL_labelCorners(demoAxes, pointsWithData, textColor)
% Writes the point ID of each obstacle corner just outside its obstacle
for ith_point = 1:size(pointsWithData,1)
    obstacleID = pointsWithData(ith_point,4);
    if obstacleID > 0
        sameObstacle = pointsWithData(:,4)==obstacleID;
        centerXY = mean(pointsWithData(sameObstacle,1:2), 1);
        awayDirection = pointsWithData(ith_point,1:2) - centerXY;
        labelXY = pointsWithData(ith_point,1:2) + 0.35*awayDirection/norm(awayDirection);
        text(demoAxes, labelXY(1), labelXY(2), sprintf('%.0f', pointsWithData(ith_point,3)), ...
            'HorizontalAlignment', 'center', 'Color', textColor, 'FontWeight', 'bold');
    end
end
end % Ends fcn_INTERNAL_labelCorners

%% fcn_INTERNAL_setAxes
function fcn_INTERNAL_setAxes(demoAxes, axisLimits)
% The same limits and labels at every step, so the map never moves
grid(demoAxes, 'on');
axis(demoAxes, 'equal');
xlim(demoAxes, axisLimits(1:2));
ylim(demoAxes, axisLimits(3:4));
xlabel(demoAxes, 'x');
ylabel(demoAxes, 'y');
end % Ends fcn_INTERNAL_setAxes

%% fcn_INTERNAL_drawObstacles
function fcn_INTERNAL_drawObstacles(demoAxes, polytopes, faceColor, displayName)
% Fills each obstacle, with one legend entry for all of them
for ith_poly = 1:length(polytopes)
    obstaclePatch = patch(demoAxes, polytopes(ith_poly).xv, polytopes(ith_poly).yv, faceColor, ...
        'FaceAlpha', 0.5, 'EdgeColor', [0.3 0.3 0.3], 'LineWidth', 1.5, 'DisplayName', displayName);
    if ith_poly > 1
        set(obstaclePatch, 'HandleVisibility', 'off');
    end
end
end % Ends fcn_INTERNAL_drawObstacles
