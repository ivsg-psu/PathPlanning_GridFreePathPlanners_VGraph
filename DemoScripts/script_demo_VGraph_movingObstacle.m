%% script_demo_VGraph_movingObstacle
% Demo: find what can be reached when an obstacle moves. Time becomes a third
% axis: the moving obstacle is then a solid that stands still, and a trip is a
% line that goes upward. Then one more point is added to the finished graph.
% Last, one search of the graph finds the cheapest trip and the best time to
% arrive, by joining all goal points to one virtual point.
%
% This example is in meters and seconds: a person walks past a cart that moves.
% The functions themselves use whatever units a map has.
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_movingObstacle
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_movingObstacle
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_movingObstacle.md
%
% This script was written on 2026_12_26 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script, in the style of the Templates repo's demos
% - Added panels 8 to 13: the best time to arrive, by one search to a virtual
%   % goal point (Sean Brennan's idea, 2026-12-26)
% - Every axis and every number names its unit

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - fcn_INTERNAL_findBestArrival could become a function of a library: a
%   % virtual goal point works for any set of goals, not only for times


%% Settings for this demo
secondsPerStep = 2;   % how long each step shows while playing
secondsPerMove = 0.5; % the same, for the panel that shows movement

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_VGraph_3dGraphGlobal','file') || ~exist('fcn_VGraph_demoPanels','file')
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
goalText = sprintf('%s: find what can be reached when an obstacle moves, and when to arrive', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The obstacle: a box that moves 4 m to the right from 0 s to 10 s. One row per
% corner and time: [x y t corner], in m and s
lastTime = 10;
movement = [4 0];
boxCorners = [2 2; 5 2; 5 3.5; 2 3.5];
earlyCorners = [boxCorners zeros(4,1)];
lateCorners  = [boxCorners+movement lastTime*ones(4,1)];
clear timeSpacePolytopes
timeSpacePolytopes.vertices = [earlyCorners (1:4)'; lateCorners (1:4)'];

% Its four walls in x, y and time, each as two triangles
nextCorner = [2 3 4 1];
allSurfels = [earlyCorners earlyCorners(nextCorner,:) lateCorners(nextCorner,:); ...
    earlyCorners lateCorners(nextCorner,:) lateCorners];

% The points a path may use: the corners at every second time, the start at
% time 0, and the finish at every second time from time 4 on
verts = [];
for thisTime = 0:2:lastTime
    verts = [verts; boxCorners+movement*thisTime/lastTime, thisTime*ones(4,1)]; %#ok<AGROW>
end
start  = [4.5 0.5 0];
finish = [repmat([4.5 5.5],4,1) (4:2:lastTime)'];
speedLimit = 1.2; % in m/s
pricePerTime = 0.3; % in m per s, for the third cost of panel 12: one second costs as much as 0.3 m of way

% The function this demo shows
vGraph = fcn_VGraph_3dGraphGlobal(verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, FigNum=-1);

% One more point, on the left of the box, added to the finished graph
newPoint = [1.6 3 4];
newVGraph = fcn_VGraph_3dGraphAddPoints(verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, newPoint, vGraph, FigNum=-1);

% Sort the points by why they can or cannot be reached from the start
allPoints = [verts; start; finish; newPoint];
startID = size(verts,1)+1;
numOld  = size(vGraph,1);
otherIDs = setdiff(1:numOld, startID);
travelTimes = allPoints(otherIDs,3) - start(3);
distances = vecnorm(allPoints(otherIDs,1:2) - start(1:2), 2, 2);
isTooFast = distances >= speedLimit*travelTimes;
isSeen = vGraph(startID,otherIDs)'==1;
isHidden = ~isTooFast & ~isSeen;

% What the drawing function needs, in one structure
sceneData.BoxCorners = boxCorners;
sceneData.Movement = movement;
sceneData.LastTime = lastTime;
sceneData.AllSurfels = allSurfels;
sceneData.AllPoints = allPoints;
sceneData.StartID = startID;
sceneData.FinishIDs = startID+(1:size(finish,1));
sceneData.SeenIDs = otherIDs(isSeen);
sceneData.TooFastIDs = otherIDs(isTooFast);
sceneData.HiddenIDs = otherIDs(isHidden);
sceneData.VGraph = newVGraph;
sceneData.NumOld = numOld;
numEdges = nnz(vGraph) - numOld; % each point sees itself, which is no edge
numNewEdges = nnz(newVGraph) - size(newVGraph,1) - numEdges;

% The best time to arrive. Each edge of the graph is a link with a cost. A trip
% ends at the finish, so no link leaves a goal point
goalIDs = sceneData.FinishIDs;
isLink = newVGraph==1 & ~eye(size(newVGraph));
isLink(goalIDs,:) = false;
[fromID, toID] = find(isLink);
linkDistances = vecnorm(allPoints(toID,1:2) - allPoints(fromID,1:2), 2, 2);
linkTimes = allPoints(toID,3) - allPoints(fromID,3);

% One search for each of three costs. For comparison, also one search for each
% goal point: the cheapest of those must be the same
linkCosts = {linkDistances, linkTimes, linkDistances + pricePerTime*linkTimes};
numCosts = length(linkCosts);
trips = cell(1,numCosts);
tripLengths = zeros(1,numCosts);
arrivalTimes = zeros(1,numCosts);
bestCosts = zeros(1,numCosts);
costPerGoal = zeros(numCosts,length(goalIDs));
for ith_cost = 1:numCosts
    [trips{ith_cost}, bestCosts(ith_cost)] = fcn_INTERNAL_findBestArrival(fromID, toID, linkCosts{ith_cost}, startID, goalIDs);
    if isempty(trips{ith_cost})
        error('No trip reaches the finish by time %.0f. Raise speedLimit, or lastTime.', lastTime);
    end
    arrivalTimes(ith_cost) = allPoints(trips{ith_cost}(end),3);
    tripLengths(ith_cost) = sum(vecnorm(diff(allPoints(trips{ith_cost},1:2)),2,2));
    for ith_goal = 1:length(goalIDs)
        [~, costPerGoal(ith_cost,ith_goal)] = fcn_INTERNAL_findBestArrival(fromID, toID, linkCosts{ith_cost}, startID, goalIDs(ith_goal));
    end
end
if any(abs(bestCosts' - min(costPerGoal,[],2)) > 1e-9)
    error('The search to the virtual point and the separate searches do not agree.');
end
sceneData.Trips = trips;
sceneData.CostPerGoal = costPerGoal;
sceneData.VirtualPoint = [0.8 5.5 7]; % only for the picture: it has no place on the map

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): which points can be reached from the start, while the box moves?'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): the box moves %.0f m to the right, from 0 s to %.0f s. The speed limit is %.1f m/s.', movement(1), lastTime, speedLimit)}, ...
    lastTime+1, secondsPerMove, drawStage(2)); ...
    fcn_INTERNAL_makePanel({'Panel 3: the same with time as the third axis, upward. The moving box is a slanted solid that stands still.'; ...
    'The finish is a column of points: it can be reached at several times.'}, 1, 2*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 4: from the start, %.0f of %.0f points are too far for the time there is, or not later.', nnz(isTooFast), length(otherIDs)); ...
    sprintf('The box hides %.0f more (red). The other %.0f can be reached (green).', nnz(isHidden), nnz(isSeen))}, 1, 2*secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 5: the same for every point gives the visibility graph: %.0f edges, all upward in time', numEdges)}, ...
    1, 2*secondsPerStep, drawStage(5)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 6: one more point, added to the finished graph: only its own %.0f edges are new', numNewEdges)}, ...
    1, 2*secondsPerStep, drawStage(6)); ...
    fcn_INTERNAL_makePanel({'Panel 7 (so far): with time as an axis, a moving obstacle is one more solid to go around.'; ...
    'Notice: an edge here has a direction. Nothing goes back in time, so the graph is not symmetric.'}, ...
    1, 2*secondsPerStep, drawStage(7)); ...
    fcn_INTERNAL_makePanel({'Panel 8 (next question): when is it best to arrive? The finish is one place at several times: a column of goal points.'; ...
    sprintf('One search per goal point would answer it. Here that is %.0f searches; it can be hundreds.', length(goalIDs))}, ...
    1, 2*secondsPerStep, drawStage(8)); ...
    fcn_INTERNAL_makePanel({'Panel 9 (the trick): add one virtual point, and link every goal point to it at a cost of 0.'; ...
    'Every way to the virtual point passes a goal point, and the last link adds nothing. So ONE search finds the best goal point.'}, ...
    1, 3*secondsPerStep, drawStage(9)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 10: cost = distance. One search finds the shortest trip, %.2f m long. It arrives at %.0f s.', tripLengths(1), arrivalTimes(1)); ...
    'Above each goal point: the lowest cost to get there, from a separate search. The one search finds the lowest of them.'}, ...
    1, 3*secondsPerStep, drawStage(10)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 11: cost = time. The same search finds the earliest arrival, at %.0f s.', arrivalTimes(2)); ...
    sprintf('That trip is %.2f m long, and the shortest one was %.2f m.', tripLengths(2), tripLengths(1))}, 1, 3*secondsPerStep, drawStage(11)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 12: cost = both: each second counts as much as %.1f m of way, so this cost is in m. Now it is best to arrive at %.0f s.', pricePerTime, arrivalTimes(3)); ...
    sprintf('That trip is %.2f m long. The best time need not be the first or the last: the search picks it.', tripLengths(3))}, 1, 3*secondsPerStep, drawStage(12)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 13 (summary): one graph, one virtual point, and one search per cost: arrive at %.0f s, %.0f s or %.0f s.', arrivalTimes); ...
    'Notice: this works for any set of goals, such as times, parking places or chargers. The virtual point is nowhere on the map.'; ...
    'So an A* planner must guess the way to the nearest goal point, or use 0.'; ...
    closingLine}, 1, secondsPerStep, drawStage(13))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_movingObstacle', StartPanel=startPanel);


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

