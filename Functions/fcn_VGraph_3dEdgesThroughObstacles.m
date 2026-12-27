function isThrough = fcn_VGraph_3dEdgesThroughObstacles(edgeStarts, edgeEnds, allSurfels, timeSpacePolytopes, options)
% fcn_VGraph_3dEdgesThroughObstacles
%
% Finds the straight edges that have a part inside an obstacle. Edges and
% obstacles are in three dimensions: x, y and time (t). A moving obstacle is
% then a solid that stands still. Touching an obstacle is allowed: at a
% corner, or along a wall. An edge that lies in the floor or ceiling of an
% obstacle (the obstacle at its first or last time) counts as through.
%
% How: an edge can go in or out of an obstacle only where it meets the
% obstacle's surface. So each edge is cut at every place where it meets a
% surface, and the middle of each piece tells whether that piece is inside.
%
% FORMAT:
%
%    isThrough = fcn_VGraph_3dEdgesThroughObstacles(...
%        edgeStarts, edgeEnds, allSurfels, timeSpacePolytopes, ...
%        (MeetOnlyAt=allowedPoints), (FigNum=figNum))
%
% INPUTS:
%
%    edgeStarts: Nx3 matrix, the start (x,y,t) of each edge
%
%    edgeEnds: Nx3 matrix, the end (x,y,t) of each edge
%
%    allSurfels: Mx9 matrix, the triangles ("surfels") of all obstacle
%       surfaces, one per row: x1 y1 t1 x2 y2 t2 x3 y3 t3. Give every wall.
%       Floors and ceilings (the obstacle at its first and at its last time)
%       may be left out. Empty if there is no obstacle
%
%    timeSpacePolytopes: a structure array of the obstacles, with the field
%       vertices, one row per corner and time: x, y, t, corner number. The
%       corners are numbered in order around the obstacle, and each corner is
%       listed once at every time of its obstacle. Between two of these times
%       a corner moves in a straight line. Empty if there is no obstacle
%
%    (optional inputs, Name=Value)
%
%    MeetOnlyAt: Px3 matrix of points (x,y,t). If given, an edge that meets a
%       surface anywhere but at one of these points counts as through as well.
%       The visibility graphs use this, with all points of the map. An edge
%       that only grazes a surface elsewhere can come out either way, by
%       rounding; an edge that goes inside is always found
%
%    FigNum: a figure number to plot the edges: green is free, red goes
%       through. If empty (default), no figure. If -1, no figure and no input
%       checks, for speed
%
% OUTPUTS:
%
%    isThrough: Nx1 logical, true for each edge with a part inside an obstacle
%
% NOTES:
%
%    - Without MeetOnlyAt, the answer does not depend on the unit of x, y and t.
%    - An obstacle that turns or changes shape has bent walls. The two
%      triangles per wall are then only close to the wall, and so is the answer.
%
% DEPENDENCIES:
%
%    TriangleRayIntersection (in Functions/TriangleRayIntersection, with its
%    own license)
%
% EXAMPLES:
%
% See the script: script_test_fcn_VGraph_3dEdgesThroughObstacles
% for a full test suite, and script_demo_VGraph_movingObstacle for a demo.
%
% This function was written on 2026_12_23 by S. Brennan
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% As: fcn_Visibility_3dEdgesThroughObstacles, in the BoundedAStar repo
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of function
%
% As: fcn_VGraph_3dEdgesThroughObstacles
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from the BoundedAStar repo
% - Fixed bug: on maps with small numbers, surfaces were missed, and edges
%   % through an obstacle were called free
% - Fixed bug: an edge that leaves through a floor or ceiling was called free
%   % if the surfels hold the walls only
% - Added the option MeetOnlyAt, so that both visibility graphs use one check
% - Checks that every corner is listed once at every time

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (add items here)

arguments
    edgeStarts
    edgeEnds
    allSurfels
    timeSpacePolytopes
    options.MeetOnlyAt = []
    options.FigNum = []
end

