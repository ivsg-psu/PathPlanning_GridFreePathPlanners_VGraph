%% script_demo_VGraph_buildGraph
% Demo: build the visibility graph of a map, one point at a time, and
% read it as a table of ones and zeros.
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_buildGraph
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_buildGraph
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_buildGraph.md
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
goalText = sprintf('%s: build the visibility graph of a map, point by point', demoLabel);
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
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
numPoints = size(pointsWithData,1);

% The function this demo shows: every point looks at every point
isConcave = [];
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
numEdges = nnz(triu(vGraph,1));
numPairs = numPoints*(numPoints-1)/2;

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.PointsWithData = pointsWithData;
sceneData.VGraph = vGraph;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): find every pair of points that can see each other. Together they are the visibility graph.'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): %.0f points: the %.0f obstacle corners, the start (%.0f) and the finish (%.0f)', ...
    numPoints, numPoints-2, numPoints-1, numPoints)}, 1, secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({'Panel 3: each point in turn looks at all the others. Blue lines are new; green ones were found before.'}, ...
    numPoints, 0.5*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 4: the whole graph: %.0f of the %.0f pairs can see each other', numEdges, numPairs)}, ...
    1, secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({'Panel 5: the same graph as a table. Row i, column j is 1 (filled) when point j is visible from point i.'}, ...
    1, secondsPerStep, drawStage(5)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): the graph holds %.0f straight moves. Any path made of them is free of obstacles.', numEdges); ...
    'Notice: the table is the same above and below its diagonal, since if i sees j, then j sees i.'; ...
    closingLine}, 1, secondsPerStep, drawStage(4))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_buildGraph', StartPanel=startPanel);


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
% Draws the scene up to a stage (1 the goal, 2 the points, 3 the edges
% found up to this step's point, 4 the whole graph, 5 the graph as a
% table).
stepLines = {};
pointsWithData = sceneData.PointsWithData;
vGraph = sceneData.VGraph;
numPoints = size(pointsWithData,1);

% Stage 5 is a picture of its own: the table
if 5 == stage
    [toIndex, fromIndex] = meshgrid(1:numPoints, 1:numPoints);
    isSeen = vGraph==1;
    scatter(demoAxes, toIndex(isSeen), fromIndex(isSeen), 150, [0 0.6 0], 's', 'filled', 'DisplayName', '1: visible');
    scatter(demoAxes, toIndex(~isSeen), fromIndex(~isSeen), 150, [0.6 0.6 0.6], 's', 'DisplayName', '0: blocked');
    axis(demoAxes, 'equal');
    xlim(demoAxes, [0 numPoints+1]);
    ylim(demoAxes, [0 numPoints+1]);
    set(demoAxes, 'YDir', 'reverse', 'XTick', 1:numPoints, 'YTick', 1:numPoints);
    xlabel(demoAxes, 'to point j');
    ylabel(demoAxes, 'from point i');
    legend(demoAxes);
    return
end

fcn_INTERNAL_setAxes(demoAxes, [-1.5 10 -2.8 6]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes, [0.6 0.7 0.9], 'Obstacles');
if 3 == stage
    % Edges from the points before this one, then this point's new ones
    isOld = false(numPoints);
    isOld(1:stepIndex-1,:) = vGraph(1:stepIndex-1,:)==1;
    isOld = isOld | isOld';
    isNew = false(numPoints);
    isNew(stepIndex,:) = vGraph(stepIndex,:)==1;
    isNew(stepIndex,stepIndex) = false;
    isNew = (isNew | isNew') & ~isOld;
    fcn_INTERNAL_drawEdges(demoAxes, isOld, pointsWithData, '-', 'Color', [0.5 0.8 0.5], 'LineWidth', 1, 'DisplayName', 'Found before');
    fcn_INTERNAL_drawEdges(demoAxes, isNew, pointsWithData, '-', 'Color', [0 0.3 0.9], 'LineWidth', 2, 'DisplayName', 'New, from this point');
    plot(demoAxes, pointsWithData(stepIndex,1), pointsWithData(stepIndex,2), 'o', 'MarkerSize', 13, 'Color', [0 0.3 0.9], ...
        'LineWidth', 2.5, 'HandleVisibility', 'off');
    stepLines = {sprintf('Point %.0f sees %.0f other points; %.0f of these lines are new', stepIndex, ...
        nnz(vGraph(stepIndex,:)==1)-1, nnz(triu(isNew,1)))};
elseif 4 == stage
    fcn_INTERNAL_drawEdges(demoAxes, vGraph, pointsWithData, '-', 'Color', [0 0.6 0], 'LineWidth', 1.5, 'DisplayName', 'The visibility graph');
end
if stage >= 2
    fcn_INTERNAL_labelCorners(demoAxes, pointsWithData, 'k');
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
