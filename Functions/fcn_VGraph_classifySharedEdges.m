function [newVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes, varargin)
% fcn_VGraph_classifySharedEdges
%
% Where two obstacles touch along a side, the visibility graph has an edge
% along that shared side, between the obstacles. This function finds these
% edges, and classifies them as traversable or not: an edge that is not
% traversable is taken out of the graph. One answer can be given for the whole
% map, or one for each pair of obstacles.
%
% FORMAT:
%
% [newVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(...
%     vGraph, pointsWithData, polytopes, (isTraversable), (figNum))
%
% INPUTS:
%
%     vGraph: the visibility graph as an nxn matrix, where n is the number of
%       rows of pointsWithData, as made by
%       fcn_VGraph_clearAndBlockedPointsGlobal. A 1 is in position i,j if
%       point j is visible from point i, 0 otherwise
%
%     pointsWithData: the nx5 table of all points, as made by
%       fcn_VGraph_polytopesGenerateAllPtsTable
%
%     polytopes: the structure array of obstacles, with the fields xv and yv.
%       Obstacles may touch, but must not overlap
%
%     (optional inputs)
%
%     isTraversable: which shared edges can be used. Either
%         0: none (the default);
%         1: all; the graph is not changed, but isSharedEdge is still found;
%         a pxp matrix, where p is the number of obstacles: a 1 in position
%         i,j and in position j,i lets the edges between obstacles i and j be
%         used, a 0 does not.
%
%     figNum: a figure number to plot results. If set to -1, skips any input
%       checking or debugging, no figures will be generated, and sets up code
%       to maximize speed.
%
% OUTPUTS:
%
%     newVGraph: the visibility graph, with 0 for the shared edges that are
%       not traversable. An edge along several shared sides is taken out if
%       any of them is not traversable
%
%     isSharedEdge: an nxn matrix, true for each edge of vGraph that runs
%       along a shared side, or along a part of one, traversable or not
%
% NOTES:
%
%     - A side counts as shared if both obstacles have it, or a part of it,
%       to within 1e-5 of the size of the map.
%     - Obstacles that meet at a corner only have no shared side. A path can
%       still go from one side of that corner to the other. To find such
%       corners, see fcn_VGraph_convertPolytopetoDedupedPoints.
%     - Adding or removing an obstacle can open shared edges again: classify
%       after fcn_VGraph_addObstacle and fcn_VGraph_removeObstacle.
%
% DEPENDENCIES:
%
%     fcn_MapGen_plotPolytopes
%
% EXAMPLES:
%
% See the script: script_test_fcn_VGraph_classifySharedEdges
% for a full test suite, and script_demo_VGraph_sharedCorners for a demo.
%
% This function was written on 2026_12_24 by S. Brennan
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the function

% TO-DO:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu
% - (add items here)

%% Debugging and Input checks
% Check if flag_max_speed set. This occurs if the figNum variable input
% argument (varargin) is given a number of -1, which is not a valid figure
% number.
MAX_NARGIN = 5; % The largest Number of argument inputs to the function
flag_max_speed = 0;
if (nargin==MAX_NARGIN && isequal(varargin{end},-1))
    flag_do_debug = 0; %     % Flag to plot the results for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; %     % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS");
    MATLABFLAG_VGRAPH_FLAG_DO_DEBUG = getenv("MATLABFLAG_VGRAPH_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_VGRAPH_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_VGRAPH_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS);
    end
end

% flag_do_debug = 1;

if flag_do_debug
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

numPolytopes = length(polytopes);

% Does user want to say which shared edges are traversable?
isTraversable = 0; % Default is none
if 4 <= nargin
    temp = varargin{1};
    if ~isempty(temp)
        isTraversable = temp;
    end
end

if 0==flag_max_speed
    if flag_check_inputs
        % Are there the right number of inputs?
        narginchk(3,MAX_NARGIN);

        % Check the pointsWithData input, make sure it has 5 columns
        if ~isnumeric(pointsWithData) || ~ismatrix(pointsWithData) || isempty(pointsWithData) || size(pointsWithData,2)~=5 || any(isnan(pointsWithData),'all')
            error('VGraph:classifySharedEdges:badPointsWithData', 'pointsWithData must be an N x 5 matrix of numbers, without NaN.');
        end

        % Check the vGraph input: one row and one column per point
        if ~(isnumeric(vGraph) || islogical(vGraph)) || ~isequal(size(vGraph), size(pointsWithData,1)*[1 1]) || any(isnan(vGraph),'all')
            error('VGraph:classifySharedEdges:badVGraph', 'vGraph must be an N x N matrix, with N the number of rows of pointsWithData, without NaN.');
        end

        % Check the isTraversable input: one answer, or one per pair. If the
        % two entries of a pair differed, the answer would be unclear
        isRightSize = isscalar(isTraversable) || isequal(size(isTraversable), numPolytopes*[1 1]);
        if ~(isnumeric(isTraversable) || islogical(isTraversable)) || ~isRightSize || ...
                ~all(isTraversable==0 | isTraversable==1, 'all') || ~isequal(isTraversable, isTraversable')
            error('VGraph:classifySharedEdges:badIsTraversable', ...
                'isTraversable must be 0, 1, or a symmetric P x P matrix of 0 and 1, with P the number of polytopes.');
        end
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed) && (MAX_NARGIN == nargin)
    temp = varargin{end};
    if ~isempty(temp) % Did the user NOT give an empty figure number?
        figNum = temp;
        flag_do_plots = 1;
    end
end


%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%See: http://patorjk.com/software/taag/#p=display&f=Big&t=Main
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%§

if isscalar(isTraversable)
    isTraversable = repmat(isTraversable, numPolytopes, numPolytopes);
end

pointsXY = pointsWithData(:,1:2);
tolerance = 1e-5*max(max(pointsXY,[],1) - min(pointsXY,[],1));

newVGraph = vGraph;
isSharedEdge = false(size(vGraph));

% For each two obstacles whose boxes touch, find the sides they share
boxes = zeros(numPolytopes,4); % smallest x and y, then largest x and y
for ith_poly = 1:numPolytopes
    cornersXY = [polytopes(ith_poly).xv(:) polytopes(ith_poly).yv(:)];
    boxes(ith_poly,:) = [min(cornersXY,[],1) max(cornersXY,[],1)];
end
for ith_poly = 1:numPolytopes-1
    laterIDs = (ith_poly+1:numPolytopes)';
    isNear = all(boxes(laterIDs,1:2) <= boxes(ith_poly,3:4)+tolerance & ...
        boxes(laterIDs,3:4) >= boxes(ith_poly,1:2)-tolerance, 2);
    for jth_poly = laterIDs(isNear)'
        sharedSides = fcn_INTERNAL_findSharedSides(polytopes(ith_poly), polytopes(jth_poly), tolerance);

        % Which edges of the graph run along these sides?
        for ith_side = 1:size(sharedSides,1)
            isAlong = fcn_INTERNAL_findEdgesAlong(sharedSides(ith_side,1:2), sharedSides(ith_side,3:4), pointsXY, tolerance);
            isAlong = isAlong & vGraph==1;
            isSharedEdge = isSharedEdge | isAlong;
            if ~isTraversable(ith_poly,jth_poly)
                newVGraph(isAlong) = 0;
            end
        end
    end
end

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if flag_do_plots
    figureHandle = figure(figNum);
    axesHandle = gca(figureHandle);
    hold(axesHandle, 'on');

    % Plot polytopes
    plotFormat.Color = 'Blue';
    plotFormat.LineWidth = 2;
    h_polytopes = fcn_MapGen_plotPolytopes(polytopes, plotFormat, [1 0 0 1 0.2], figNum);
    set(h_polytopes, 'DisplayName', 'Obstacles');

    % Plot the edges in three groups. The graph is the same in both
    % directions, so its upper half is enough
    lineGroups = {vGraph==1 & ~isSharedEdge, [0.6 0.85 0.6], 1, 'Other edges'; ...
        isSharedEdge & newVGraph==1, [0 0.6 0], 5, 'Shared, traversable'; ...
        isSharedEdge & newVGraph~=1, [0.85 0.1 0.1], 5, 'Shared, not traversable'};
    for ith_group = 1:size(lineGroups,1)
        [fromIndex, toIndex] = find(triu(lineGroups{ith_group,1}, 1));
        xData = [pointsXY(fromIndex,1) pointsXY(toIndex,1) nan(length(fromIndex),1)]';
        yData = [pointsXY(fromIndex,2) pointsXY(toIndex,2) nan(length(fromIndex),1)]';
        plot(axesHandle, xData(:), yData(:), '-', 'Color', lineGroups{ith_group,2}, ...
            'LineWidth', lineGroups{ith_group,3}, 'DisplayName', lineGroups{ith_group,4});
    end
    legend(axesHandle, 'Location', 'best');
    xlabel(axesHandle, 'x');
    ylabel(axesHandle, 'y');
end % Ends plotting

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends the function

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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%§

%% fcn_INTERNAL_findSharedSides
function sharedSides = fcn_INTERNAL_findSharedSides(firstPolytope, secondPolytope, tolerance)
% The parts of sides that two obstacles share, one row each: [x y] of one end,
% then [x y] of the other end. Empty if they share none.
sharedSides = zeros(0,4);
firstXY = [firstPolytope.xv(:) firstPolytope.yv(:)];
secondXY = [secondPolytope.xv(:) secondPolytope.yv(:)];
for ith_side = 1:size(firstXY,1)
    sideStart = firstXY(ith_side,:);
    sideEnd = firstXY(mod(ith_side,size(firstXY,1))+1,:);
    [distanceAlong, distanceOff, sideLength] = fcn_INTERNAL_measureFromLine(sideStart, sideEnd, secondXY);
    if sideLength <= tolerance
        continue
    end

    % A side of the second obstacle lies on this line if both its ends do
    nextIDs = [2:size(secondXY,1) 1]';
    isOnLine = distanceOff<=tolerance & distanceOff(nextIDs)<=tolerance;
    partStarts = max(min(distanceAlong, distanceAlong(nextIDs)), 0);
    partEnds   = min(max(distanceAlong, distanceAlong(nextIDs)), sideLength);
    isShared = isOnLine & (partEnds - partStarts > tolerance);
    direction = (sideEnd - sideStart)/sideLength;
    sharedSides = [sharedSides; ...
        sideStart + partStarts(isShared)*direction, sideStart + partEnds(isShared)*direction]; %#ok<AGROW>
end
end % Ends fcn_INTERNAL_findSharedSides

%% fcn_INTERNAL_findEdgesAlong
function isAlong = fcn_INTERNAL_findEdgesAlong(sideStart, sideEnd, pointsXY, tolerance)
% For every two points: does the line between them run along this side, or
% along a part of it?
[distanceAlong, distanceOff, sideLength] = fcn_INTERNAL_measureFromLine(sideStart, sideEnd, pointsXY);
isOnLine = distanceOff<=tolerance;
overlap = min(max(distanceAlong, distanceAlong'), sideLength) - max(min(distanceAlong, distanceAlong'), 0);
isAlong = isOnLine & isOnLine' & overlap>tolerance;
end % Ends fcn_INTERNAL_findEdgesAlong

%% fcn_INTERNAL_measureFromLine
function [distanceAlong, distanceOff, lineLength] = fcn_INTERNAL_measureFromLine(lineStart, lineEnd, pointsXY)
% How far each point is along the line, from its start, and how far off it
lineLength = norm(lineEnd - lineStart);
direction = (lineEnd - lineStart)/lineLength;
fromStart = pointsXY - lineStart;
distanceAlong = fromStart*direction';
distanceOff = abs(fromStart(:,1)*direction(2) - fromStart(:,2)*direction(1));
end % Ends fcn_INTERNAL_measureFromLine
