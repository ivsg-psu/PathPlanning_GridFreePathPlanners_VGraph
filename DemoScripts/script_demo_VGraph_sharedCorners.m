%% script_demo_VGraph_sharedCorners
% Demo: find the corners and the sides that touching obstacles share,
% and choose whether a path may pass between the obstacles along a shared side.
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_sharedCorners
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_sharedCorners
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_sharedCorners.md
%
% This script was written on 2026_12_24 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script, in the style of the Templates repo's demos

% TO-DO:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu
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
goalText = sprintf('%s: find the corners and sides that touching obstacles share', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: three obstacles that touch, and one on its own
clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [2 0; 4 0; 4 2; 2 2; 2 0];
polytopes(3).vertices = [0 2; 2 2; 1.5 4; 0 4; 0 2];
polytopes(4).vertices = [5.5 0.5; 7.5 0; 6.8 2.5; 5.5 0.5];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);

% The first function this demo shows
uniquePoints = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData, (-1));
numRows = size(pointsWithData,1);
numPlaces = length(uniquePoints);
numObstaclesAtPlace = cellfun(@length, {uniquePoints.polys});
sharedIDs = find(numObstaclesAtPlace>1);

% The graph of the same map, with a start and a finish
startXY  = [2 -1.5];
finishXY = [2.6 4.5];
pointsWithEnds = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
isConcave = [];
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithEnds, pointsWithEnds, (isConcave), (-1));

% The second function this demo shows, with three choices: every shared side
% can be used, none can, or only the one between obstacles 1 and 3
onlyOneAndThree = zeros(length(polytopes));
onlyOneAndThree(1,3) = 1;
onlyOneAndThree(3,1) = 1;
choices = {1, 0, onlyOneAndThree};
choiceNames = {'All shared sides can be used', 'No shared side can be used', 'Only the side between obstacles 1 and 3 can be used'};
numChoices = length(choices);
newVGraphs = cell(numChoices,1);
pathsXY = cell(numChoices,1);
pathLengths = zeros(numChoices,1);
for ith_choice = 1:numChoices
    [newVGraphs{ith_choice}, isSharedEdge] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithEnds, polytopes, (choices{ith_choice}), (-1));

    % The shortest path from the start to the finish. The edges are given as a
    % list, since corners in one place have an edge of length 0
    [fromIDs, toIDs] = find(triu(newVGraphs{ith_choice}, 1));
    edgeLengths = vecnorm(pointsWithEnds(fromIDs,1:2) - pointsWithEnds(toIDs,1:2), 2, 2);
    numPoints = size(pointsWithEnds,1);
    [pathIDs, pathLengths(ith_choice)] = shortestpath(graph(fromIDs, toIDs, edgeLengths, numPoints), numPoints-1, numPoints);
    pathsXY{ith_choice} = pointsWithEnds(pathIDs,1:2);
end

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.PointsWithData = pointsWithData;
sceneData.UniquePoints = uniquePoints;
sceneData.SharedIDs = sharedIDs;
sceneData.PointsWithEnds = pointsWithEnds;
sceneData.VGraph = vGraph;
sceneData.IsSharedEdge = isSharedEdge;
sceneData.NewVGraphs = newVGraphs;
sceneData.ChoiceNames = choiceNames;
sceneData.PathsXY = pathsXY;
sceneData.PathLengths = pathLengths;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): when obstacles touch, they share corners and sides. Find them, and choose whether a path may pass there.'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): the points table has %.0f rows, one per corner of each obstacle. Each number is written toward its own obstacle.', numRows); ...
    'Where obstacles touch, one place has several numbers.'}, 1, 2*secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({'Panel 3: the function finds the places with more than one row, and lists their obstacles'}, ...
    length(sharedIDs), secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 4: all corners found: %.0f rows are %.0f places, and %.0f of them are shared', numRows, numPlaces, length(sharedIDs))}, ...
    1, secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({'Panel 5: the visibility graph has edges along the shared sides too, between the obstacles (orange)'; ...
    'There is no gap: a path along such an edge has no width. May a vehicle use it? That depends on the map.'}, 1, 2*secondsPerStep, drawStage(5)); ...
    fcn_INTERNAL_makePanel({'Panel 6: the shortest path, for three choices of which shared sides can be used'}, ...
    numChoices, 2*secondsPerStep, drawStage(6)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 7 (summary): between the obstacles the path is %.2f long, around them %.2f.', pathLengths(1), pathLengths(2)); ...
    'Notice: the choice is about sides. Where obstacles meet at a corner only, a path can still pass by that corner.'; ...
    closingLine}, 1, secondsPerStep, drawStage(7))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_sharedCorners', StartPanel=startPanel);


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
% Draws one stage (1 the goal, 2 the rows of the table, 3 the shared places,
% up to this step, 4 every place, 5 the graph and its shared edges, 6 the
% shortest path for one choice per step, 7 the paths between and around).
stepLines = {};
pointsWithData = sceneData.PointsWithData;
uniquePoints = sceneData.UniquePoints;
sharedIDs = sceneData.SharedIDs;
sharedColor = [0.85 0.33 0.1];
pathColor = [0 0.3 0.9];
fcn_INTERNAL_setAxes(demoAxes, [-1.5 9 -2 5.5]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes, [0.6 0.7 0.9], 'Obstacles');