%% Debugging and Input checks
figNum = options.FigNum;
meetOnlyAt = options.MeetOnlyAt;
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
    if ~isnumeric(edgeStarts) || ~ismatrix(edgeStarts) || size(edgeStarts,2)~=3 || ~all(isfinite(edgeStarts),'all')
        error('VGraph:Visibility3dEdgesThroughObstacles:badEdgeStarts','edgeStarts must be an N x 3 matrix of finite numbers.');
    end
    if ~isnumeric(edgeEnds) || ~isequal(size(edgeEnds),size(edgeStarts)) || ~all(isfinite(edgeEnds),'all')
        error('VGraph:Visibility3dEdgesThroughObstacles:badEdgeEnds','edgeEnds must be a matrix of finite numbers, of the same size as edgeStarts.');
    end
    if ~isnumeric(allSurfels) || ~(isempty(allSurfels) || (ismatrix(allSurfels) && size(allSurfels,2)==9)) || ~all(isfinite(allSurfels),'all')
        error('VGraph:Visibility3dEdgesThroughObstacles:badAllSurfels','allSurfels must be an M x 9 matrix of finite numbers, or empty.');
    end
    if ~isnumeric(meetOnlyAt) || ~(isempty(meetOnlyAt) || (ismatrix(meetOnlyAt) && size(meetOnlyAt,2)==3)) || ~all(isfinite(meetOnlyAt),'all')
        error('VGraph:Visibility3dEdgesThroughObstacles:badMeetOnlyAt','MeetOnlyAt must be a P x 3 matrix of finite numbers, or empty.');
    end
    if ~isempty(timeSpacePolytopes) || isstruct(timeSpacePolytopes)
        fcn_INTERNAL_checkPolytopes(timeSpacePolytopes);
    end
end
% Checked in fast mode too, because the result would not be safe
if isempty(timeSpacePolytopes) && ~isempty(allSurfels)
    error('VGraph:Visibility3dEdgesThroughObstacles:noTimeSpacePolytopes', ...
        'allSurfels has obstacles, but timeSpacePolytopes is empty. Without it, edges through the inside of an obstacle cannot be found.');
end

flag_do_plots = ~flag_max_speed && ~isempty(figNum);

%% Main code
if isempty(allSurfels)
    allSurfels = zeros(0,9);
end
Nedges   = size(edgeStarts,1);
Nsurfels = size(allSurfels,1);
isThrough = false(Nedges,1);
directions = edgeEnds - edgeStarts;

% Rounding errors grow with the size of the coordinates, so the tolerances do
% too. Two places closer than this count as one
largestNumber = max([realmin; abs(edgeStarts(:)); abs(edgeEnds(:)); abs(allSurfels(:)); abs(meetOnlyAt(:))]);
tolerance = 1e-8*largestNumber;
placeTolerance = 1e-9*largestNumber;

% When does each obstacle begin and end? An edge can go in or out there, too
timeLimits = zeros(1,0);
for ith_poly = 1:length(timeSpacePolytopes)
    times = timeSpacePolytopes(ith_poly).vertices(:,3);
    timeLimits = [timeLimits, min(times), max(times)]; %#ok<AGROW>
end
timeLimits = unique(timeLimits);

