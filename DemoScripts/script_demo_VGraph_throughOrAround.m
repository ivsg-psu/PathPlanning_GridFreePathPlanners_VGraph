%% script_demo_VGraph_throughOrAround
% Demo: find the cost of cutting through an obstacle, from corner to
% corner, and see when a path planner should do that instead of going around.
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_throughOrAround
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_throughOrAround
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_throughOrAround.md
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
goalText = sprintf('%s: decide between going through an obstacle and around it', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: one tall obstacle between a start and a finish
clear polytopes
polytopes(1).vertices = [2 0; 3.5 -4.5; 5 0; 3.5 4; 2 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
startXY  = [0 0];
finishXY = [7 0];
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
startID  = size(pointsWithData,1)-1;
finishID = size(pointsWithData,1);
gapSize = 1; % there is only one obstacle, so any number will do

% The function this demo shows, for several costs of the obstacle. A cost of
% 0.5 means that moving inside is 1.5 times as hard as in free space.
costsToTry = [0 0.5 1 1.5 2];
numCosts = length(costsToTry);
bestPaths = cell(numCosts,1);
bestLengths = zeros(numCosts,1);
throughGraphs = cell(numCosts,1);
for ith_cost = 1:numCosts
    polytopes(1).cost = costsToTry(ith_cost);
    [cGraph, vGraph] = fcn_VGraph_findEdgeWeights(polytopes, pointsWithData, gapSize, (-1));
    throughGraphs{ith_cost} = cGraph;

    % What a planner does with it: MATLAB's own shortest path
    edgeWeights = cGraph;
    edgeWeights(isinf(edgeWeights)) = 0; % digraph reads 0 as "no edge"
    [bestPaths{ith_cost}, bestLengths(ith_cost)] = shortestpath(digraph(edgeWeights), startID, finishID);
end
isThroughEdge = ~isinf(cGraph) & vGraph~=1;
goesThrough = cellfun(@(pathIDs) any(isThroughEdge(sub2ind(size(vGraph), pathIDs(1:end-1), pathIDs(2:end)))), bestPaths);

% The cost at which both ways are equal: the way around has no part inside,
% and the way through has the obstacle's width, from corner 1 to corner 3
lengthAround = bestLengths(end);
widthInside = norm(pointsWithData(3,1:2) - pointsWithData(1,1:2));
lengthOutside = bestLengths(1) - widthInside;
costWhenEqual = (lengthAround - lengthOutside)/widthInside - 1;

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.PointsWithData = pointsWithData;
sceneData.VGraph = vGraph;
sceneData.IsThroughEdge = isThroughEdge;
sceneData.ThroughGraphs = throughGraphs;
sceneData.CostsToTry = costsToTry;
sceneData.BestPaths = bestPaths;
sceneData.BestLengths = bestLengths;
sceneData.GoesThrough = goesThrough;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): an obstacle can be soft, such as mud or tall grass. Is it better to go through it, or around?'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({'Panel 2: the free lines. Each costs its own length, and none enters the obstacle.'}, ...
    1, secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({'Panel 3: the lines through the obstacle, from corner to corner. Each costs (1 + cost) times its length.'; ...
    sprintf('Here the obstacle''s cost is %.1f, so moving inside is %.1f times as hard as outside.', costsToTry(2), 1+costsToTry(2))}, ...
    1, 2*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({'Panel 4: the cheapest path, as the obstacle''s cost goes up'}, ...
    numCosts, secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 5 (summary): below a cost of %.2f the path goes through, above it goes around (%.2f long).', costWhenEqual, lengthAround); ...
    'Notice: only lines from corner to corner go through. A planner that enters at any point of a side needs another method.'; ...
    closingLine}, 1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_throughOrAround', StartPanel=startPanel);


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
% Draws one stage (1 the goal, 2 the free lines, 3 the lines through the
% obstacle with their costs, 4 the cheapest path for one cost per step, 5
% the path through and the path around).
stepLines = {};
pointsWithData = sceneData.PointsWithData;
throughColor = [0.85 0.33 0.1];
aroundColor = [0 0.3 0.9];
fcn_INTERNAL_setAxes(demoAxes, [-1.5 8.5 -5.5 5]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes, [0.6 0.7 0.9], 'The obstacle');
if stage >= 2
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.VGraph, pointsWithData, '-', 'Color', [0.6 0.85 0.6], 'LineWidth', 1.5, ...
        'DisplayName', 'Free lines');
    fcn_INTERNAL_labelCorners(demoAxes, pointsWithData, 'k');
end
if stage >= 3
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.IsThroughEdge, pointsWithData, '--', 'Color', throughColor, 'LineWidth', 1.5, ...
        'DisplayName', 'Lines through the obstacle');
end
if 3 == stage
    cGraph = sceneData.ThroughGraphs{2};
    text(demoAxes, 4.3, 0.35, sprintf('%.2f', cGraph(1,3)), 'Color', throughColor, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    text(demoAxes, 3.6, -2, sprintf('%.2f', cGraph(2,4)), 'Color', throughColor, 'FontWeight', 'bold');
elseif 4 == stage
    pathXY = pointsWithData(sceneData.BestPaths{stepIndex},1:2);
    pathColor = aroundColor;
    wayText = 'around';
    if sceneData.GoesThrough(stepIndex)
        pathColor = throughColor;
        wayText = 'through';
    end
    plot(demoAxes, pathXY(:,1), pathXY(:,2), '-', 'Color', pathColor, 'LineWidth', 4, 'DisplayName', 'The cheapest path');
    stepLines = {sprintf('Cost %.1f: the cheapest path goes %s, for %.2f in all', ...
        sceneData.CostsToTry(stepIndex), wayText, sceneData.BestLengths(stepIndex))};
elseif 5 == stage
    pathNames = {'Through: best when the cost is low', 'Around: best when the cost is high'};
    pathColors = {throughColor, aroundColor};
    pathSteps = [1 length(sceneData.CostsToTry)];
    for ith_path = 1:2
        pathXY = pointsWithData(sceneData.BestPaths{pathSteps(ith_path)},1:2);
        plot(demoAxes, pathXY(:,1), pathXY(:,2), '-', 'Color', pathColors{ith_path}, 'LineWidth', 4, 'DisplayName', pathNames{ith_path});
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