%% fcn_INTERNAL_findBestArrival
function [tripIDs, tripCost] = fcn_INTERNAL_findBestArrival(fromID, toID, linkCosts, startID, goalIDs)
% The cheapest trip from the start to any of the goal points, by one search.
% A virtual point is added, and each goal point is linked to it at a cost of 0.
% The cheapest way to the virtual point then goes through the best goal point.
% The links are given as lists: a cost matrix would lose the links of cost 0.
% tripIDs ends at that goal point. If no goal can be reached, it is empty, and
% tripCost is Inf
goalIDs = goalIDs(:);
virtualID = max([fromID; toID; startID; goalIDs]) + 1;
linksWithVirtual = digraph([fromID; goalIDs], [toID; repmat(virtualID,length(goalIDs),1)], ...
    [linkCosts; zeros(length(goalIDs),1)], virtualID);
[tripIDs, tripCost] = shortestpath(linksWithVirtual, startID, virtualID); % Dijkstra's algorithm
tripIDs = tripIDs(1:end-1); % without the virtual point
end % Ends fcn_INTERNAL_findBestArrival

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws one stage: 1 the map from above, 2 the same while the box moves, 3 time
% as the third axis, 4 what the start can reach, 5 the whole graph, 6 the edges
% of the added point, 7 the graph with that point, 8 the goal points alone, 9
% their links to the virtual point, 10 to 12 the best trip for each cost, 13 all
% three trips
if stage <= 2
    stepLines = fcn_INTERNAL_drawMap(demoAxes, sceneData, stage, stepIndex);
    return
