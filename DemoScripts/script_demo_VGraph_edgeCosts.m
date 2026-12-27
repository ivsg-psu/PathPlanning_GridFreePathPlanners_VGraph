%% script_demo_VGraph_edgeCosts
% Demo: turn a visibility graph into a cost graph, in the two basic
% ways, and see how a path planner uses each. (Demo lookAhead shows the two
% ways that combine them.)
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_edgeCosts
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_edgeCosts
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_edgeCosts.md
%
% This script was written on 2026_12_23 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script, in the style of the Templates repo's demos
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Says "a lower bound" where it said "a guess"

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
goalText = sprintf('%s: turn the graph into costs for a path planner', demoLabel);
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
isConcave = [];
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% The function this demo shows, with its two basic kinds of cost. An entry of
% Inf means there is no edge.
costOfMoving = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement distance'), (-1));
costToFinish = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('distance from finish'), (-1));

% The moves from the start, with both costs
startID  = numPoints-1;
finishID = numPoints;
nextIDs = find(isfinite(costOfMoving(startID,:)));
moveCosts   = costOfMoving(startID,nextIDs);
finishCosts = costToFinish(startID,nextIDs);

% What a planner does with the first kind: MATLAB's own shortest path
edgeWeights = costOfMoving;
edgeWeights(isinf(edgeWeights)) = 0; % digraph reads 0 as "no edge"
[pathIDs, pathLength] = shortestpath(digraph(edgeWeights), startID, finishID);

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.PointsWithData = pointsWithData;
sceneData.VGraph = vGraph;
sceneData.StartID = startID;
sceneData.NextIDs = nextIDs;
sceneData.MoveCosts = moveCosts;
sceneData.FinishCosts = finishCosts;
sceneData.PathIDs = pathIDs;
sceneData.PathLength = pathLength;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
[~, nearestNext] = min(finishCosts);
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): give each edge of the visibility graph a cost, so a planner can compare paths'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): a visibility graph with %.0f edges. We look at the %.0f edges that leave the start.', ...
    nnz(triu(vGraph,1)), length(nextIDs))}, 1, secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({'Panel 3: ''movement distance'': the cost of an edge is its own length'}, 1, 2*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({'Panel 4: ''distance from finish'': the cost of an edge is how far its end still is from the finish'; ...
    sprintf('The smallest is at corner %.0f: a greedy planner would go there first.', nextIDs(nearestNext))}, 1, 2*secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 5: adding up movement distances gives the shortest path: %.2f long, by way of corner %s', ...
    pathLength, strjoin(string(pathIDs(2:end-1)), ', then corner '))}, 1, 2*secondsPerStep, drawStage(5)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): the first cost measures the path (%.2f long here); the second is a lower bound on the distance left.', pathLength); ...
    'Notice: A-star uses both: the distance moved so far, plus the distance still to the finish.'; ...
    closingLine}, 1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_edgeCosts', StartPanel=startPanel);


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
% Draws one stage (1 the goal, 2 the graph and the edges from the start, 3
% each edge's length, 4 the distance from each edge's end to the finish, 5
% the shortest path).
stepLines = {};
pointsWithData = sceneData.PointsWithData;
startXY = pointsWithData(sceneData.StartID,1:2);
finishXY = pointsWithData(end,1:2);
fcn_INTERNAL_setAxes(demoAxes, [-1.5 10 -2.8 6]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes, [0.6 0.7 0.9], 'Obstacles');
if stage >= 2
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.VGraph, pointsWithData, '-', 'Color', [0.6 0.85 0.6], 'LineWidth', 1, ...
        'DisplayName', 'The visibility graph');
end
if stage >= 2 && stage <= 4
    isFromStart = false(size(sceneData.VGraph));
    isFromStart(sceneData.StartID, sceneData.NextIDs) = true;
    isFromStart = isFromStart | isFromStart';
    fcn_INTERNAL_drawEdges(demoAxes, isFromStart, pointsWithData, '-', 'Color', [0 0.3 0.9], 'LineWidth', 2, ...
        'DisplayName', 'Edges from the start');
end
if 4 == stage
    for nextID = sceneData.NextIDs
        remainingLine = plot(demoAxes, [pointsWithData(nextID,1) finishXY(1)], [pointsWithData(nextID,2) finishXY(2)], '-', ...
            'Color', [0.85 0.33 0.1], 'LineWidth', 1.5, 'DisplayName', 'Straight on to the finish');
        if nextID ~= sceneData.NextIDs(1)
            set(remainingLine, 'HandleVisibility', 'off');
        end
    end
end
if 5 == stage
    pathXY = pointsWithData(sceneData.PathIDs,1:2);
    plot(demoAxes, pathXY(:,1), pathXY(:,2), '-', 'Color', [0.8 0 0.6], 'LineWidth', 4, ...
        'DisplayName', sprintf('The shortest path, %.2f', sceneData.PathLength));
end
if stage >= 2
    fcn_INTERNAL_labelCorners(demoAxes, pointsWithData, 'k');
end
fcn_INTERNAL_drawEnds(demoAxes, startXY, finishXY);

% The costs last, so they stay readable above every line
if 3 == stage || 4 == stage
    % One list at the lower right: the lines are too close together to hold
    % a label each
    if 3 == stage
        listLines = [{'Length'}, compose('start to %.0f: %.2f', [sceneData.NextIDs(:) sceneData.MoveCosts(:)])'];
    else
        listLines = [{'Still to go'}, compose('from %.0f: %.2f', [sceneData.NextIDs(:) sceneData.FinishCosts(:)])'];
    end
    text(demoAxes, 9.9, -2.7, listLines, 'BackgroundColor', 'w', 'EdgeColor', [0.4 0.4 0.4], ...
        'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'FontSize', 9);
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