% Each obstacle's own number, in its middle
for ith_poly = 1:length(sceneData.Polytopes)
    middleXY = mean([sceneData.Polytopes(ith_poly).xv' sceneData.Polytopes(ith_poly).yv'], 1);
    text(demoAxes, middleXY(1), middleXY(2), sprintf('obstacle %.0f', ith_poly), 'HorizontalAlignment', 'center', 'Color', [0.3 0.3 0.3], 'FontSize', 8);
end
if stage >= 5
    % The graph, its edges along the shared sides, and the paths
    pointsWithEnds = sceneData.PointsWithEnds;
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.VGraph & ~sceneData.IsSharedEdge, pointsWithEnds, '-', 'Color', [0.6 0.85 0.6], ...
        'LineWidth', 1, 'DisplayName', 'The visibility graph');
    if 5 == stage
        fcn_INTERNAL_drawEdges(demoAxes, sceneData.IsSharedEdge, pointsWithEnds, '-', 'Color', sharedColor, ...
            'LineWidth', 5, 'DisplayName', 'Edges along a shared side');
    elseif 6 == stage
        isOpen = sceneData.IsSharedEdge & sceneData.NewVGraphs{stepIndex}==1;
        fcn_INTERNAL_drawEdges(demoAxes, isOpen, pointsWithEnds, '-', 'Color', [0 0.6 0], ...
            'LineWidth', 8, 'DisplayName', 'Shared side, can be used');
        fcn_INTERNAL_drawEdges(demoAxes, sceneData.IsSharedEdge & ~isOpen, pointsWithEnds, '-', 'Color', [0.8 0 0], ...
            'LineWidth', 8, 'DisplayName', 'Shared side, cannot be used');
        thisPath = sceneData.PathsXY{stepIndex};
        plot(demoAxes, thisPath(:,1), thisPath(:,2), '-', 'Color', pathColor, 'LineWidth', 3, 'DisplayName', 'The shortest path');
        stepLines = {sprintf('%s: the path is %.2f long', sceneData.ChoiceNames{stepIndex}, sceneData.PathLengths(stepIndex))};
    else
        betweenXY = sceneData.PathsXY{1};
        aroundXY = sceneData.PathsXY{2};
        plot(demoAxes, betweenXY(:,1), betweenXY(:,2), '-', 'Color', sharedColor, 'LineWidth', 4, 'DisplayName', 'Shared sides can be used');
        plot(demoAxes, aroundXY(:,1), aroundXY(:,2), '-', 'Color', pathColor, 'LineWidth', 4, 'DisplayName', 'Shared sides cannot be used');
    end
    fcn_INTERNAL_drawEnds(demoAxes, pointsWithEnds(end-1,1:2), pointsWithEnds(end,1:2));
end
if stage >= 2 && stage <= 4
    plot(demoAxes, pointsWithData(:,1), pointsWithData(:,2), 'o', 'MarkerSize', 6, 'MarkerFaceColor', [0 0.3 0.9], ...
        'MarkerEdgeColor', 'k', 'DisplayName', 'Corners');
end
if 2 == stage
    % Each row's number, a little toward the middle of its own obstacle
    for ith_row = 1:size(pointsWithData,1)
        sameObstacle = pointsWithData(:,4)==pointsWithData(ith_row,4);
        towardMiddle = mean(pointsWithData(sameObstacle,1:2), 1) - pointsWithData(ith_row,1:2);
        labelXY = pointsWithData(ith_row,1:2) + 0.4*towardMiddle/norm(towardMiddle);
        text(demoAxes, labelXY(1), labelXY(2), sprintf('%.0f', ith_row), 'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
    end
end
if 3 == stage || 4 == stage
    numShown = length(sharedIDs);
    if 3 == stage
        numShown = stepIndex;
    end
    % An empty plot, so the legend is the same at every step
    plot(demoAxes, nan, nan, 'o', 'MarkerSize', 12, 'MarkerFaceColor', sharedColor, 'MarkerEdgeColor', 'k', 'DisplayName', 'Shared by obstacles');
    for ith_shared = 1:numShown
        thisPoint = uniquePoints(sharedIDs(ith_shared));
        plot(demoAxes, thisPoint.x, thisPoint.y, 'o', 'MarkerSize', 12, 'MarkerFaceColor', sharedColor, ...
            'MarkerEdgeColor', 'k', 'HandleVisibility', 'off');
        text(demoAxes, thisPoint.x+0.25, thisPoint.y+0.3, strjoin(string(thisPoint.polys), ', '), ...
            'Color', sharedColor, 'FontWeight', 'bold');
    end
end
if 3 == stage
    thisPoint = uniquePoints(sharedIDs(stepIndex));
    stepLines = {sprintf('The corner at (%.0f, %.0f) belongs to obstacles %s', thisPoint.x, thisPoint.y, strjoin(string(thisPoint.polys), ', '))};
end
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
