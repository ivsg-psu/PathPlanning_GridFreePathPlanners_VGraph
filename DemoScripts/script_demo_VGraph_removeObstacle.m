%% script_demo_VGraph_removeObstacle
% Demo: remove an obstacle from a map, and update the visibility graph
% and the points table instead of starting over.
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_removeObstacle
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_removeObstacle
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_removeObstacle.md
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
goalText = sprintf('%s: remove an obstacle, and update the graph', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map before: three obstacles, a start and a finish
clear polytopes
polytopes(1).vertices = [1 2.5; 3 2; 3.5 4; 1.5 4.5; 1 2.5];
polytopes(2).vertices = [5 0.7; 7 0.8; 6.8 2.8; 5.2 2.6; 5 0.7];
polytopes(3).vertices = [2 -2; 4 -1.5; 3.5 0; 1.5 -0.5; 2 -2];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
startXY  = [-0.5 1];
finishXY = [9 1.5];
[pointsWithData, startPointData, finishPointData] = ...
    fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
isConcave = [];
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% The function this demo shows: remove obstacle 2, the one in the middle
indexToRemove = 2;
[newVGraph, newPointsWithData, ~, ~, newPolytopes] = ...
    fcn_VGraph_removeObstacle(...
    vGraph, pointsWithData, startPointData, finishPointData, polytopes, indexToRemove, (-1));

% Compare the two graphs: the edges that ended on the removed obstacle, and
% the edges between other points that it was blocking
isOnRemoved = pointsWithData(:,4)==indexToRemove;
isGone = vGraph==1 & (isOnRemoved | isOnRemoved');
isKept = vGraph==1 & ~isGone;
isOpened = newVGraph==1 & vGraph(~isOnRemoved,~isOnRemoved)~=1;
numGone = nnz(triu(isGone,1));
numOpened = nnz(triu(isOpened,1));

% The check: the same map, computed from scratch
expectedPoints = fcn_VGraph_polytopesGenerateAllPtsTable(newPolytopes, startXY, finishXY, -1);
expectedVGraph = fcn_VGraph_clearAndBlockedPointsGlobal(newPolytopes, expectedPoints, expectedPoints, (isConcave), (-1));
numDifferent = nnz(newVGraph ~= expectedVGraph);

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.IndexToRemove = indexToRemove;
sceneData.PointsWithData = pointsWithData;
sceneData.NewPointsWithData = newPointsWithData;
sceneData.IsGone = isGone;
sceneData.IsKept = isKept;
sceneData.IsOpened = isOpened;
sceneData.NewVGraph = newVGraph;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): an obstacle leaves the map. Update the visibility graph, instead of starting over.'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): the map before: %.0f obstacles and %.0f edges. Obstacle %.0f hides the finish from the start.', ...
    length(polytopes), nnz(triu(vGraph,1)), indexToRemove)}, 1, secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 3: obstacle %.0f goes, and with it its corners and the %.0f edges that end on them', indexToRemove, numGone)}, ...
    1, 2*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 4: %.0f edges that it blocked are now open, the one from start to finish among them', numOpened)}, ...
    1, 2*secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 5: the points are numbered again, 1 to %.0f, and the old obstacle %.0f is now obstacle %.0f', ...
    size(newPointsWithData,1), indexToRemove+1, indexToRemove)}, 1, 2*secondsPerStep, drawStage(5)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): the updated graph has %.0f edges. Compared with starting over, %.0f entries differ.', ...
    nnz(triu(newVGraph,1)), numDifferent); ...
    'Notice: use the new points table and the new list of polytopes together: their numbers belong to each other.'; ...
    closingLine}, 1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_removeObstacle', StartPanel=startPanel);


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
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex) %#ok<INUSD>
% Draws one stage (1 the goal, 2 the graph before, 3 the edges that go with
% the obstacle, 4 the edges that open, 5 the graph after, with the new
% numbers).
stepLines = {};
pointsWithData = sceneData.PointsWithData;
newPointsWithData = sceneData.NewPointsWithData;
oldGreen = [0.5 0.8 0.5];
isStaying = true(1,length(sceneData.Polytopes));
isStaying(sceneData.IndexToRemove) = false;
fcn_INTERNAL_setAxes(demoAxes, [-1.5 10 -3 5.5]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes(isStaying), [0.6 0.7 0.9], 'Obstacles');
if stage <= 3
    fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes(~isStaying), [1 0.8 0.3], 'The obstacle to remove');
end
if 2 == stage
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.IsKept | sceneData.IsGone, pointsWithData, '-', 'Color', [0 0.6 0], 'LineWidth', 1.5, ...
        'DisplayName', 'The graph before');
elseif 3 == stage
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.IsKept, pointsWithData, '-', 'Color', oldGreen, 'LineWidth', 1, 'DisplayName', 'Kept');
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.IsGone, pointsWithData, '--', 'Color', [0.85 0.33 0.1], 'LineWidth', 1.5, 'DisplayName', 'Removed');
elseif 4 == stage
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.IsKept, pointsWithData, '-', 'Color', oldGreen, 'LineWidth', 1, 'DisplayName', 'Kept');
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.IsOpened, newPointsWithData, '-', 'Color', [0 0.3 0.9], 'LineWidth', 2, 'DisplayName', 'Now open');
elseif 5 == stage
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.NewVGraph, newPointsWithData, '-', 'Color', [0 0.6 0], 'LineWidth', 1.5, ...
        'DisplayName', 'The graph after');
end

% The corners' numbers, and each obstacle's own number inside it
if stage >= 5
    shownPoints = newPointsWithData;
elseif 4 == stage
    shownPoints = pointsWithData(pointsWithData(:,4)~=sceneData.IndexToRemove,:);
else
    shownPoints = pointsWithData;
end
if stage >= 2
    fcn_INTERNAL_labelCorners(demoAxes, shownPoints, 'k');
    for obstacleID = unique(shownPoints(shownPoints(:,4)>0,4))'
        centerXY = mean(shownPoints(shownPoints(:,4)==obstacleID,1:2), 1);
        text(demoAxes, centerXY(1), centerXY(2), sprintf('obstacle %.0f', obstacleID), 'HorizontalAlignment', 'center', 'FontSize', 9);
    end
end
fcn_INTERNAL_drawEnds(demoAxes, pointsWithData(end-1,1:2), pointsWithData(end,1:2));
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_drawEdges
function fcn_INTERNAL_drawEdges(demoAxes, isEdge, pointsWithData, varargin)
% Draws every pair of points marked in isEdge as one line object (NaN
% between the pieces), so the legend has one entry. varargin holds the
% line's look, as plot takes it.
[fromIndex, toIndex] = find(triu(isEdge==1, 1));
edgeX = [pointsWithData(fromIndex,1)'; pointsWithData(toIndex,1)'; nan(1,length(fromIndex))];
edgeY = [pointsWithData(fromIndex,2)'; pointsWithData(toIndex,2)'; nan(1,length(fromIndex))];
if isempty(fromIndex)
    edgeX = nan;
    edgeY = nan;
end
plot(demoAxes, edgeX(:), edgeY(:), varargin{:});
end % Ends fcn_INTERNAL_drawEdges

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
