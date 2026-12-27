function [clear_pts,blocked_pts,D,di,dj,num_int,xiP,yiP,xiQ,yiQ,xjP,yjP,xjQ,yjQ] = ...
    fcn_VGraph_clearAndBlockedPoints(polytopes,start,finish,varargin)
% fcn_VGraph_clearAndBlockedPoints 
% 
% determines whether the points in finish are blocked by a polytope for
% straight-line paths drawn from start
%
% FORMAT: 
% [clear_pts,blocked_pts,D,di,dj,num_int,xiP,yiP,xiQ,yiQ,xjP,yjP,xjQ,yjQ] = ...
% fcn_VGraph_clearAndBlockedPoints(polytopes, start, finish, (isConcave), (figNum))
%
% INPUTS:
%
%   polytopes: a 1-by-p seven field structure of polytopes, where
%   p = number of polytopes, with fields:
%       vertices: a v+1-by-2 matrix of xy points with row1 = rowv+1, where v is
%           the number of the individual polytope vertices
%       xv: a 1-by-v vector of vertice x-coordinates
%       yv: a 1-by-v vector of vertice y-coordinates
%       distances: a 1-by-v vector of perimeter distances from one point to the
%           next point, distances(i) = distance from vertices(i) to vertices(i+1)
%       mean: average xy coordinate of the polytope
%       area: area of the polytope
%       max_radius: distance from the mean to the furthest vertex
%
%   start: a 1-by-5 vector of starting point information, including:
%       x-coordinate
%       y-coordinate
%       point id number
%       obstacle id number
%       beginning/ending indication (1 if the point is a beginning or ending
%           point and 0 otherwise)
%       Ex: [x y point_id obs_id beg_end]
%
%   finish:  a m-by-5 vector of ending points information, including the
%   same information as START
%
%   (optional inputs)
%
%   isConcave: set a 1 to allow for concave (i.e. non-convex) obstacles. If
%       this is left blank or set to 0, the function defaults to the
%       convex behavior which is more conservative (i.e. setting the flag
%       wrong incorrectly may result in suboptimal paths but not
%       collisions). For what this flag does, see the demo
%       script_demo_VGraph_concaveObstacle
%       Any value but 0, 1 or empty stops with an error, also when
%       figNum is -1: it is probably a figNum given one position too early
%
%   figNum: a figure number to plot results. If set to -1, skips any
%       input checking or debugging, no figures will be generated, and sets
%       up code to maximize speed. As well, if given, this forces the
%       variable types to be displayed as output and as well makes the input
%       check process verbose
%
% OUTPUTS:
%   
%   clear_pts: finish points that are not blocked by any obstacle with the
%   same information as FINISH
%
%   blocked_pts: finish points that are blocked by an obstacle with the
%   same information as FINISH
%
%   D: m-by-n intersection array, where m = number of finish points
%       and n = number of polytope edges, where 1 indicates that an
%       intersection occures between the START and FINISH point on the
%       corresponding polytope edge and 0 indicates no intersection. A line
%       that runs inside a polytope from one of its corners to another
%       crosses no edge, but is blocked: its whole row is 1 or more
%
%   di: m-by-n intersection array, where each value gives the percentage of
%   how far along the path from START to FINISH the intersection occurs
%
%   dj: m-by-n intersection array, where each value gives the percentage of
%   how far along the polytope edge the intersection occurs
%
%   num_int: m-by-1 vector of the number of intersections between the START
%   and each point in FINISH
%
%   xiP: m-by-1 vector of the x-coordinates of the starting point of
%   potential paths
%
%   yiP: m-by-1 vector of the y-coordinates of the starting point of
%   potential paths
%
%   xiQ: m-by-1 vector of the x-coordinates of the finishing points of
%   potential paths
%
%   yiQ: m-by-1 vector of the y-coordinates of the finishing points of
%   potential paths
%
%   xjP: 1-by-n vector of the x-coordinates of the starting point of the
%   polytope edge
%
%   yjP: 1-by-n vector of the y-coordinates of the starting point of the
%   polytope edge
%
%   xjQ: 1-by-n vector of the x-coordinates of the finishing point of the
%   polytope edge
%
%   yjQ:  1-by-n vector of the y-coordinates of the finishing point of the
%   polytope edge
%
% DEPENDENCIES:
%
%   (none)
%
% EXAMPLES:
%
% See the script: script_test_fcn_VGraph_clearAndBlockedPoints
% for a full test suite.
%
% This function was written on 2018_11_17 by Seth Tau
% Questions or comments? sat5340@psu.edu

