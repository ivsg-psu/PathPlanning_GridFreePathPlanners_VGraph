function vGraph = fcn_VGraph_3dGraphGlobal(verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, options)
% fcn_VGraph_3dGraphGlobal
%
% Makes the visibility graph of a map with moving obstacles. Time (t) is the
% third dimension, so a moving obstacle is a solid that stands still. One point
% is visible from another if a straight line joins them that goes through no
% obstacle, does not go back in time, and is slower than the speed limit.
%
% Without a speed limit, the third dimension can be anything, such as height
% (z): then only the obstacles block a line.
%
% FORMAT:
%
%    vGraph = fcn_VGraph_3dGraphGlobal(...
%        verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, ...
%        (FigNum=figNum))
%
% INPUTS:
%
%    verts: Vx3 matrix, the corners of all obstacles (x,y,t), at each time that
%       a path may use them. Empty if there is no obstacle
%
%    start: the start points (x,y,t), one per row, often only one. Can be empty
%
%    finish: the finish points (x,y,t), one per row. A finish that can be
%       reached at several times has one row for each. Can be empty
%
%    allSurfels: Mx9 matrix, the triangles ("surfels") of all obstacle
%       surfaces, one per row: x1 y1 t1 x2 y2 t2 x3 y3 t3. Give every wall.
%       Floors and ceilings may be left out. Empty if there is no obstacle
%
%    speedLimit: the speed limit, in the units of the map: distance in x and y
%       divided by t. A line that needs this speed or more is not in the graph.
%       Inf means any speed, but only forward in time. Empty ([]) means no
%       limit at all, also not on the direction
%
%    timeSpacePolytopes: a structure array of the obstacles, with the field
%       vertices, one row per corner and time: x, y, t, corner number. The
%       corners are numbered in order around the obstacle, and each corner is
%       listed once at every time of its obstacle. Between two of these times
%       a corner moves in a straight line. Empty if there is no obstacle; if
%       allSurfels has obstacles, this input cannot be empty, since edges
%       through the inside of an obstacle would be missed
%
%    (optional inputs, Name=Value)
%
%    FigNum: a figure number to plot the obstacles and the graph. If empty
%       (default), no figure. If -1, no figure and no input checks, for speed
%
% OUTPUTS:
%
%    vGraph: the visibility graph, an NxN matrix, where N is the number of all
%       points: first verts, then start, then finish. A 1 is in position i,j if
%       point j is visible from point i, 0 otherwise. The diagonal is 1. With a
%       speed limit the graph has a direction: from i to j, but not back
%
% NOTES:
%
%    - A line may touch an obstacle at a point of the map, or run along a wall.
%      A line that only grazes an obstacle at another place, such as the edge
%      between two walls, can be in the graph or not, by rounding. The same
%      holds for a line that needs exactly the speed limit.
%
% DEPENDENCIES:
%
%    fcn_VGraph_3dEdgesThroughObstacles
%
% EXAMPLES:
%
% See the script: script_test_fcn_VGraph_3dGraphGlobal
% for a full test suite, and script_demo_VGraph_movingObstacle for a demo.
%
% This function was written on summer 2023 by Steve Harnett
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% As: fcn_visibility_graph_3d_global, then fcn_Visibility_3dGraphGlobal, in the
% BoundedAStar repo
%
% 2023, summer by Steve Harnett
% - First write of function
%
% 2025_07_17 by K. Hayes, kxh1031@psu.edu
% - Copied to new function from fcn_visibility_graph_3d_global to follow
%   % library convention
%
% 2025_07_31 by K. Hayes, kxh1031@psu.edu
% - Updated format and function header
% - Added input and debug capabilities
%
% 2025_08_04 by K. Hayes, kxh1031@psu.edu
% - Moved debug plotting into function
%
% 2025_11_05 by Sean Brennan, sbrennan@psu.edu
% - Updated variable naming for clarity
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed bugs: some free edges were blocked by rounding, and edges could
%   % enter an obstacle through a corner
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Progress windows show only for large graphs
%
% As: fcn_VGraph_3dGraphGlobal
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from the BoundedAStar repo
% - Removed the input dt, which was not used. The figure number is now given
%   % as FigNum=figNum
% - timeSpacePolytopes cannot be empty when there are obstacles: the graph was
%   % then not safe
% - Fixed bug: on maps with small numbers, edges through an obstacle were in
%   % the graph (see fcn_VGraph_3dEdgesThroughObstacles)
% - Fixed bug: an empty speed limit stopped with an error
% - Fixed bug: a map of one point stopped with an error
% - Only edges that keep the speed limit are checked against the obstacles, in
%   % blocks. There are no progress windows any more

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
        error('VGraph:Visibility3dGraphGlobal:badVerts','verts must be a V x 3 matrix of finite numbers, or empty.');
    end
    if ~isPointList(start)
        error('VGraph:Visibility3dGraphGlobal:badStart','start must have 3 columns of finite numbers, or be empty.');
    end
    if ~isPointList(finish)
        error('VGraph:Visibility3dGraphGlobal:badFinish','finish must have 3 columns of finite numbers, or be empty.');
    end
    if ~isnumeric(speedLimit) || ~(isempty(speedLimit) || (isscalar(speedLimit) && speedLimit>0))
        error('VGraph:Visibility3dGraphGlobal:badSpeedLimit','speedLimit must be one number above 0, or empty for no limit.');
    end
