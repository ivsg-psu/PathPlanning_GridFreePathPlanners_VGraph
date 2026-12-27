function [cGraph, vGraph] = fcn_VGraph_findEdgeWeights(polytopes, pointsWithData, gapSize, varargin) %#ok<INUSD>
% fcn_VGraph_findEdgeWeights
%
% Finds the cost of every straight move between two points of the map, both
% around the obstacles and through them, so that a path planner can cut
% through an obstacle, from corner to corner, where that costs less than
% going around.
%
% * A line in free space, or along the side of an obstacle, costs its
%   length.
% * A line through one obstacle, from one of its corners to another, costs
%   (1 + cost) times its length, where cost is the obstacle's own field: the
%   fraction by which moving inside is harder than in free space, as in
%   fcn_MapGen_polytopesSetCosts.
% * If obstacles touch and share both corners, the smallest cost counts.
% * Any other line has no edge: its cost is Inf.
%
% FORMAT:
% [cGraph, vGraph] = fcn_VGraph_findEdgeWeights...
% (polytopes, pointsWithData, gapSize, (figNum))
%
% INPUTS:
%
%   polytopes: a structure array of obstacles, with the fields vertices, xv,
%       yv and cost, as made by the MapGen library. Obstacles may have
%       notches, and may touch, but must not overlap: a line through an
%       overlap would be charged for one obstacle only
%
%   pointsWithData: the table of all points that can be in the route, with or
%       without the start and the finish, as made by
%       fcn_VGraph_polytopesGenerateAllPtsTable. Each row is one point:
%           x-coordinate
%           y-coordinate
%           point id
%           obstacle id (-1 if none)
%           is beginning/end of polytope (1 if yes, 0 if no)
%
%   gapSize: size of gaps between polytopes. It does not change the result:
%       touching obstacles are found from their corners. It is kept so that
%       older calls still work
%
%   (optional inputs)
%
%   figNum: a figure number to plot results. If set to -1, skips any
%   input checking or debugging, no figures will be generated, and sets
%   up code to maximize speed. As well, if given, this forces the
%   variable types to be displayed as output and as well makes the input
%   check process verbose
%
% OUTPUTS:
%
%    cGraph: the cost graph. This is an nxn matrix, where n is the number of
%      rows of pointsWithData. The value of element i-j is the cost of moving
%      in a straight line from i to j, and Inf if there is no such move, also
%      on the diagonal. (MATLAB's digraph reads 0 as "no edge": change Inf
%      to 0 first.)
%
%    vGraph: the visibility graph of the same points: 1 for a line in free
%      space, 0 for a blocked one. A line through an obstacle is 0 here, and
%      has a cost in cGraph
%
% DEPENDENCIES:
%
% fcn_VGraph_clearAndBlockedPoints
% fcn_VGraph_clearAndBlockedPointsGlobal
% fcn_MapGen_plotPolytopes
%
% EXAMPLES:
%
% See the script: script_test_fcn_VGraph_findEdgeWeights
% for a full test suite.
%
% This function was written on December 2023 by Steve Harnett
% Questions or comments? contact sjharnett@psu.edu

% REVISION HISTORY:
% 
% As: fcn_algorithm_generate_cost_graph
% 
% December 2023 by Steve Harnett
% - first write of function
%
% As: fcn_BoundedAStar_findEdgeWeights
% 
% 2025_07_17 by K. Hayes, kxh1031@psu.edu
% - copied function to new file from fcn_algorithm_generate_cost_graph to
%   % follow library conventions
% 
% 2025_08_07 - K. Hayes
% - updated fcn header and formatting
% - moved plotting into fcn debug section
% 
% As: fcn_VGraph_findEdgeWeights
% 
% 2025_11_06 by Sean Brennan, sbrennan@psu.edu
% - Renamed function
%   % * from fcn_BoundedAStar_findEdgeWeights
%   % * to fcn_VGraph_findEdgeWeights
% - Cleaned up variable naming:
%   % * From fig+_num to figNum
%   % * From all+_pts to pointsWithData
%   % * From gap+_size to gapSize
%   % * From cost+_matrix to cGraph
%   % * From vis+ibility_matrix_original to vis+ibiltyGraph
%   % * From visi+bility_matrix_original to vis+ibiltyGraph
% - Deprecated fcn_BoundedAStar_convertPolytopetoDedupedPoints
%   % * Changed to fcn_VGraph_convertPolytopetoDedupedPoints
% - Fixed global variables: _MAPGEN_ --> _VGRAPH_
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Cleared extra figure command out of Inputs section
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Cleaned up variable naming in all functions
%   % cos+tGraph to cGraph
%   % vgra+ph to vGraph
%   % visib+ilityGraph to vGraph
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Input checks use MATLAB's own functions, not
%   % fcn_DebugTools_checkInputsToFunctions
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The visibility graph is now made in convex mode and without plots. The
%   % -1 meant as figNum was read as isConcave
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Finished the function. cGraph now holds the cost of each move, with
%   % moves through one obstacle from corner to corner; before, it held the
%   % smaller cost field of the two points' obstacles, and 0 for no edge
% - Works with the start and the finish in the table, with touching
%   % obstacles, and with notches
% - No longer needs the Mapping Toolbox (extractfield)
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Its plot draws solid lines only