% REVISION HISTORY:
% 
% As: fcn_visibility_clear_and_blocked_points (In BoundedAStar)
% 
% 2025_07_08 - K. Hayes, kxh1031@psu.edu
% - Replaced fcn_general_calculation_euclidean_point_to_point_distance
%   % with vector sum method in function usage examples
% 
% As: fcn_Visibilty_clearAndBlockedPoints 
%
% 2025_07_17 - K. Hayes
% - copied to new function from fcn_visibility_clear_and_blocked_points
%   % to follow library convention
% 
% 2025_07_25 - K. Hayes
% - updated function formatting and header info
% - added debug and input checking capabilities
% 
% 2025_10_10 - K. Hayes
% - fixed bug causing deletion of vGraph edges between adjacent
%   %  non-obstacle vertices
%
% As: fcn_Visibilty_clearAndBlockedPoints (in VisibilityGraph)
% 
% 2025_10_29 by Sean Brennan, sbrennan@psu.edu
% - Replaced figNum with figNum
% - Replaced _MAPGEN_ with _VGRAPH_ global variable designations
% 
% 2025_10_30 by Sean Brennan, sbrennan@psu.edu
% - fcn_convert_to_vector_points changed to fcn_INTERNAL_convertToVectorPoints
% - fcn_calculate_intersection_matrices changed to fcn_INTERNAL_calculateIntersectionMatrices
% - updated plotting for better clarity
%
% As: fcn_VGraph_clearAndBlockedPoints
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed fcn_Visibility_clearAndBlockedPoints to fcn_VGraph_clearAndBlockedPoints
% - Cleared extra figure command out of Inputs section
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Cleaned up variable naming in all functions
%   % vgra+ph to vGraph
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed bug where start and finish blocked each other on a clear map, in
%   % convex mode, because both have obstacle ID -1
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Input checks use MATLAB's own functions, not
%   % fcn_DebugTools_checkInputsToFunctions
% - Corrected what the header says about isConcave
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed bug where, in concave mode, lines inside an obstacle were called
%   % clear. The check was only in fcn_VGraph_clearAndBlockedPointsGlobal
% - Header points to the demo of isConcave, not to slides
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed bug where, in convex mode, lines through an obstacle were called
%   % clear if one end was the corner of an obstacle that touches it
% - Fixed bug where rounded corners of touching obstacles blocked the side
%   % between them, or a corner in the same place, in one direction or both
% - A map without any obstacle can be given as []. Before, that stopped with
%   % an error
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Plot labels name no unit: plotting the polytopes had put one back
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - An isConcave other than 0, 1 or empty gives an error. Before, any other
%   % number turned concave mode on

% TO-DO:
% 
% 2025_10_29 by Sean Brennan, sbrennan@psu.edu
% - Need to simplify the output arguments to vector format. No need to
%   % keep X and Y outputs separate since these are paired.
% - Need to redo the functional dependence. The core function to check
%   % intersections is exactly the same as the intersection testing in Path
%   % library, but with fewer error checks and no means to include tolerance.
%   % Should convert this to the Path library format as this is FAR more
%   % robust.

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

        % Check the start input, make sure it has 5 columns
        if ~isnumeric(start) || ~ismatrix(start) || isempty(start) || size(start,2)~=5 || any(isnan(start),'all')
            error('VGraph:clearAndBlockedPoints:badStart', 'start must be an N x 5 matrix of numbers, without NaN.');
        end

        % Check the finish input, make sure it has 5 columns
        if ~isnumeric(finish) || ~ismatrix(finish) || isempty(finish) || size(finish,2)~=5 || any(isnan(finish),'all')
            error('VGraph:clearAndBlockedPoints:badFinish', 'finish must be an N x 5 matrix of numbers, without NaN.');
        end

    end
