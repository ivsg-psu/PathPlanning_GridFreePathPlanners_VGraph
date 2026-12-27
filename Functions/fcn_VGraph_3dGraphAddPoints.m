function newVGraph = fcn_VGraph_3dGraphAddPoints(verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, newPoints, oldVGraph, options)
% fcn_VGraph_3dGraphAddPoints
%
% Adds points to a visibility graph with moving obstacles, as made by
% fcn_VGraph_3dGraphGlobal, without computing the whole graph again: only the
% edges to and from the new points are checked. The result is the same as that
% of fcn_VGraph_3dGraphGlobal with the new points as its last finish points.
%
% FORMAT:
%
%    newVGraph = fcn_VGraph_3dGraphAddPoints(...
%        verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, ...
%        newPoints, oldVGraph, (FigNum=figNum))
%
% INPUTS:
%
%    verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes: the six
%       inputs that fcn_VGraph_3dGraphGlobal made the graph from, in the same
%       order. See its help for each
%
%    newPoints: the points to add (x,y,t), one per row
%
%    oldVGraph: the visibility graph so far, an NxN matrix, where N is the
%       number of points in verts, start and finish together
%
%    (optional inputs, Name=Value)
%
%    FigNum: a figure number to plot the graph before and after. If empty
%       (default), no figure. If -1, no figure and no input checks, for speed
%
% OUTPUTS:
%
%    newVGraph: the visibility graph with the new points, whose rows and
%       columns come last, in the order of newPoints. A 1 is in position i,j if
%       point j is visible from point i, 0 otherwise
%
% DEPENDENCIES:
%
%    fcn_VGraph_3dEdgesThroughObstacles
%
% EXAMPLES:
%
% See the script: script_test_fcn_VGraph_3dGraphAddPoints
% for a full test suite, and script_demo_VGraph_movingObstacle for a demo.
%
% This function was written on summer 2023 by Steve Harnett
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% As: fcn_visibility_graph_add_points, then fcn_Visibility_3dGraphAddPoints, in
% the BoundedAStar repo
%
% 2023, summer by Steve Harnett
% - First write of function
%
% 2025_07_17 by K. Hayes, kxh1031@psu.edu
% - Copied to new function from fcn_visibility_graph_add_points to follow
%   % library convention
%
% 2025_07_31 by K. Hayes, kxh1031@psu.edu
% - Updated function formatting and header
% - Added input and debug capabilities
%
% 2025_08_05 by K. Hayes, kxh1031@psu.edu
% - Moved plotting into function debug section
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed bugs: some free edges were blocked by rounding, and edges through
%   % the inside of an obstacle were kept
%
% As: fcn_VGraph_3dGraphAddPoints
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from the BoundedAStar repo
% - timeSpacePolytopes is a required input, since the graph was not safe
%   % without it. The first six inputs are now those of
%   % fcn_VGraph_3dGraphGlobal, in the same order. The figure number is given
%   % as FigNum=figNum
% - Fixed bug: adding only one point stopped with an error
% - Fixed bug: on maps with small numbers, edges through an obstacle were in
%   % the graph (see fcn_VGraph_3dEdgesThroughObstacles)
% - Fixed bug: an empty speed limit stopped with an error

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (add items here)

arguments
    verts
    start
    finish
    allSurfels
    speedLimit
    timeSpacePolytopes
    newPoints
    oldVGraph
    options.FigNum = []
end