end
stepLines = {};
points = sceneData.AllPoints;
grid(demoAxes, 'on');
view(demoAxes, [-35 20]);
xlim(demoAxes, [0 10]);
ylim(demoAxes, [0 6]);
zlim(demoAxes, [0 sceneData.LastTime]);
xlabel(demoAxes, 'x (m)');
ylabel(demoAxes, 'y (m)');
zlabel(demoAxes, 'time (s)');
surfels = sceneData.AllSurfels;
patch(demoAxes, 'XData', surfels(:,[1 4 7])', 'YData', surfels(:,[2 5 8])', 'ZData', surfels(:,[3 6 9])', ...
    'FaceColor', [0.6 0.7 0.9], 'FaceAlpha', 0.5, 'EdgeColor', 'none', 'DisplayName', 'The box over time');

isOld = false(size(sceneData.VGraph));
isOld(1:sceneData.NumOld,1:sceneData.NumOld) = true;
isEdge = sceneData.VGraph==1 & ~eye(size(isOld));
newID = size(points,1);
if 4 == stage
    fromStart = false(size(isEdge));
    fromStart(sceneData.StartID, sceneData.HiddenIDs) = true;
    fcn_INTERNAL_drawEdges(demoAxes, fromStart, points, [0.85 0.1 0.1], 1.5, 'Hidden by the box');
    fromStart(:) = false;
    fromStart(sceneData.StartID, sceneData.SeenIDs) = true;
    fcn_INTERNAL_drawEdges(demoAxes, fromStart, points, [0 0.6 0], 2, 'Can be reached');
    plot3(demoAxes, points(sceneData.TooFastIDs,1), points(sceneData.TooFastIDs,2), points(sceneData.TooFastIDs,3), 'o', ...
        'MarkerSize', 6, 'MarkerFaceColor', [0.6 0.6 0.6], 'MarkerEdgeColor', 'k', 'DisplayName', 'Too far, or not later');