end


% Does user want to specify the isConcave input?
isConcave = 0; % Default is 0
if 4 <= nargin
    temp = varargin{1};
    if ~isempty(temp)
        % This check is always on. A figNum given one position too early,
        % such as -1, would otherwise turn concave mode on without a word
        if ~isequal(temp,0) && ~isequal(temp,1)
            error('VGraph:clearAndBlockedPoints:badIsConcave', ...
                'isConcave must be 0, 1 or empty. If this value was meant as figNum, it is one position too early: give isConcave before it, such as ([]), (-1).');
        end
        isConcave = temp;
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
%% check orientation of start and finish
% [row, col] = size(start);
% if row == 5
%     if col == 1 % oriented sideways
%         start = start';
%     else
%         error('Incorrect number of coordinates in start')
%     end
% elseif row == 1
%     if col ~= 5
%         error('Incorrect number of coordinates in start')
%     end
% else
%     error('Incorrect number of coordinates in start')
% end
% 
% [row, col] = size(finish);
% if col ~= 5
%     if row == 5 % oriented sideways
%         finish = finish';
%     else
%         error('Incorrect number of coordinates in finish')
%     end
% end


%% a map without any obstacle
% It can be given as [] or as an empty structure array. From here on it is
% the latter
if isempty(polytopes)
    polytopes = struct('xv', {}, 'yv', {});
end

%% convert to vector points
[xiP,yiP,xiQ,yiQ,xjP,yjP,xjQ,yjQ] = fcn_INTERNAL_convertToVectorPoints(polytopes,start,finish);

%% calculate intersection check matrices
[D,di,dj] = fcn_INTERNAL_calculateIntersectionMatrices(xiP,yiP,xiQ,yiQ,xjP,yjP,xjQ,yjQ,start,finish,isConcave);

%% block the lines that run inside an obstacle
% A line between two corners of an obstacle may run inside it and still cross
% none of its sides. Convex mode has its own rule for two corners of the same
% obstacle (see "exceptions" in the function above). That rule misses the
% corner of an obstacle that touches this one, so the check is needed in both
% modes. Only convex mode lets a point inside an obstacle see its corners: a
% path that starts inside can then leave.
isInside = fcn_INTERNAL_isLineInsidePolytope(polytopes, xiP, yiP, xiQ, yiQ, sum(D,2)==0, ~isConcave);
D = D + isInside; % 1 is added to the whole row, as for "exceptions"

%% clear the lines between corners in one place
% Where obstacles touch, their corners can be a hair apart, since the corners
% that MapGen makes are rounded. A line that short can hit a side by rounding
% alone, and then in one direction only
if ~isempty(polytopes)
    lineLengths = hypot(xiQ - xiP, yiQ - yiP);
    sizeOfMap = max(max(xjP)-min(xjP), max(yjP)-min(yjP));
    D(lineLengths>0 & lineLengths<1e-5*sizeOfMap, :) = 0;
end

%% find indices of clear and blocked paths
num_int = sum(D,2); % 0s should corespond with a clear path to a vertex
clear_pts = finish(num_int==0,:);
blocked_pts = finish(num_int~=0,:);

