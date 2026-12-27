%% script_demo_VGraph_lookAhead
% Demo: judge each move by what is left to go: once by the straight
% line to the finish, once by the real route. See how the straight
% line, only a lower bound, can send a planner the wrong way.
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_lookAhead
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_lookAhead
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_lookAhead.md
%
% This script was written on 2026_12_24 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script, in the style of the Templates repo's demos
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Says "straight line" and "a lower bound" where it said "guess"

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
goalText = sprintf('%s: judge each move by what is left to go', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: two walls between a start and a finish. The way over the second
% wall is long, so the best way is below both
clear polytopes
polytopes(1).vertices = [2 -3; 3 -3; 3 2; 2 2; 2 -3];
polytopes(2).vertices = [5 -3; 6 -3; 6 7; 5 7; 5 -3];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
startXY  = [0 0];
finishXY = [8.5 0];
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
startID  = size(pointsWithData,1)-1;
finishID = size(pointsWithData,1);
isConcave = [];
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% The function this demo shows, with the two costs that look ahead
costByStraight = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement plus distance from finish'), (-1));
costByRoute = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement plus route to finish'), (-1));

% The moves from the start, and the route that is left after each of them
nextIDs = find(isfinite(costByStraight(startID,:)));
costOfMoving = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement distance'), (-1));
edgeWeights = costOfMoving;
edgeWeights(isinf(edgeWeights)) = 0; % digraph reads 0 as "no edge"
routesLeft = cell(length(nextIDs),1);
for ith_next = 1:length(nextIDs)
    routesLeft{ith_next} = shortestpath(digraph(edgeWeights), nextIDs(ith_next), finishID);
end

% What a greedy planner does with each cost
[straightPath, straightLength] = fcn_INTERNAL_walkGreedy(costByStraight, costOfMoving, startID);
[routePath, routeLength] = fcn_INTERNAL_walkGreedy(costByRoute, costOfMoving, startID);
numMoves = max(length(straightPath), length(routePath)) - 1;

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.PointsWithData = pointsWithData;
sceneData.VGraph = vGraph;
sceneData.StartID = startID;
sceneData.NextIDs = nextIDs;
sceneData.CostLists = {costByStraight(startID,nextIDs), costByRoute(startID,nextIDs)};
sceneData.RoutesLeft = routesLeft;
sceneData.Paths = {straightPath, routePath};

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
[~, bestByStraight] = min(sceneData.CostLists{1});
[~, bestByRoute] = min(sceneData.CostLists{2});
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): a greedy planner always makes the move that looks cheapest. What should "cheapest" count?'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): from the start, the planner can move to %.0f corners. The second wall can be passed only at its ends.', length(nextIDs))}, ...
    1, secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({'Panel 3: ''movement plus distance from finish'': the move, plus the straight line that is left'; ...
    sprintf('Corner %.0f looks best, but walls block its straight line.', nextIDs(bestByStraight))}, 1, 2*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({'Panel 4: ''movement plus route to finish'': the move, plus the shortest route that is left'; ...
    sprintf('Now corner %.0f is best.', nextIDs(bestByRoute))}, 1, 2*secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({'Panel 5: the greedy planner at work with each cost, move by move'}, numMoves, secondsPerStep, drawStage(5)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): the straight line leads to a path %.2f long, the real route to the shortest one, %.2f.', straightLength, routeLength); ...
    'Notice: the straight line is a quick lower bound on the distance left. The real route takes Dijkstra''s algorithm first.'; ...
    closingLine}, 1, secondsPerStep, drawStage(6))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_lookAhead', StartPanel=startPanel);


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

%% fcn_INTERNAL_walkGreedy
function [pathIDs, pathLength] = fcn_INTERNAL_walkGreedy(cGraph, costOfMoving, startID)
% The path of a greedy planner: from each point it makes the cheapest move
% to a point where it has not been yet, until it is at the finish, the last
% point
pathIDs = startID;
pathLength = 0;
while pathIDs(end) ~= size(cGraph,1)
    moveCosts = cGraph(pathIDs(end),:);
    moveCosts(pathIDs) = Inf;
    [lowestCost, nextID] = min(moveCosts);
    if isinf(lowestCost)
        error('The greedy planner is stuck: no move is left from point %.0f.', pathIDs(end));
    end
    pathLength = pathLength + costOfMoving(pathIDs(end),nextID);
    pathIDs = [pathIDs nextID]; %#ok<AGROW>