elseif stage >= 5 && stage <= 7
    fcn_INTERNAL_drawEdges(demoAxes, isEdge & isOld, points, [0.4 0.75 0.4], 0.5, 'The visibility graph');
end
if stage >= 6 && stage <= 7
    fcn_INTERNAL_drawEdges(demoAxes, isEdge & ~isOld, points, [0.85 0.33 0.1], 2.5, 'Edges of the added point');
    plot3(demoAxes, points(newID,1), points(newID,2), points(newID,3), 'd', 'MarkerSize', 10, ...
        'MarkerFaceColor', [0.85 0.33 0.1], 'MarkerEdgeColor', 'k', 'DisplayName', 'The added point');
end
if stage >= 9
    fcn_INTERNAL_drawArrivals(demoAxes, sceneData, stage);
end
cornerIDs = 1:sceneData.StartID-1;
plot3(demoAxes, points(cornerIDs,1), points(cornerIDs,2), points(cornerIDs,3), 'k.', 'MarkerSize', 10, 'DisplayName', 'Corners of the box');
plot3(demoAxes, points(sceneData.StartID,1), points(sceneData.StartID,2), points(sceneData.StartID,3), 'o', 'MarkerSize', 10, ...
    'MarkerFaceColor', [0 0.6 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Start');
plot3(demoAxes, points(sceneData.FinishIDs,1), points(sceneData.FinishIDs,2), points(sceneData.FinishIDs,3), 's', 'MarkerSize', 9, ...
    'MarkerFaceColor', [0.8 0 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Finish, at several times');
legend(demoAxes);
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_drawArrivals
function fcn_INTERNAL_drawArrivals(demoAxes, sceneData, stage)
% The virtual point with its links of cost 0, and the best trip for one cost
% (stages 10 to 12) or for each of the three (stage 13)
points = sceneData.AllPoints;
goals = points(sceneData.FinishIDs,1:3);
costUnits = {'m', 's', 'm'};
virtualPoint = sceneData.VirtualPoint;
set(demoAxes, 'SortMethod', 'childorder'); % what is drawn last is on top, so the costs stay readable
isZeroLink = false(size(goals,1)+1); % the goal points, then the virtual point
isZeroLink(1:end-1,end) = true;
fcn_INTERNAL_drawEdges(demoAxes, isZeroLink, [goals; virtualPoint], [0.5 0.5 0.5], 1.5, 'Links of cost 0');
tripColors = {[0 0.3 0.9], [0.85 0.33 0.1], [0.5 0 0.6]};
tripNames = {'Cost: distance', 'Cost: time', 'Cost: both'}; % one name per unit in costUnits
if stage <= 12
    shownCosts = stage-9;
else
    shownCosts = 1:3;
end
for ith_cost = shownCosts(shownCosts>=1)
    tripPoints = [points(sceneData.Trips{ith_cost},1:3); virtualPoint];
    plot3(demoAxes, tripPoints(:,1), tripPoints(:,2), tripPoints(:,3), '-', 'Color', tripColors{ith_cost}, ...
        'LineWidth', 3.5, 'DisplayName', tripNames{ith_cost});
end
if isscalar(shownCosts) && shownCosts >= 1
    goalCosts = sceneData.CostPerGoal(shownCosts,:);
    for ith_goal = 1:length(goalCosts)
        costText = sprintf('%.2f %s', goalCosts(ith_goal), costUnits{shownCosts});
        textWeight = 'normal';
        if isinf(goalCosts(ith_goal))
            costText = 'too early';
        elseif goalCosts(ith_goal) == min(goalCosts)
            costText = [costText ' (lowest)']; %#ok<AGROW>
            textWeight = 'bold';
        end
        text(demoAxes, goals(ith_goal,1), goals(ith_goal,2), goals(ith_goal,3)+0.25, costText, ...
            'FontWeight', textWeight, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
    end
end
plot3(demoAxes, virtualPoint(1), virtualPoint(2), virtualPoint(3), 'p', 'MarkerSize', 16, ...
    'MarkerFaceColor', [1 0.85 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Virtual point');
end % Ends fcn_INTERNAL_drawArrivals

%% fcn_INTERNAL_drawMap
function stepLines = fcn_INTERNAL_drawMap(demoAxes, sceneData, stage, stepIndex)
% The map from above, with the box where it is at the time of this step
thisTime = stepIndex-1;
cornersNow = sceneData.BoxCorners + sceneData.Movement*thisTime/sceneData.LastTime;
grid(demoAxes, 'on');
axis(demoAxes, 'equal');
xlim(demoAxes, [0 10]);
ylim(demoAxes, [0 6]);
xlabel(demoAxes, 'x (m)');
ylabel(demoAxes, 'y (m)');
patch(demoAxes, 'XData', cornersNow(:,1), 'YData', cornersNow(:,2), 'FaceColor', [0.6 0.7 0.9], 'FaceAlpha', 0.5, ...
    'EdgeColor', [0.3 0.3 0.3], 'LineWidth', 1.5, 'DisplayName', 'The box');
startXY  = sceneData.AllPoints(sceneData.StartID,1:2);
finishXY = sceneData.AllPoints(sceneData.FinishIDs(1),1:2);
plot(demoAxes, startXY(1), startXY(2), 'o', 'MarkerSize', 10, 'MarkerFaceColor', [0 0.6 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Start');
plot(demoAxes, finishXY(1), finishXY(2), 's', 'MarkerSize', 10, 'MarkerFaceColor', [0.8 0 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Finish');
stepLines = {};
if 2 == stage
    stepLines = {sprintf('Time: %.0f s', thisTime)};
end
legend(demoAxes);
end % Ends fcn_INTERNAL_drawMap

%% fcn_INTERNAL_drawEdges
function fcn_INTERNAL_drawEdges(demoAxes, isEdge, points, lineColor, lineWidth, displayName)
% Draws every edge marked in isEdge as one line object, with a gap after each
% edge, so the legend has one entry
[fromID, toID] = find(isEdge);
gaps = nan(length(fromID),1);
xData = [points(fromID,1) points(toID,1) gaps]';
yData = [points(fromID,2) points(toID,2) gaps]';
tData = [points(fromID,3) points(toID,3) gaps]';
plot3(demoAxes, xData(:), yData(:), tData(:), '-', 'Color', lineColor, 'LineWidth', lineWidth, 'DisplayName', displayName);
end % Ends fcn_INTERNAL_drawEdges