end

flag_do_plots = ~flag_max_speed && ~isempty(figNum);

%% Main code
allPoints = [reshape(verts,[],3); reshape(start,[],3); reshape(finish,[],3)];

% Which edges keep the speed limit? Of the others, none is in the graph
canTravel = fcn_INTERNAL_keepsSpeedLimit(allPoints, speedLimit);

% Check each pair of points once, if at least one direction is left. In fast
% mode this skips the checks of the obstacles, too
[fromID, toID] = find(triu(canTravel | canTravel', 1));
obstacleFigNum = [];
if ~flag_check_inputs
    obstacleFigNum = -1;
end
isBlocked = fcn_VGraph_3dEdgesThroughObstacles(allPoints(fromID,:), allPoints(toID,:), allSurfels, timeSpacePolytopes, ...
    MeetOnlyAt=allPoints, FigNum=obstacleFigNum);

vGraph = double(canTravel);
vGraph(sub2ind(size(vGraph), fromID(isBlocked), toID(isBlocked))) = 0;
vGraph(sub2ind(size(vGraph), toID(isBlocked), fromID(isBlocked))) = 0;

%% Plot the results (for debugging)?
if flag_do_plots
    figureHandle = figure(figNum);
    axesHandle = gca(figureHandle);
    hold(axesHandle,'on');
    grid(axesHandle,'on');
    if ~isempty(allSurfels)
        patch(axesHandle, 'XData',allSurfels(:,[1 4 7])', 'YData',allSurfels(:,[2 5 8])', 'ZData',allSurfels(:,[3 6 9])', ...
            'FaceColor',[0.7 0.7 1], 'FaceAlpha',0.3, 'EdgeColor',[0.6 0.6 0.8], 'DisplayName','Obstacles over time');
    end
    [fromID, toID] = find(vGraph & ~eye(size(vGraph)));
    gaps = nan(length(fromID),1); % a gap after each edge keeps them apart
    xData = [allPoints(fromID,1) allPoints(toID,1) gaps]';
    yData = [allPoints(fromID,2) allPoints(toID,2) gaps]';
    tData = [allPoints(fromID,3) allPoints(toID,3) gaps]';
    plot3(axesHandle, xData(:), yData(:), tData(:), '-', 'Color',[0 0.6 0], 'DisplayName','Visibility graph');
    xlabel(axesHandle,'x');
    ylabel(axesHandle,'y');
    zlabel(axesHandle,'t');
    legend(axesHandle,'Location','best');
    view(axesHandle,3);
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow

%% fcn_INTERNAL_keepsSpeedLimit
function canTravel = fcn_INTERNAL_keepsSpeedLimit(allPoints, speedLimit)
% NxN logical: true at i,j if going from point i to point j needs less than the
% speed limit, forward in time. fcn_VGraph_3dGraphAddPoints has the same function
if isempty(speedLimit)
    canTravel = true(size(allPoints,1));
    return
end
timeBetween = allPoints(:,3)' - allPoints(:,3); % row i, column j: from i to j
distanceBetween = ((allPoints(:,1)-allPoints(:,1)').^2 + (allPoints(:,2)-allPoints(:,2)').^2).^0.5;
timePerDistance = timeBetween./distanceBetween; % not a number for a point and itself: that is no travel
canTravel = ~(timePerDistance <= 1/speedLimit);
end % Ends fcn_INTERNAL_keepsSpeedLimit
