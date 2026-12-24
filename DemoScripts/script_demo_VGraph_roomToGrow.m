%% script_demo_VGraph_roomToGrow
% Demo: estimate how far the obstacles could grow, on each side of an
% edge, before they block it (the dilation robustness of the edge).
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_roomToGrow
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_roomToGrow
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_roomToGrow.md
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
goalText = sprintf('%s: find how far obstacles can grow before an edge is blocked', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: two obstacles with a gap between them, a start and a finish
clear polytopes
polytopes(1).vertices = [0 0; 4 0; 4 2; 2 2.5; 0 0];
polytopes(2).vertices = [0 -1.5; 4 -1.5; 5 -2.5; 3 -3.5; 0 -1.5];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
startXY  = [-2 -0.5];
finishXY = [6 -0.5];
[pointsWithData, startPointData, finishPointData] = ...
    fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
numPoints = size(pointsWithData,1);
isConcave = [];
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% The function this demo shows. It takes the corners, the start and the
% finish as separate inputs, and gives a page for each side of an edge:
% page 1 to its left, page 2 to its right, looking along the edge.
mode = '2d';
plottingOptions = [];
dilationRobustness = fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData(1:end-2,:), startPointData, finishPointData, vGraph, mode, polytopes, (plottingOptions), (-1));

% The edge through the gap, from the start to the finish
startID  = numPoints-1;
finishID = numPoints;
roomLeft  = dilationRobustness(startID, finishID, 1);
roomRight = dilationRobustness(startID, finishID, 2);

% For every edge, the smaller of its two sides decides
roomOfEdge = min(dilationRobustness, [], 3);
roomOfEdge(vGraph~=1) = nan;
roomOfEdge(logical(eye(numPoints))) = nan;

% Edges with at least as much room as the one through the gap, with less,
% and with none (they run along a side of an obstacle)
leastRoom = 0.01; % less than this counts as none
roomThroughGap = min(roomLeft, roomRight);
hasMuch   = roomOfEdge >= roomThroughGap - 1e-6;
hasLittle = roomOfEdge > leastRoom & ~hasMuch;
hasNone   = roomOfEdge <= leastRoom;

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.PointsWithData = pointsWithData;
sceneData.RoomLeft = roomLeft;
sceneData.RoomRight = roomRight;
sceneData.HasMuch = hasMuch;
sceneData.HasLittle = hasLittle;
sceneData.HasNone = hasNone;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
numMuch   = nnz(triu(hasMuch,1));
numLittle = nnz(triu(hasLittle,1));
numNone   = nnz(triu(hasNone,1));
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): a path may be clear, but how close does it pass? Find how far the obstacles could grow before they block it.'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({'Panel 2 (setup): two obstacles, and the edge from the start to the finish through the gap between them'}, ...
    1, secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 3: to the left of the edge, looking toward the finish, there is %.2f of room', roomLeft)}, ...
    1, 2*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 4: to its right there is %.2f. The smaller side decides: %.2f.', roomRight, roomThroughGap)}, ...
    1, 2*secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 5: the same for every edge: %.0f have at least %.2f, %.0f have less, and %.0f run along a side and have none', ...
    numMuch, roomThroughGap, numLittle, numNone)}, 1, 2*secondsPerStep, drawStage(5)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): the edge through the gap survives until the obstacles grow by about %.2f.', roomThroughGap); ...
    'Notice: this is an estimate. An edge that ends at a corner still counts as having room, though that corner touches it.'; ...
    closingLine}, 1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_roomToGrow', StartPanel=startPanel);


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
% Draws one stage (1 the goal, 2 the edge through the gap, 3 its room to
% the left, 4 to the right, 5 every edge, by whether it has room).
stepLines = {};
pointsWithData = sceneData.PointsWithData;
startXY = pointsWithData(end-1,1:2);
finishXY = pointsWithData(end,1:2);
fcn_INTERNAL_setAxes(demoAxes, [-3 7 -4.5 3.5]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes, [0.6 0.7 0.9], 'Obstacles');

% The bands of free room beside the edge (it runs along x, so its left is
% up and its right is down)
if 3 == stage || 4 == stage
    patch(demoAxes, [startXY(1) finishXY(1) finishXY(1) startXY(1)], startXY(2) + [0 0 1 1]*sceneData.RoomLeft, [0.6 0.9 0.6], ...
        'FaceAlpha', 0.5, 'EdgeColor', 'none', 'DisplayName', sprintf('Room to the left, %.2f', sceneData.RoomLeft));
end
if 4 == stage
    patch(demoAxes, [startXY(1) finishXY(1) finishXY(1) startXY(1)], startXY(2) - [0 0 1 1]*sceneData.RoomRight, [1 0.85 0.4], ...
        'FaceAlpha', 0.5, 'EdgeColor', 'none', 'DisplayName', sprintf('Room to the right, %.2f', sceneData.RoomRight));
end
if stage >= 2 && stage <= 4
    plot(demoAxes, [startXY(1) finishXY(1)], [startXY(2) finishXY(2)], '-', 'Color', [0 0.3 0.9], 'LineWidth', 2.5, ...
        'DisplayName', 'The edge');
    plot(demoAxes, finishXY(1)-0.4, finishXY(2), '>', 'Color', [0 0.3 0.9], 'MarkerFaceColor', [0 0.3 0.9], 'HandleVisibility', 'off');
end
if 5 == stage
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.HasNone, pointsWithData, '-', 'Color', [0.85 0.1 0.1], 'LineWidth', 2.5, ...
        'DisplayName', 'No room on one side');
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.HasLittle, pointsWithData, '--', 'Color', [0.9 0.55 0], 'LineWidth', 1.5, ...
        'DisplayName', 'Less room than the gap');
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.HasMuch, pointsWithData, '-', 'Color', [0 0.6 0], 'LineWidth', 1.5, ...
        'DisplayName', 'At least as much room');
end
fcn_INTERNAL_drawEnds(demoAxes, startXY, finishXY);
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