% TO-DO:
% 2025_11_21 by Sean Brennan, sbrennan@psu.edu
% - (add items here)

%% Debugging and Input checks
% Check if flag_max_speed set. This occurs if the figNum variable input
% argument (varargin) is given a number of -1, which is not a valid figure
% number.
MAX_NARGIN = 4; % The largest Number of argument inputs to the function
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
    debug_figNum = 999978; %#ok<NASGU>
else
    debug_figNum = []; %#ok<NASGU>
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

if 0==flag_max_speed
    if flag_check_inputs
        % Are there the right number of inputs?
        narginchk(3,MAX_NARGIN);

        % Check the polytopes input, make sure it is a structure
        assert(isstruct(polytopes));

        % Check the pointsWithData input, make sure it has 5 columns
        if ~isnumeric(pointsWithData) || ~ismatrix(pointsWithData) || isempty(pointsWithData) || size(pointsWithData,2)~=5 || any(isnan(pointsWithData),'all')
            error('VGraph:findEdgeWeights:badPointsWithData', 'pointsWithData must be an N x 5 matrix of numbers, without NaN.');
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

%% the free lines: each costs its length
% Concave mode gives the same graph as convex mode for convex obstacles, and
% also finds the lines across a notch
isConcave = 1;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

pointsXY = pointsWithData(:,1:2);
numPoints = size(pointsXY,1);
lineLengths = hypot(pointsXY(:,1) - pointsXY(:,1)', pointsXY(:,2) - pointsXY(:,2)');

cGraph = inf(numPoints);
cGraph(vGraph==1) = lineLengths(vGraph==1);

%% the lines through one obstacle, from corner to corner
% Where obstacles touch, one place can have several rows in the table, one
% per obstacle. So the corners of an obstacle are found by where they are,
% not by the obstacle ID of the row.
for ith_poly = 1:length(polytopes)
    thisPolytope = polytopes(ith_poly);
    cornersXY = round([thisPolytope.xv(:) thisPolytope.yv(:)], 5);
    [isCorner, cornerIDs] = ismember(round(pointsXY,5), cornersXY, 'rows');

    % Which corners are joined by a line inside this obstacle? The visibility
    % function marks such a line by 1 or more in its whole row of D
    numCorners = size(cornersXY,1);
    cornersWithData = [thisPolytope.xv(:) thisPolytope.yv(:) (1:numCorners)' ones(numCorners,1) zeros(numCorners,1)];
    isThrough = false(numCorners);
    for ith_corner = 1:numCorners
        [~, ~, D] = fcn_VGraph_clearAndBlockedPoints(thisPolytope, cornersWithData(ith_corner,:), cornersWithData, (isConcave), (-1));
        isThrough(ith_corner,:) = all(D>=1,2)';
    end

    pointIDs = find(isCorner);
    isThroughHere = isThrough(cornerIDs(pointIDs), cornerIDs(pointIDs));
    costThrough = (1 + thisPolytope.cost) * lineLengths(pointIDs,pointIDs);
    costThrough(~isThroughHere) = Inf;
    cGraph(pointIDs,pointIDs) = min(cGraph(pointIDs,pointIDs), costThrough);
end
cGraph(logical(eye(numPoints))) = Inf; % staying in place is not a move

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

    % Plot the free lines, then the lines through an obstacle. The graph is
    % the same in both directions, so its upper half is enough
    isFree = triu(vGraph==1, 1);
    isThroughAny = triu(~isinf(cGraph), 1) & ~isFree;
    lineGroups = {isFree, [0 0.6 0], '-', 'Free: costs its length'; ...
        isThroughAny, [0.85 0.33 0.1], '-', 'Through an obstacle: costs more'};
    for ith_group = 1:2
        [fromIndex, toIndex] = find(lineGroups{ith_group,1});
        xData = [pointsXY(fromIndex,1) pointsXY(toIndex,1) nan(length(fromIndex),1)]';
        yData = [pointsXY(fromIndex,2) pointsXY(toIndex,2) nan(length(fromIndex),1)]';
        plot(axesHandle, xData(:), yData(:), lineGroups{ith_group,3}, 'Color', lineGroups{ith_group,2}, ...
            'LineWidth', 1.5, 'DisplayName', lineGroups{ith_group,4});
    end

    % Write the cost on each line through an obstacle, a quarter of the way
    % along it, since lines through the same obstacle cross near the middle
    [fromIndex, toIndex] = find(isThroughAny);
    for ith_line = 1:length(fromIndex)
        labelXY = 0.75*pointsXY(fromIndex(ith_line),:) + 0.25*pointsXY(toIndex(ith_line),:);
        text(axesHandle, labelXY(1), labelXY(2), sprintf('%.2f', cGraph(fromIndex(ith_line),toIndex(ith_line))), ...
            'Clipping', 'off', 'Color', 'b', 'HorizontalAlignment', 'center', ...
            'BackgroundColor', 'w', 'Margin', 1); % the fill is darker for a higher cost
    end
    legend(axesHandle, 'Location', 'best');
    xlabel(axesHandle, 'x');
    ylabel(axesHandle, 'y');
end % Ends plotting

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end
end % end function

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




