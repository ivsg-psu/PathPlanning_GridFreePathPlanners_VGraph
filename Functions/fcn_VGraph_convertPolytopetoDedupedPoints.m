function unique_deduped_points_struct = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData, varargin)
% fcn_VGraph_convertPolytopetoDedupedPoints
%
% this function takes in the table of all points, which in a fully tiled
% field contains repeated points when a vertex belongs to multiple
% polytopes, and returns a points data structure without duplicates, where
% each point has an associated list of polytopes to which it belongs
%
% FORMAT:
%
% unique_deduped_points_struct = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData, (figNum))
%
% INPUTS:
%     pointsWithData: p-by-5 matrix of all the possible origination points for
%     visibility calculations including the vertex points on each obstacle,
%     and if the user specifies, the start and/or end points. If the
%     start/end points are omitted, the value of p is the same as the
%     number of points within the polytope field, numPolytopeVertices.
%     Otherwise, p is 1 or 2 larger depending on whether start/end is
%     given. The information in the 5 columns is as follows:
%         x-coordinate
%         y-coordinate
%         point id number
%         obstacle id number (-1 for start/end points)
%         beginning/ending indication (1 if the point is a beginning or
%         start point, 2 if ending point or finish point, and 0 otherwise)
%         Ex: [x y point_id obs_id beg_end]
%
% (OPTIONAL INPUTS)
%
%      figNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
% unique_deduped_points_struct: an L-dimensional struct where L is the
% number of unique points in
%   the field with fields .x and .y for the x and y coordintes of the
%   point, respectively and .polys containing a list of all the polytope
%   ids this point is a vertex of (-1 for the start and the finish). The
%   points are sorted by x, then by y. Points whose x and y agree when
%   rounded to 5 decimals count as one.
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
% See the script: script_test_fcn_VGraph_convertPolytopetoDedupedPoints
% for a full test suite.
%
% This function was written on in 2022 by Stephen Harnett
% Questions or comments? sjharnett@psu.edu

% REVISION HISTORY:
% 
% As: fcn_convert_polytope_struct_to_deduped_points
% 2022_05_01 - S. Harnett
% - first write of code
%
% As: fcn_BoundedAStar_convertPolytopetoDedupedPoints
% 
% 2025_07_17 - K. Hayes, kxh1031@psu.edu
% - copied function from fcn_convert_polytope_struct_to_deduped_points.m
%    to follow library conventions
% 
% 2025_08_11 - K. Hayes
% - updated fcn header and formatting
% - added input checking
%
% As: fcn_Visibility_convertPolytopetoDedupedPoints
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Changed global flags from _MAPGEN_ to _VGRAPH_
% - Changed all+_pts to pointsWithData
%
% As: fcn_VGraph_convertPolytopetoDedupedPoints
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed fcn_Visibility_convertPolytopetoDedupedPoints to fcn_VGraph_convertPolytopetoDedupedPoints
% - Cleared extra figure command out of Inputs section
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Added figNum documentation to header docstrings
% - Cleaned up variable naming in all functions
%   % fig+_num to figNum
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Input checks use MATLAB's own functions, not
%   % fcn_DebugTools_checkInputsToFunctions
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Finished: plots the points, with those shared by obstacles marked
% - No longer needs the Mapping Toolbox (extractfield)
% - Faster: finds the repeated points once, not once per point

% TO-DO:
% 2025_11_21 by Sean Brennan, sbrennan@psu.edu
% - (add items here)


%% Debugging and Input checks
% Check if flag_max_speed set. This occurs if the figNum variable input
% argument (varargin) is given a number of -1, which is not a valid figure
% number.
MAX_NARGIN = 2; % The largest Number of argument inputs to the function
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
        narginchk(1,MAX_NARGIN);

        % Check the pointsWithData input, make sure it has 5 columns
        if ~isnumeric(pointsWithData) || ~ismatrix(pointsWithData) || isempty(pointsWithData) || size(pointsWithData,2)~=5 || any(isnan(pointsWithData),'all')
            error('VGraph:convertPolytopetoDedupedPoints:badPointsWithData', 'pointsWithData must be an N x 5 matrix of numbers, without NaN.');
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


% Points that agree when rounded are the same point. For each row,
% uniquePointIDs says which of the unique points it is
[~, firstRows, uniquePointIDs] = unique(round(pointsWithData(:,1:2),5), 'rows');
numUniquePoints = length(firstRows);

unique_deduped_points_struct = struct('x', cell(1,numUniquePoints), 'y', [], 'polys', []);
for ith_point = 1:numUniquePoints
    unique_deduped_points_struct(ith_point).x = pointsWithData(firstRows(ith_point),1);
    unique_deduped_points_struct(ith_point).y = pointsWithData(firstRows(ith_point),2);
    unique_deduped_points_struct(ith_point).polys = pointsWithData(uniquePointIDs==ith_point,4);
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
    grid(axesHandle, 'on');

    uniqueXY = [[unique_deduped_points_struct.x]' [unique_deduped_points_struct.y]'];
    numObstacles = cellfun(@(polys) sum(polys>0), {unique_deduped_points_struct.polys}');
    isShared = numObstacles>1;

    plot(axesHandle, uniqueXY(~isShared,1), uniqueXY(~isShared,2), 'b.', 'MarkerSize', 15, ...
        'DisplayName', 'On one obstacle, or on none', 'Tag', 'singlePoints');
    plot(axesHandle, uniqueXY(isShared,1), uniqueXY(isShared,2), 'ro', 'MarkerSize', 9, 'LineWidth', 2, ...
        'DisplayName', 'Shared by obstacles', 'Tag', 'sharedPoints');
    for ith_point = find(isShared)'
        text(axesHandle, uniqueXY(ith_point,1), uniqueXY(ith_point,2), ...
            sprintf('  %s', strjoin(string(unique_deduped_points_struct(ith_point).polys), ', ')), 'Color', 'r');
    end
    xlabel(axesHandle, 'x');
    ylabel(axesHandle, 'y');
    legend(axesHandle, 'Location', 'best');
end % Ends plotting


end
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