%% script_demo_VGraph_concaveObstacle
% Demo: the difference between convex mode (the default) and concave
% mode, on an obstacle with a notch.
%
% How to run: first run script_demo_VGraph from the repo root (it installs
% the libraries and puts this repo's folders on the path), then either
% choose this demo from its menu, or type:
%       script_demo_VGraph_concaveObstacle
% To open it at a chosen panel (as its explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_VGraph_concaveObstacle
%
% It shows its work as panels in one figure, played by
% fcn_VGraph_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% Explained in: Documents/Documentation_VGraph_DemoExplanation_concaveObstacle.md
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
goalText = sprintf('%s: use concave mode for an obstacle with a notch', demoLabel);
if exist('demoStartPanel','var')
    startPanel = demoStartPanel;
    clear demoStartPanel
else
    startPanel = 1;
end

%% The work: every result the panels show, computed first
% The map: one obstacle shaped like a U, so its notch is free space
clear polytopes
polytopes(1).vertices = [0 0; 6 0; 6 4; 4.5 4.5; 4 1.5; 2 1.5; 1.5 4.5; 0 4; 0 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes, 1);
startXY  = [3 3];
finishXY = [3 6];
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
numPoints = size(pointsWithData,1);

% The input this demo shows: isConcave
isConcave = 0;
vGraphConvex  = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
isConcave = 1;
vGraphConcave = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% The edges only concave mode finds
isFree = vGraphConcave==1 & vGraphConvex~=1;
numFree = nnz(triu(isFree,1));

% Lines from corner to corner inside the obstacle cross no side either. The
% graph function above leaves them out. The function for a single point
% does not: it reports them as clear.
isInside = false(numPoints);
for ith_point = 1:numPoints
    clear_pts = fcn_VGraph_clearAndBlockedPoints(polytopes, pointsWithData(ith_point,:), pointsWithData, (isConcave), (-1));
    isInside(ith_point, clear_pts(:,3)) = true;
end
isInside = isInside & vGraphConcave~=1;
numInside = nnz(triu(isInside,1));

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.PointsWithData = pointsWithData;
sceneData.VGraphConvex = vGraphConvex;
sceneData.IsFree = isFree;
sceneData.IsInside = isInside;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
closingLine = ['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.'];
panels = [ ...
    fcn_INTERNAL_makePanel({'Panel 1 (goal): see what the input isConcave changes for an obstacle with a notch'}, ...
    1, secondsPerStep, drawStage(1)); ...
    fcn_INTERNAL_makePanel({'Panel 2 (setup): one U-shaped obstacle. The start is in its notch, which is free space.'}, ...
    1, secondsPerStep, drawStage(2)); ...
    fcn_INTERNAL_makePanel({'Panel 3: convex mode (the default). Two corners of one obstacle see each other only if they are neighbors.'; ...
    'So no line crosses the notch from corner to corner.'}, 1, 2*secondsPerStep, drawStage(3)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 4: concave mode adds the free lines across the notch: %.0f of them', numFree)}, ...
    1, 2*secondsPerStep, drawStage(4)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 5: these %.0f lines inside the obstacle cross no side either. The graph function leaves them out.', numInside); ...
    'The function for a single point, fcn_VGraph_clearAndBlockedPoints, does not: in concave mode it calls them clear.'}, ...
    1, 2*secondsPerStep, drawStage(5)); ...
    fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): with isConcave = 1, the graph gains the %.0f lines across the notch.', numFree); ...
    'Notice: convex mode is the careful choice. It can miss a free line, but it never adds one through an obstacle.'; ...
    closingLine}, 1, secondsPerStep, drawStage(4))];

%% Play the panels
fcn_VGraph_demoPanels(panels, Goal=goalText, FigureTag='script_demo_VGraph_concaveObstacle', StartPanel=startPanel);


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
% Draws the scene up to a stage (1 the goal, 2 the points, 3 convex mode's
% graph, 4 the free lines concave mode adds, 5 the lines inside the
% obstacle, which the graph leaves out).
stepLines = {};
pointsWithData = sceneData.PointsWithData;
fcn_INTERNAL_setAxes(demoAxes, [-1.5 7.5 -1 7]);
fcn_INTERNAL_drawObstacles(demoAxes, sceneData.Polytopes, [0.6 0.7 0.9], 'The obstacle');
if stage >= 3
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.VGraphConvex, pointsWithData, '-', 'Color', [0 0.6 0], 'LineWidth', 2, ...
        'DisplayName', 'Convex mode');
end
if stage >= 4
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.IsFree, pointsWithData, '-', 'Color', [0 0.3 0.9], 'LineWidth', 2, ...
        'DisplayName', 'Added by concave mode');
end
if stage >= 5
    fcn_INTERNAL_drawEdges(demoAxes, sceneData.IsInside, pointsWithData, '--', 'Color', [0.85 0.33 0.1], 'LineWidth', 2, ...
        'DisplayName', 'Inside the obstacle: left out');
end
if stage >= 2
    fcn_INTERNAL_labelCorners(demoAxes, pointsWithData, 'k');
    fcn_INTERNAL_drawEnds(demoAxes, pointsWithData(end-1,1:2), pointsWithData(end,1:2));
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