%% create combination variables to pass to the intersection function
% ivectors = [xiP yiP xiQ yiQ];
% jvectors = [xjP; yjP; xjQ; yjQ];
% [row,col] = size(D);
% Dmats(1:row,1:col,1) = D;
% Dmats(1:row,1:col,2) = di;
% Dmats(1:row,1:col,3) = dj;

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

    % Plot connecting lines
    % Arrange the data into start/end/nan format for X and Y data
    xPolys = [polytopes.xv]';
    yPolys = [polytopes.yv]';
    Npoints = length(xPolys);
    xStartPoints = start(1)*ones(Npoints,1);
    yStartPoints = start(2)*ones(Npoints,1);
    xDataToReshape = [xStartPoints xPolys nan(Npoints,1)];
    xDataToPlot = reshape(xDataToReshape',[],1);
    yDataToReshape = [yStartPoints yPolys nan(Npoints,1)];
    yDataToPlot = reshape(yDataToReshape',[],1);
    plot(xDataToPlot, yDataToPlot,'-','Color',0.8*[1 1 1],'LineWidth',1);

    % Plot polytopes
    plotFormat.LineWidth = 3;
    plotFormat.MarkerSize = 10;
    plotFormat.LineStyle = '-';
    plotFormat.Color = [0 0 1];
    fillFormat = [1 0 0 0 0.5];
    if ~isempty(polytopes)
        h_plot = fcn_MapGen_plotPolytopes(polytopes, (plotFormat),(fillFormat),(figNum)); %#ok<NASGU>
    else
        figure(figNum);
        hold on;
    end

    % Plot start and end points
    plot([start(1) finish(1,1)],[start(2) finish(1,2)],'kx','linewidth',1)

    % Plot results
    plot(clear_pts(:,1),clear_pts(:,2),'go','linewidth',1)
    plot(blocked_pts(:,1),blocked_pts(:,2),'rx','linewidth',1)
    xlabel('x'); % plotting the polytopes writes a unit there
    ylabel('y');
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

%% fcn_INTERNAL_convertToVectorPoints
function [xiP,yiP,xiQ,yiQ,xjP,yjP,xjQ,yjQ] = fcn_INTERNAL_convertToVectorPoints(polytopes,start,finish)
% FCN_CONVERT_TO_VECTOR_POINTS takes in polytope structures and converts
% them to vectors of starting and ending points of lines along the
% perimeter of the polytopes
%
% [XIP,YIP,XIQ,YIQ,XJP,YJP,XJQ,YJQ]=FCN_CONVERT_TO_VECTOR_POINTS(POLYTOPES,STARTX,STARTY,ENDX,ENDY)
% returns:
% XIP: a f-by-1 vector of starting point x positions, f = total finish
%     points
% YIP: a f-by-1 vector of starting point y positions
% XIQ: a f-by-1 vector of ending point x positions
% YIQ: a f-by-1 vector of ending point y positions
% XJP: a 1-by-n vector of starting point x positions, n = number of
%     polytope points
% YJP: a 1-by-n vector of starting point y positions
% XJQ: a 1-by-n vector of ending point x positions
% YJQ: a 1-by-n vector of ending point y positions
%
% with inputs:
% POLYTOPES: a 1-by-p seven field structure of polytopes, where
%   p = number of polytopes, with fields:
% vertices: a m+1-by-2 matrix of xy points with row1 = rowm+1, where m is
%   the number of the individual polytope vertices
% xv: a 1-by-m vector of vertice x-coordinates
% yv: a 1-by-m vector of vertice y-coordinates
% distances: a 1-by-m vector of perimeter distances from one point to the
%   next point, distances(i) = distance from vertices(i) to vertices(i+1)
% mean: average xy coordinate of the polytope
% area: area of the polytope
% max_radius: distance from the mean to the furthest vertex
% START: a 1-by-5 vector of starting point information, including:
%   x-coordinate
%   y-coordinate
%   point id number
%   obstacle id number
%   beginning/ending indication (1 if the point is a beginning or ending
%   point and 0 otherwise)
%   Ex: [x y point_id obs_id beg_end]
% FINISH: a 1-by-5 vector of ending point information, including the same
%   information as START
%
% Examples:
%
%      % BASIC example
%      cur_path = pwd;
%      main_folder = '!Voronoi Tiling Obstacles - Organized';
%      parent_dir = cur_path(1:strfind(cur_path,main_folder)-2);
%      addpath([parent_dir '\' main_folder '\General_Calculation'])
%      addpath([parent_dir '\' main_folder '\Plotting'])
%      addpath([parent_dir '\' main_folder '\Map_Generation\polytope_calculation'])
%      addpath([parent_dir '\' main_folder '\Path_Planning\visibility'])
%      xv = [2 3 5 6 6 5 3 2];
%      yv = [3 2 2 3 5 6 6 5];
%      polytopes.vertices = [[xv xv(1)]' [yv yv(1)]'];
%      polytopes.xv = xv;
%      polytopes.yv = yv;
%      polytopes.distances = sum((polytopes.vertices(1:end-1,:) - polytopes.vertices(2:end,:)).^2,2).^0.5;
%      [Cx,Cy,polytope.area] = fcn_MapGen_polytopeCentroidAndArea ([[xv xv(1)]',[yv yv(1)]']);
%      polytopes.mean = [Cx, Cy];
%      polytopes.max_radius = max(sum((polytopes.vertices(1:end-1,:) - ones(length(xv),1)*polytopes.mean).^2,2).^0.5);
%      point_tot = length(xv);
%      start = [0 0 point_tot+1 -1 0];
%      finish = [8 8 point_tot+2 0 0];
%      [xiP,yiP,xiQ,yiQ,xjP,yjP,xjQ,yjQ]=fcn_INTERNAL_convertToVectorPoints(polytopes,start,finish);
%      fcn_BoundedAStar_plotPolytopes(polytopes,[],'b-',1,[0 8 0 8],'square')
%      plot([start(1) finish(1)],[start(2) finish(2)],'kx','linewidth',1)
%
%
% This function was written on 2018_11_17 by Seth Tau
% Questions or comments? sat5340@psu.edu
%

xjP = [polytopes.xv];
yjP = [polytopes.yv];

firsts = zeros(1,length(xjP));
lasts = firsts;
cur_ind = 0;
for obs = 1:size(polytopes,2)
    jump = length(polytopes(obs).xv);
    firsts(cur_ind+1) = 1;
    lasts(cur_ind+jump) = 1;
    cur_ind = cur_ind+jump;
end
if isempty(polytopes)
    % No sides: a row of none each, so that the matrices made from them have
    % one row per line, and no columns
    [xjP, yjP, xjQ, yjQ] = deal(zeros(1,0));
else
    xjQ(1,lasts==1) = xjP(firsts==1);
    xjQ(1,lasts==0) = xjP(firsts==0);
    yjQ(1,lasts==1) = yjP(firsts==1);
    yjQ(1,lasts==0) = yjP(firsts==0);
end

xiQ = finish(:,1); % multiple possible ending points
yiQ = finish(:,2);
lenQ = length(xiQ);
xiP = ones(lenQ,1)*start(1); % one starting point
yiP = ones(lenQ,1)*start(2);
end % Ends fcn_INTERNAL_convertToVectorPoints

%% fcn_INTERNAL_calculateIntersectionMatrices
function [D,di,dj] = fcn_INTERNAL_calculateIntersectionMatrices(xiP,yiP,xiQ,yiQ,xjP,yjP,xjQ,yjQ,start,finish,is_concave)
% FCN_CALCULATE_INTERSECTION_MATRICES calculates matrices of values
% indicating whether two lines intersect. Intersections occur when the
% value of di and corresponding value of dj are both in the interval [0,1]
%
% [D,DI,DJ]=FCN_CALCULATE_INTERSECTION_MATRICES(XIP,YIP,XIQ,YIQ,XJP,YJP,XJQ,YJQ)
% returns:
% D: m-by-n intersection matrix, where m = number of finish points and
%   n = number of polytope edges, indicating whether a line intersects
%   another line with a 0 (not intersecting) or 1 (intersecting)
% DI: m-by-n matrix indicating how far along the i line the j line would
%   intersect it as a ratio of the length of line i
% DJ: m-by-n matrix indicating how far along the j line the i line would
%   intersect it as a ratio of the length of line j
%
% with inputs:
% XIP: a n-by-1 vector of starting point x positions, n = total polytope
%   vertices
% YIP: a n-by-1 vector of starting point y positions
% XIQ: a n-by-1 vector of ending point x positions
% YIQ: a n-by-1 vector of ending point y positions
% XJP: same as XIP
% YJP: same as YIP
% XJQ: same as XIQ
% YJQ: same as YIQ
%
%
% Examples:
%
%      % BASIC example
%      cur_path = pwd;
%      main_folder = '!Voronoi Tiling Obstacles - Organized';
%      parent_dir = cur_path(1:strfind(cur_path,main_folder)-2);
%      addpath([parent_dir '\' main_folder '\General_Calculation'])
%      addpath([parent_dir '\' main_folder '\Plotting'])
%      addpath([parent_dir '\' main_folder '\Map_Generation\polytope_calculation])
%      addpath([parent_dir '\' main_folder '\Path_Planning\visibility'])
%      xv = [2 3 5 6 6 5 3 2];
%      yv = [3 2 2 3 5 6 6 5];
%      polytopes.vertices = [[xv xv(1)]' [yv yv(1)]'];
%      polytopes.xv = xv;
%      polytopes.yv = yv;
%      polytopes.distances = sum((polytopes.vertices(1:end-1,:) - polytopes.vertices(2:end,:)).^2,2).^0.5;
%      [Cx,Cy,polytope.area] = fcn_MapGen_polytopeCentroidAndArea ([[xv xv(1)]',[yv yv(1)]']);
%      polytopes.mean = [Cx, Cy];
%      polytopes.max_radius = max(sum((polytopes.vertices(1:end-1,:) - ones(length(xv),1)*polytopes.mean).^2,2).^0.5);
%      point_tot = length(xv);
%      start = [0 0 point_tot+1 -1 0];
%      finish = [8 8 point_tot+2 0 0];
%      [xiP,yiP,xiQ,yiQ,xjP,yjP,xjQ,yjQ]=fcn_INTERNAL_convertToVectorPoints(polytopes,start,finish);
%      [D,di,dj]=fcn_INTERNAL_calculateIntersectionMatrices(xiP,yiP,xiQ,yiQ,xjP,yjP,xjQ,yjQ);
%      num_int = D;
%      fcn_BoundedAStar_plotPolytopes(polytopes,[],'b-',2,[],'square')
%      for ints = 1:length(num_int)
%          if num_int(ints)~=0
%              plot([xjP(ints) xjQ(ints)],[yjP(ints) yjQ(ints)],'m-','linewidth',2)
%          end
%      end
%      plot([start(1) finish(1)],[start(2) finish(2)],'k--','linewidth',2)
%
%
% This function was written on 2018_11_17 by Seth Tau
% Questions or comments? sat5340@psu.edu
%

dxi = xiQ-xiP;
dyi = yiQ-yiP;
dxj = xjQ-xjP;
dyj = yjQ-yjP;

start_ind = start(3);
start_obs = start(4);
start_be = start(5);
finish_ind = finish(:,3);
finish_obs = finish(:,4);
finish_be = finish(:,5);

den = dxj.*dyi - dxi.*dyj;
di = (dxj.*(yjP-yiP) - dyj.*(xjP-xiP))./den;
dj = (dxi.*(yjP-yiP) - dyi.*(xjP-xiP))./den;


% Dpoints = sum((((dj<acc).*(dj>-acc))+((dj<1+acc).*(dj>1-acc))).*((di<=1).*(di>=0)),2);
% if start_obs > 0
%     Dpoints = Dpoints - 4; % subtract 2 points 2 for start point and 1 for finish point
%     Dpoints(end) = Dpoints(end)+2; % should only subtract 2 from the finish point since it's not on an obstacle
% else
%     Dpoints = Dpoints - 2; % subtract 1 points for finish point
%     Dpoints(end) = Dpoints(end)+2; % should only subtract 1 from the finish point since it's not on an obstacle
% end
%%%%%%%%%%%%%%%%%%%%% still struggling with NaN which occurs with lines
%%%%%%%%%%%%%%%%%%%%% parallel or perpendicular to the path
% midpoints = sum(isnan(di).*isnan(dj)+(di>=0).*(di<=1).*(dj==0),2) - (start_obs>0) - [ones(size(di,1)-1,1);0];
% midpoints = isnan(di).*isnan(dj)+(di>=0).*(di<=1).*(dj==0) - (xjP==xiP).*(yjP==yiP) - (xjP==xiQ).*(yjP==yiQ);
midpoints = (isnan(di).*isnan(dj)+(di>=0).*(di<=1).*(dj==0)) .* ((xiP~=xjP).*(yiP~=yjP) .* (xiP~=xjQ).*(yiP~=yjQ) .* (xiQ~=xjP).*(yiQ~=yjP) .* (xiQ~=xjQ).*(yiQ~=yjQ));
if is_concave
    % for nonconvex obstacles, we don't want to assume points are the same obstacle are blocked if not adjacent
    exceptions = 0;
else
    %remove if both on same obstacle and not adjacent points
    % Points that are not on an obstacle (start and finish) have a negative
    % obstacle ID. They can share that ID without sharing an obstacle, so
    % the rule applies only to obstacle IDs above zero.
    exceptions = ((start_obs>0).*(start_obs==finish_obs).*((abs(start_ind-finish_ind)~=1)-(start_be.*finish_be))).*1;
end
acc = 1e-10;
% removing "exceptions" could allow for self-blocked points to be visible...
% but if a distinction is necessary between self-blocked points and points...
% visible through free space then "fcn_VGraph_selfBlockedPoints" is better

% eliminate accidental exceptions due to independent points
errInd = exceptions == -1;
exceptions(errInd) = 0;

isCrossing = ((di<1-acc).*(di>acc)).*((dj<=1).*(dj>=0));

% Leave out the crossings that come from rounding alone. Obstacles that touch
% can overlap a hair, since the corners that MapGen makes are rounded, so a
% line along a shared side can cut the sides of the other obstacle. Such a
% crossing is at an end of the line, or with a side that runs along the line.
% A line that does go into the obstacle crosses another side too, or is found
% by fcn_INTERNAL_isLineInsidePolytope.
hits = find(isCrossing(:)); % (:) keeps every list below a column
if ~isempty(hits)
    tolerance = 1e-5*max(max(xjP)-min(xjP), max(yjP)-min(yjP));
    [hitLines, hitSides] = ind2sub(size(isCrossing), hits);
    lineLengths = reshape(hypot(dxi(hitLines), dyi(hitLines)), [], 1);
    sideLengths =reshape(hypot(dxj(hitSides), dyj(hitSides)), [], 1);
    diHits = reshape(di(hits), [], 1);
    djHits = reshape(dj(hits), [], 1);
    denHits = reshape(abs(den(hits)), [], 1);
    isAtEnd = min(diHits, 1-diHits).*lineLengths < tolerance;
    % How far both ends of the side are off the line, and the other way around
    isSideAlong = max(abs(djHits), abs(1-djHits)).*denHits./lineLengths < tolerance;
    isLineAlong = max(abs(diHits), abs(1-diHits)).*denHits./sideLengths < tolerance;
    isCrossing(hits(isAtEnd | isSideAlong | isLineAlong)) = 0;
end

D = isCrossing+exceptions+midpoints;
% see page 8 of notes 10_04 here:
% https://www.me.psu.edu/sommer/me581/
% ((di<1-acc).*(di>acc)).*((dj<1-acc).*(dj>acc))
% from Seth:
% The first part is the actual "visibility" portion of identifying which points
% can be connected by a straight line without intersecting any other points.
% The exceptions part is where I make an exception for adjacent points
% that are on the same obstacle.
% The midpoints part is where I tried to handle situations where the starting
% point is on the line between two points.
end % Ends fcn_INTERNAL_calculateIntersectionMatrices

%% fcn_INTERNAL_isLineInsidePolytope
function isInside = fcn_INTERNAL_isLineInsidePolytope(polytopes, xiP, yiP, xiQ, yiQ, crossesNothing, allowEndsInside)
% Finds the lines that run inside a polytope. Only lines that cross no side
% need checking (crossesNothing): such a line is inside a polytope as a
% whole or not at all, so its middle point tells. With allowEndsInside, a line
% that has an end inside the polytope, off its sides, is left out.
%
% isInside: m-by-1 logical, one row per line from (xiP,yiP) to (xiQ,yiQ). All
% lines have the same first point
xMiddle = (xiP + xiQ)/2;
yMiddle = (yiP + yiQ)/2;
hasLength = (xiP~=xiQ) | (yiP~=yiQ); % a point seen from itself is not a line
isInside = false(size(xMiddle));
for ith_poly = 1:length(polytopes)
    toCheck = find(crossesNothing & hasLength & ~isInside);
    if isempty(toCheck)
        break
    end
    xCorners = polytopes(ith_poly).xv;
    yCorners = polytopes(ith_poly).yv;

    % A line along a side is not inside. Obstacles that touch can overlap a
    % hair, since the corners that MapGen makes are rounded. So points this
    % close to a side, compared to the obstacle's size, count as on it.
    tolerance = 1e-4*max(max(xCorners)-min(xCorners), max(yCorners)-min(yCorners));

    % To save time: a line inside this polytope also starts inside it or on
    % it, so if the first point is outside the box around it, go on
    if xiP(1) < min(xCorners)-tolerance || xiP(1) > max(xCorners)+tolerance || ...
            yiP(1) < min(yCorners)-tolerance || yiP(1) > max(yCorners)+tolerance
        continue
    end

    [isIn, isOn] = inpolygon(xMiddle(toCheck), yMiddle(toCheck), xCorners, yCorners);
    for ith_line = toCheck(isIn & ~isOn)'
        isInside(ith_line) = fcn_INTERNAL_distanceToSides(xMiddle(ith_line), yMiddle(ith_line), xCorners, yCorners) > tolerance;
        if isInside(ith_line) && allowEndsInside
            % Neither end is outside, so an end off the sides is inside
            isInside(ith_line) = ...
                fcn_INTERNAL_distanceToSides(xiP(ith_line), yiP(ith_line), xCorners, yCorners) <= tolerance && ...
                fcn_INTERNAL_distanceToSides(xiQ(ith_line), yiQ(ith_line), xCorners, yCorners) <= tolerance;
        end
    end
end
end % Ends fcn_INTERNAL_isLineInsidePolytope

%% fcn_INTERNAL_distanceToSides
function distance = fcn_INTERNAL_distanceToSides(xPoint, yPoint, xCorners, yCorners)
% The distance from one point to the nearest side of a polytope
xSides = xCorners([2:end 1]) - xCorners;
ySides = yCorners([2:end 1]) - yCorners;
xFrom = xPoint - xCorners;
yFrom = yPoint - yCorners;
fractionAlong = min(max((xFrom.*xSides + yFrom.*ySides)./(xSides.^2 + ySides.^2), 0), 1);
distance = min(hypot(xFrom - fractionAlong.*xSides, yFrom - fractionAlong.*ySides));
end % Ends fcn_INTERNAL_distanceToSides
