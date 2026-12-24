%% script_demo_VGraph_pointsInObstacles
% Demo: check whether points are inside, on the edge of, or outside the
% obstacles, before planning a path from or to them.
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_pointsInObstacles
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_pointsInObstacles
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_pointsInObstacles.md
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
goalText = sprintf('%s: check points inside, on and outside an obstacle', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: two obstacles
clear polytopes
polytopes(1).vertices = [0 0; 4 0; 4 3; 0 3; 0 0];
polytopes(2).vertices = [6 1; 8 0; 9 2.5; 7 4; 6 1];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);

% The points to check, and where each one really is. Each also needs a
% partner point, as the function checks a start and a finish at once.
testXY = [1.5 1.5; 4 1.5; 0 3; 7.5 2; 5 -1];
testNames = {'inside', 'on an edge', 'on a corner', 'inside', 'outside'};
partnerXY = repmat([5 4.5], size(testXY,1), 1);
numTests = size(testXY,1);

% The function this demo shows, with edges counted as outside, then as
% inside
flagThrowError = 0;
flagEdgeCheck = 0;
[~, obstacleOfPoint, ~, isInWithoutEdges] = ...
    fcn_VGraph_polytopePointsInPolytopes(testXY, partnerXY, polytopes, (flagThrowError), (flagEdgeCheck), (-1));
flagEdgeCheck = 1;
[~, obstacleOfPointWithEdges, ~, isInWithEdges] = ...
    fcn_VGraph_polytopePointsInPolytopes(testXY, partnerXY, polytopes, (flagThrowError), (flagEdgeCheck), (-1));

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.TestXY = testXY;
sceneData.TestNames = testNames;
sceneData.IsInWithoutEdges = isInWithoutEdges;
sceneData.IsInWithEdges = isInWithEdges;
sceneData.ObstacleOfPoint = obstacleOfPoint;
sceneData.ObstacleOfPointWithEdges = obstacleOfPointWithEdges;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): a path cannot start or end inside an obstacle. Check the points before planning.'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): two obstacles and %.0f points, A to %s', numTests, char('A'+numTests-1))}, ...
    1, secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({'Panel 3: flagEdgeCheck = 0: a point on an edge or a corner counts as outside'}, ...
    numTests, 0.75*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({'Panel 4: flagEdgeCheck = 1: a point on an edge or a corner counts as inside'}, ...
    numTests, 0.75*secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 5 (summary): %.0f points are inside without the edges, %.0f with them.', nnz(isInWithoutEdges), nnz(isInWithEdges)); ...
    'Notice: use 1 when a path must keep off the obstacles; use 0 when it may touch them, as it does at every corner of a visibility graph.'; ...
    closingLine}, 1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_pointsInObstacles', StartPanel=startPanel);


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
% Draws one stage (1 the goal, 2 the points, 3 the answers with edges
% outside, up to this step, 4 the answers with edges inside, 5 both).
stepLines = {};
testXY = sceneData.TestXY;
numTests = size(testXY,1);
insideColor = [0.85 0.33 0.1];
outsideColor = [0 0.6 0];
fcn_INTERNAL_setAxes(demoAxes, [-1.5 10 -2.5 5.5]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes, [0.6 0.7 0.9], 'Obstacles');
if stage < 2
    legend(demoAxes);
    return
end

% Which answers to show, and for how many points
isIn = sceneData.IsInWithoutEdges;
obstacleOfPoint = sceneData.ObstacleOfPoint;
if 4 == stage
    isIn = sceneData.IsInWithEdges;
    obstacleOfPoint = sceneData.ObstacleOfPointWithEdges;
end
numAnswered = numTests;
if 2 == stage
    numAnswered = 0;
elseif stage <= 4
    numAnswered = stepIndex;
end
isAnswered = (1:numTests)' <= numAnswered;

% Two empty plots, so the legend is the same at every step
if stage >= 3 && stage <= 4
    plot(demoAxes, nan, nan, 'o', 'MarkerSize', 10, 'MarkerFaceColor', insideColor, 'MarkerEdgeColor', 'k', 'DisplayName', 'Inside');
    plot(demoAxes, nan, nan, 'o', 'MarkerSize', 10, 'MarkerFaceColor', outsideColor, 'MarkerEdgeColor', 'k', 'DisplayName', 'Outside');
elseif 5 == stage
    plot(demoAxes, nan, nan, 'o', 'MarkerSize', 10, 'MarkerFaceColor', insideColor, 'MarkerEdgeColor', 'k', 'DisplayName', 'Always inside');
    plot(demoAxes, nan, nan, 'o', 'MarkerSize', 10, 'MarkerFaceColor', [1 0.9 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Inside only with flagEdgeCheck = 1');
    plot(demoAxes, nan, nan, 'o', 'MarkerSize', 10, 'MarkerFaceColor', outsideColor, 'MarkerEdgeColor', 'k', 'DisplayName', 'Always outside');
end
for ith_test = 1:numTests
    faceColor = 'w';
    if isAnswered(ith_test)
        if isIn(ith_test)
            faceColor = insideColor;
        elseif 5 == stage && sceneData.IsInWithEdges(ith_test)
            faceColor = [1 0.9 0];
        else
            faceColor = outsideColor;
        end
    end
    plot(demoAxes, testXY(ith_test,1), testXY(ith_test,2), 'o', 'MarkerSize', 10, 'MarkerFaceColor', faceColor, ...
        'MarkerEdgeColor', 'k', 'HandleVisibility', 'off');
    text(demoAxes, testXY(ith_test,1)+0.3, testXY(ith_test,2)+0.35, char('A'+ith_test-1), 'FontWeight', 'bold');
end

% The step's own line, for the point just checked
if 3 == stage || 4 == stage
    if isIn(stepIndex)
        answerText = sprintf('inside obstacle %.0f', obstacleOfPoint(stepIndex));
    else
        answerText = 'outside';
    end
    stepLines = {sprintf('Point %s is %s: the function says %s', char('A'+stepIndex-1), sceneData.TestNames{stepIndex}, answerText)};
end
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene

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