% Work on blocks of edges, so that the memory stays small on large maps
edgesPerBlock = max(1,floor(1e6/max(1,Nsurfels)));
for firstEdge = 1:edgesPerBlock:Nedges
    block = (firstEdge:min(firstEdge+edgesPerBlock-1,Nedges))';
    Nblock = length(block);

    % Every edge of this block with every triangle
    edgeOfPair   = repelem((1:Nblock)',Nsurfels,1);
    surfelOfPair = repmat((1:Nsurfels)',Nblock,1);
    starts  = edgeStarts(block(edgeOfPair),:);
    along   = directions(block(edgeOfPair),:);
    surfels = allSurfels(surfelOfPair,:);

    % If asked for: which edges meet a surface away from the allowed points?
    isOut = false(Nblock,1);
    if ~isempty(meetOnlyAt)
        [hits, ~, places] = fcn_INTERNAL_meetSurfels(starts, along, surfels, 'normal');
        edgesThatMeet = edgeOfPair(hits);
        isOut(edgesThatMeet(~fcn_INTERNAL_isAtPoint(places(hits,:), meetOnlyAt, placeTolerance))) = true;
        isThrough(block(isOut)) = true;

        % The other edges can still be inside
        isLeft = ~isOut(edgeOfPair);
        edgeOfPair = edgeOfPair(isLeft);
        starts  = starts(isLeft,:);
        along   = along(isLeft,:);
        surfels = surfels(isLeft,:);
    end

    % Where does each edge meet each triangle, and each first or last time of
    % an obstacle? As a portion of the edge, 0 to 1
    [hits, portions] = fcn_INTERNAL_meetSurfels(starts, along, surfels, 'inclusive');
    timePortions = (timeLimits - edgeStarts(block,3))./directions(block,3);
    [edgeAtLimit, limitIndex] = find(timePortions>0 & timePortions<1 & ~isOut);
    portionsAtLimit = timePortions(sub2ind(size(timePortions),edgeAtLimit(:),limitIndex(:)));

    % Cut each edge there, and at both ends; cuts are sorted by edge, then portion
    edgesLeft = find(~isOut);
    cuts = [edgeOfPair(hits), min(max(portions(hits),0),1)
        edgeAtLimit(:), portionsAtLimit(:)
        edgesLeft, zeros(length(edgesLeft),1)
        edgesLeft, ones(length(edgesLeft),1)];
    cuts = sortrows(cuts);

    % A piece lies between two cuts of the same edge. A piece shorter than the
    % tolerance is the same cut twice, but for rounding
    isPiece = cuts(1:end-1,1)==cuts(2:end,1);
    pieceEdge   = cuts([isPiece; false],1);
    pieceFrom   = cuts([isPiece; false],2);
    pieceTo     = cuts([false; isPiece],2);
    pieceLength = (pieceTo-pieceFrom).*vecnorm(directions(block(pieceEdge),:),2,2);
    isLong = pieceLength>tolerance;
    pieceEdge = pieceEdge(isLong);
    middles = edgeStarts(block(pieceEdge),:) + (pieceFrom(isLong)+pieceTo(isLong))/2.*directions(block(pieceEdge),:);

    isInside = fcn_INTERNAL_pointsInside(middles, timeSpacePolytopes, tolerance);
    isThrough(block(pieceEdge(isInside))) = true;
end

%% Plot the results (for debugging)?
if flag_do_plots
    figureHandle = figure(figNum);
    axesHandle = gca(figureHandle);
    hold(axesHandle,'on');
    grid(axesHandle,'on');
    if Nsurfels>0
        patch(axesHandle, 'XData',allSurfels(:,[1 4 7])', 'YData',allSurfels(:,[2 5 8])', 'ZData',allSurfels(:,[3 6 9])', ...
            'FaceColor',[0.7 0.7 1], 'FaceAlpha',0.3, 'EdgeColor',[0.6 0.6 0.8], 'DisplayName','Obstacles over time');
    end
    edgeGroups = {~isThrough, [0 0.6 0], 'Free'; isThrough, [0.85 0.1 0.1], 'Through an obstacle'};
    for ith_group = 1:size(edgeGroups,1)
        inGroup = edgeGroups{ith_group,1};
        gaps = nan(nnz(inGroup),1); % a gap after each edge keeps them apart
        xData = [edgeStarts(inGroup,1) edgeEnds(inGroup,1) gaps]';
        yData = [edgeStarts(inGroup,2) edgeEnds(inGroup,2) gaps]';
        tData = [edgeStarts(inGroup,3) edgeEnds(inGroup,3) gaps]';
        plot3(axesHandle, xData(:), yData(:), tData(:), '-', 'Color',edgeGroups{ith_group,2}, 'LineWidth',2, 'DisplayName',edgeGroups{ith_group,3});
    end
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

%% fcn_INTERNAL_checkPolytopes
function fcn_INTERNAL_checkPolytopes(timeSpacePolytopes)
% Stops with an error unless each obstacle lists every corner once at every time
if ~isstruct(timeSpacePolytopes) || ~isfield(timeSpacePolytopes,'vertices')
    error('VGraph:Visibility3dEdgesThroughObstacles:badTimeSpacePolytopes','timeSpacePolytopes must be a structure array with the field vertices, or empty.');
end
for ith_poly = 1:length(timeSpacePolytopes)
    vertices = timeSpacePolytopes(ith_poly).vertices;
    isRight = isnumeric(vertices) && ismatrix(vertices) && size(vertices,2)==4 && ~isempty(vertices) && all(isfinite(vertices),'all');
    if isRight
        times = unique(vertices(:,3));
        corners = unique(vertices(:,4));
        isRight = size(vertices,1)==length(times)*length(corners) && size(unique(vertices(:,3:4),'rows'),1)==size(vertices,1);
    end
    if ~isRight
        error('VGraph:Visibility3dEdgesThroughObstacles:badTimeSpacePolytopes', ...
            'Obstacle %.0f of timeSpacePolytopes must have vertices with 4 columns (x, y, t, corner number), and list each corner once at each of its times.', ith_poly);
    end
end
end % Ends fcn_INTERNAL_checkPolytopes

%% fcn_INTERNAL_meetSurfels
function [hits, portions, places] = fcn_INTERNAL_meetSurfels(starts, along, surfels, border)
% Where does the edge of each row meet the triangle of the same row?
% TriangleRayIntersection takes an edge as parallel to a triangle, and never
% meeting it, when a volume made of both is below 1e-5. That volume depends on
% the unit of length. So small pairs are made larger first. The factor is a
% power of 2, which changes no digit of the other results.
volumeAtMost = vecnorm(cross(surfels(:,4:6)-surfels(:,1:3), surfels(:,7:9)-surfels(:,1:3), 2),2,2).*vecnorm(along,2,2);
factor = 2.^ceil(log2(100./volumeAtMost)/3);
factor(~isfinite(factor)) = 1; % an edge or a triangle without any size
factor = max(factor,1);
[hits, portions, ~, ~, places] = TriangleRayIntersection(factor.*starts, factor.*along, ...
    factor.*surfels(:,1:3), factor.*surfels(:,4:6), factor.*surfels(:,7:9), 'lineType','segment','border',border);
places = places./factor;
end % Ends fcn_INTERNAL_meetSurfels

%% fcn_INTERNAL_isAtPoint
function isAtPoint = fcn_INTERNAL_isAtPoint(places, points, tolerance)
% True for each place that is at one of the points, to within the tolerance
Nplaces = size(places,1);
isAtPoint = false(Nplaces,1);
placesPerBlock = max(1,floor(1e6/size(points,1)));
for firstPlace = 1:placesPerBlock:Nplaces
    block = firstPlace:min(firstPlace+placesPerBlock-1,Nplaces);
    distances = abs(places(block,1)-points(:,1)') + abs(places(block,2)-points(:,2)') + abs(places(block,3)-points(:,3)');
    isAtPoint(block) = any(distances<tolerance,2);
end
end % Ends fcn_INTERNAL_isAtPoint

%% fcn_INTERNAL_pointsInside
function isInside = fcn_INTERNAL_pointsInside(points, timeSpacePolytopes, tolerance)
% True for each point (x,y,t) that is inside an obstacle at its own time, by
% more than the tolerance
isInside = false(size(points,1),1);
for ith_poly = 1:length(timeSpacePolytopes)
    vertices = sortrows(timeSpacePolytopes(ith_poly).vertices,[4 3]); % by corner, then time
    times = unique(vertices(:,3));
    Ntimes = length(times);
    if Ntimes<2, continue, end % an obstacle that lasts no time has no inside
    xOfCorners = reshape(vertices(:,1),Ntimes,[]); % one column per corner
    yOfCorners = reshape(vertices(:,2),Ntimes,[]);

    here = find(points(:,3)>=times(1) & points(:,3)<=times(end));
    if isempty(here), continue, end
    x = points(here,1);
    y = points(here,2);

    % Where the corners are at the time of each point: one row per point
    cornersX = reshape(interp1(times,xOfCorners,points(here,3)),length(here),[]);
    cornersY = reshape(interp1(times,yOfCorners,points(here,3)),length(here),[]);

    % Count how many sides a line to the right of the point crosses: an odd
    % number means inside. Also find the distance to the nearest side
    isOdd = false(length(here),1);
    nearestSquared = inf(length(here),1);
    Ncorners = size(cornersX,2);
    for ith_side = 1:Ncorners
        jth_side = mod(ith_side,Ncorners)+1;
        x1 = cornersX(:,ith_side); y1 = cornersY(:,ith_side);
        x2 = cornersX(:,jth_side); y2 = cornersY(:,jth_side);
        crosses = (y1>y) ~= (y2>y);
        xThere = x1 + (y-y1)./(y2-y1).*(x2-x1);
        isOdd = xor(isOdd, crosses & x<xThere);

        sideSquared = max((x2-x1).^2 + (y2-y1).^2, realmin);
        portion = min(max(((x-x1).*(x2-x1) + (y-y1).*(y2-y1))./sideSquared,0),1);
        nearestSquared = min(nearestSquared, (x-x1-portion.*(x2-x1)).^2 + (y-y1-portion.*(y2-y1)).^2);
    end
    isInside(here) = isInside(here) | (isOdd & nearestSquared>tolerance^2);
end
end % Ends fcn_INTERNAL_pointsInside