end
end % Ends fcn_INTERNAL_walkGreedy

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws one stage (1 the goal, 2 the graph and the moves from the start, 3
% the straight line left after each move, 4 the route left after each move,
% 5 both paths, one more move per step, 6 both whole paths).
stepLines = {};
pointsWithData = sceneData.PointsWithData;
finishXY = pointsWithData(end,1:2);
straightColor = [0.85 0.33 0.1];
routeColor = [0 0.3 0.9];
fcn_INTERNAL_setAxes(demoAxes, [-3.5 11.5 -4 8.5]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes, [0.6 0.7 0.9], 'Obstacles');
if stage >= 2
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.VGraph, pointsWithData, '-', 'Color', [0.6 0.85 0.6], 'LineWidth', 1, ...
        'DisplayName', 'The visibility graph');
end
if stage >= 2 && stage <= 4
    isFromStart = false(size(sceneData.VGraph));
    isFromStart(sceneData.StartID, sceneData.NextIDs) = true;
    fcn_INTERNAL_drawEdges(demoAxes, isFromStart | isFromStart', pointsWithData, '-', 'Color', 'k', 'LineWidth', 2, ...
        'DisplayName', 'Moves from the start');
end
if 3 == stage || 4 == stage
    for ith_next = 1:length(sceneData.NextIDs)
        if 3 == stage
            leftXY = [pointsWithData(sceneData.NextIDs(ith_next),1:2); finishXY];
            lineColor = straightColor;
            lineName = 'Straight on to the finish';
        else
            leftXY = pointsWithData(sceneData.RoutesLeft{ith_next},1:2);
            lineColor = routeColor;
            lineName = 'The shortest route left';
        end
        leftLine = plot(demoAxes, leftXY(:,1), leftXY(:,2), '-', 'Color', lineColor, 'LineWidth', 2.5, 'DisplayName', lineName);
        if ith_next > 1
            set(leftLine, 'HandleVisibility', 'off');
        end
    end
elseif stage >= 5
    pathNames = {'By the straight line', 'By the real route'};
    pathColors = {straightColor, routeColor};
    lineWidths = [6 3]; % the paths share a part, so one is drawn inside the other
    lengthsSoFar = zeros(1,2);
    for ith_path = 1:2
        pathIDs = sceneData.Paths{ith_path};
        if 5 == stage
            pathIDs = pathIDs(1:min(stepIndex+1, length(pathIDs)));
        end
        pathXY = pointsWithData(pathIDs,1:2);
        lengthsSoFar(ith_path) = sum(vecnorm(diff(pathXY,1,1),2,2));
        plot(demoAxes, pathXY(:,1), pathXY(:,2), '-', 'Color', pathColors{ith_path}, 'LineWidth', lineWidths(ith_path), ...
            'DisplayName', pathNames{ith_path});
    end
    if 5 == stage
        stepLines = {sprintf('After move %.0f: %.2f so far by the straight line, %.2f by the real route', stepIndex, lengthsSoFar)};
    end
end
if stage >= 2
    fcn_INTERNAL_labelCorners(demoAxes, pointsWithData, 'k');
end
fcn_INTERNAL_drawEnds(demoAxes, pointsWithData(sceneData.StartID,1:2), finishXY);

% The costs last, so they stay readable above every line
if 3 == stage || 4 == stage
    costList = sceneData.CostLists{stage-2};
    listLines = [{'Cost of the move'}, compose('start to %.0f: %.2f', [sceneData.NextIDs(:) costList(:)])'];
    text(demoAxes, -3.3, 8.3, listLines, 'BackgroundColor', 'w', 'EdgeColor', [0.4 0.4 0.4], ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', 'FontSize', 9);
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