%% Debugging and Input checks
figNum = options.FigNum;
flag_max_speed = isequal(figNum,-1);
flag_do_debug = 0;
flag_check_inputs = ~flag_max_speed;
if ~flag_max_speed
    MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS");
    MATLABFLAG_VGRAPH_FLAG_DO_DEBUG = getenv("MATLABFLAG_VGRAPH_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_VGRAPH_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_VGRAPH_FLAG_DO_DEBUG);
        flag_check_inputs = str2double(MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS);
    end
end
if flag_do_debug
    st = dbstack;
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

%% check input arguments?
% Error IDs cannot have a part that starts with a digit, so this one is named
% Visibility3d..., not 3d...
if flag_check_inputs
    isPointList = @(points) isnumeric(points) && (isempty(points) || (ismatrix(points) && size(points,2)==3)) && all(isfinite(points),'all');
    if ~isPointList(verts)
        error('VGraph:Visibility3dGraphAddPoints:badVerts','verts must be a V x 3 matrix of finite numbers, or empty.');
    end
    if ~isPointList(start)
        error('VGraph:Visibility3dGraphAddPoints:badStart','start must have 3 columns of finite numbers, or be empty.');
    end
    if ~isPointList(finish)
        error('VGraph:Visibility3dGraphAddPoints:badFinish','finish must have 3 columns of finite numbers, or be empty.');
    end
    if ~isnumeric(speedLimit) || ~(isempty(speedLimit) || (isscalar(speedLimit) && speedLimit>0))
        error('VGraph:Visibility3dGraphAddPoints:badSpeedLimit','speedLimit must be one number above 0, or empty for no limit.');
    end
    if ~isPointList(newPoints)
        error('VGraph:Visibility3dGraphAddPoints:badNewPoints','newPoints must have 3 columns of finite numbers, or be empty.');
    end
    numOldPoints = size(verts,1) + size(start,1) + size(finish,1);
    if ~(isnumeric(oldVGraph) || islogical(oldVGraph)) || ~isequal(size(oldVGraph),numOldPoints*[1 1]) || any(isnan(oldVGraph),'all')
        error('VGraph:Visibility3dGraphAddPoints:badOldVGraph', ...
            'oldVGraph must be an N x N matrix without NaN, with N the number of points in verts, start and finish together.');
    end
end

flag_do_plots = ~flag_max_speed && ~isempty(figNum);

%% Main code
oldPoints = [reshape(verts,[],3); reshape(start,[],3); reshape(finish,[],3)];
allPoints = [oldPoints; reshape(newPoints,[],3)];
numOld = size(oldPoints,1);
numAll = size(allPoints,1);

% Which edges keep the speed limit? Of the others, none is in the graph
canTravel = fcn_INTERNAL_keepsSpeedLimit(allPoints, speedLimit);

% Check each pair with a new point once, if at least one direction is left. In
% fast mode this skips the checks of the obstacles, too
isNewPair = triu(true(numAll),1);
isNewPair(:,1:numOld) = false; % the second point of each pair is a new one
[fromID, toID] = find(isNewPair & (canTravel | canTravel'));
obstacleFigNum = [];
if ~flag_check_inputs
    obstacleFigNum = -1;
end
isBlocked = fcn_VGraph_3dEdgesThroughObstacles(allPoints(fromID,:), allPoints(toID,:), allSurfels, timeSpacePolytopes, ...
    MeetOnlyAt=allPoints, FigNum=obstacleFigNum);

newVGraph = ones(numAll);
newVGraph(1:numOld,1:numOld) = oldVGraph;
newVGraph(sub2ind(size(newVGraph), fromID(isBlocked), toID(isBlocked))) = 0;
newVGraph(sub2ind(size(newVGraph), toID(isBlocked), fromID(isBlocked))) = 0;
newVGraph(~canTravel) = 0;

%% Plot the results (for debugging)?
if flag_do_plots
    figureHandle = figure(figNum);
    isNewEdge = newVGraph==1 & ~eye(numAll);
    isNewEdge(1:numOld,1:numOld) = false;
    isOldEdge = newVGraph==1 & ~eye(numAll) & ~isNewEdge;
    titles = {'Before', 'After'};
    for ith_plot = 1:2
        axesHandle = subplot(1,2,ith_plot,'Parent',figureHandle);
        hold(axesHandle,'on');
        grid(axesHandle,'on');
        if ~isempty(allSurfels)
            patch(axesHandle, 'XData',allSurfels(:,[1 4 7])', 'YData',allSurfels(:,[2 5 8])', 'ZData',allSurfels(:,[3 6 9])', ...
                'FaceColor',[0.7 0.7 1], 'FaceAlpha',0.3, 'EdgeColor',[0.6 0.6 0.8], 'DisplayName','Obstacles over time');
        end
        fcn_INTERNAL_plotEdges(axesHandle, isOldEdge, allPoints, [0 0.6 0], 'Visibility graph');
        if 2==ith_plot
            fcn_INTERNAL_plotEdges(axesHandle, isNewEdge, allPoints, [0.85 0.33 0.1], 'New edges');
            plot3(axesHandle, allPoints(numOld+1:end,1), allPoints(numOld+1:end,2), allPoints(numOld+1:end,3), 'k.', 'MarkerSize',20, 'DisplayName','New points');
        end
        xlabel(axesHandle,'x');
        ylabel(axesHandle,'y');
        zlabel(axesHandle,'t');
        title(axesHandle,titles{ith_plot});
        legend(axesHandle,'Location','southoutside');
        view(axesHandle,3);
        bothAxes(ith_plot) = axesHandle; %#ok<AGROW>
    end
    % The same limits in both, so that they can be compared
    xlim(bothAxes(1),xlim(bothAxes(2)));
    ylim(bothAxes(1),ylim(bothAxes(2)));
    zlim(bothAxes(1),zlim(bothAxes(2)));
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow

%% fcn_INTERNAL_keepsSpeedLimit
function canTravel = fcn_INTERNAL_keepsSpeedLimit(allPoints, speedLimit)
% NxN logical: true at i,j if going from point i to point j needs less than the
% speed limit, forward in time. fcn_VGraph_3dGraphGlobal has the same function
if isempty(speedLimit)
    canTravel = true(size(allPoints,1));
    return
end
timeBetween = allPoints(:,3)' - allPoints(:,3); % row i, column j: from i to j
distanceBetween = ((allPoints(:,1)-allPoints(:,1)').^2 + (allPoints(:,2)-allPoints(:,2)').^2).^0.5;
timePerDistance = timeBetween./distanceBetween; % not a number for a point and itself: that is no travel
canTravel = ~(timePerDistance <= 1/speedLimit);
end % Ends fcn_INTERNAL_keepsSpeedLimit

%% fcn_INTERNAL_plotEdges
function fcn_INTERNAL_plotEdges(axesHandle, isEdge, allPoints, lineColor, displayName)
% Draws the edges marked in isEdge as one line, with a gap after each edge
[fromID, toID] = find(isEdge);
gaps = nan(length(fromID),1);
xData = [allPoints(fromID,1) allPoints(toID,1) gaps]';
yData = [allPoints(fromID,2) allPoints(toID,2) gaps]';
tData = [allPoints(fromID,3) allPoints(toID,3) gaps]';
plot3(axesHandle, xData(:), yData(:), tData(:), '-', 'Color',lineColor, 'DisplayName',displayName);
end % Ends fcn_INTERNAL_plotEdges
