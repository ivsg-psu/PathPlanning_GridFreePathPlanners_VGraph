%% script_demo_VGraph_pointsTable
% Demo: read the points table, the list of map points that every VGraph
% function uses, and use it to find the corners an obstacle hides from one
% of its own corners.
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_pointsTable
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_pointsTable
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_pointsTable.md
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
goalText = sprintf('%s: read the points table that every function uses', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: two obstacles, a start and a finish
clear polytopes
polytopes(1).vertices = [1 1; 3 0.5; 3.5 2.5; 1.5 3; 1 1];
polytopes(2).vertices = [5 1.5; 6.5 0.5; 7.5 2; 7 3.5; 5.5 3.5; 5 1.5];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
polytopes(1).cost = 0.4;
polytopes(2).cost = 0.4;
startXY  = [-0.5 2];
finishXY = [9 2];

% The function this demo shows: one row per point
[pointsWithData, startPointData, finishPointData] = ...
    fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
numPoints = size(pointsWithData,1);

% One use of the table: the corners of an obstacle that one of its own
% corners cannot see
testPointID = 5;
[testObstacleID, ~, hiddenPoints] = ...
    fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(testPointID,:), pointsWithData, (-1));

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.PointsWithData = pointsWithData;
sceneData.TestPointID = testPointID;
sceneData.HiddenPoints = hiddenPoints;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
hiddenNames = strjoin(string(hiddenPoints(:,3)'), ' and ');
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): learn to read the points table, called pointsWithData in the code'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({'Panel 2: the corners of each obstacle, in order around it. Columns: x, y, point ID, obstacle ID, and a begin/end code.'}, ...
    length(polytopes), 2*secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 3: the start (point %.0f) and the finish (point %.0f) are the last two rows. Their obstacle ID is -1: they are on none.', ...
    startPointData(3), finishPointData(3))}, 1, 2*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({'Panel 4: the begin/end code is 1 on an obstacle''s first corner and 2 on its last (circled), so a function knows they are neighbors.'}, ...
    1, 2*secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 5: one use of the table: corner %.0f of obstacle %.0f cannot see corners %s of its own obstacle', ...
    testPointID, testObstacleID, hiddenNames)}, 1, 2*secondsPerStep, drawStage(5)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): %.0f rows: the corners, obstacle by obstacle, then the start and the finish.', numPoints); ...
    'Notice: the point ID is the row number, and the obstacle ID is the obstacle''s place in the list of polytopes.'; ...
    closingLine}, 1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_pointsTable', StartPanel=startPanel);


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
% Draws the map on top and the table under it, up to a stage (1 the goal,
% 2 the corners of the obstacles up to this step, 3 the start and finish,
% 4 the begin/end codes, 5 the corners hidden from the test corner).
stepLines = {};
pointsWithData = sceneData.PointsWithData;
fcn_INTERNAL_setAxes(demoAxes, [-3.2 10 -6.5 5]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes, [0.6 0.7 0.9], 'Obstacles');
set(demoAxes, 'YTick', 0:2:4);

% Which rows are shown at this stage
isShown = false(size(pointsWithData,1),1);
if stage >= 2
    lastObstacle = length(sceneData.Polytopes);
    if 2 == stage
        lastObstacle = stepIndex;
        stepLines = {sprintf('Obstacle %.0f has %.0f corners, so %.0f rows', stepIndex, ...
            nnz(pointsWithData(:,4)==stepIndex), nnz(pointsWithData(:,4)==stepIndex))};
    end
    isShown = pointsWithData(:,4)>0 & pointsWithData(:,4)<=lastObstacle;
end
if stage >= 3
    isShown(:) = true;
end

% Stage 5: the test corner, and the corners it cannot see
if stage >= 5
    testXY = pointsWithData(sceneData.TestPointID,1:2);
    for ith_hidden = 1:size(sceneData.HiddenPoints,1)
        hiddenLine = plot(demoAxes, [testXY(1) sceneData.HiddenPoints(ith_hidden,1)], [testXY(2) sceneData.HiddenPoints(ith_hidden,2)], ...
            '--', 'Color', [0.85 0.33 0.1], 'LineWidth', 2, 'DisplayName', 'Hidden by its own obstacle');
        if ith_hidden > 1
            set(hiddenLine, 'HandleVisibility', 'off');
        end
    end
    plot(demoAxes, testXY(1), testXY(2), 'o', 'MarkerSize', 10, 'MarkerFaceColor', [1 0.9 0], 'MarkerEdgeColor', 'k', ...
        'DisplayName', 'The corner looking');
end

% The names on the map
fcn_INTERNAL_labelCorners(demoAxes, pointsWithData(isShown,:), 'k');
if stage >= 3
    fcn_INTERNAL_drawEnds(demoAxes, pointsWithData(end-1,1:2), pointsWithData(end,1:2));
end

% Stage 4: circle the first and last corner of each obstacle
if 4 == stage
    isEnd = pointsWithData(:,4)>0 & pointsWithData(:,5)>0;
    plot(demoAxes, pointsWithData(isEnd,1), pointsWithData(isEnd,2), 'o', 'MarkerSize', 13, 'LineWidth', 2.5, ...
        'Color', [0.6 0 0.6], 'DisplayName', 'First or last corner');
end

% The table, as text under the map: one column of text per point
columnX = linspace(0.6, 9.4, size(pointsWithData,1));
rowNames = {'x', 'y', 'point ID', 'obstacle ID', 'begin/end'};
rowY = -1.6:-0.95:-5.4;
for ith_row = 1:5
    text(demoAxes, 0.1, rowY(ith_row), rowNames{ith_row}, 'HorizontalAlignment', 'right', 'FontWeight', 'bold', 'FontSize', 8);
    for ith_point = find(isShown)'
        textWeight = 'normal';
        if 4 == stage && 5 == ith_row && pointsWithData(ith_point,4)>0 && pointsWithData(ith_point,5)>0
            textWeight = 'bold';
        end
        text(demoAxes, columnX(ith_point), rowY(ith_row), sprintf('%g', pointsWithData(ith_point,ith_row)), ...
            'HorizontalAlignment', 'center', 'FontSize', 9, 'FontWeight', textWeight);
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
