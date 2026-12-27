function [currentObstacleID, selfBlockedCost, pointsWithDataBlockedBySelf] = ...
    fcn_VGraph_selfBlockedPoints(polytopes, testPointData, pointsWithData, varargin)
% fcn_VGraph_selfBlockedPoints
%
% determines the points blocked by the obstacle containing testPointData
%
% FORMAT:
%
% [currentObstacleID, selfBlockedCost, pointsWithDataBlockedBySelf] = ...
% fcn_VGraph_selfBlockedPoints(polytopes, testPointData, pointsWithData, (isConcave), (figNum))
%
% INPUTS:
%
%   polytopes: a 1-by-n seven field structure of shrunken polytopes,
%       where n <= number of polytopes with fields:
%           vertices: a m+1-by-2 matrix of xy points with row1 = rowm+1, where m is
%           the number of the individual polytope vertices
%           xv: a 1-by-m vector of vertice x-coordinates
%           yv: a 1-by-m vector of vertice y-coordinates
%           distances: a 1-by-m vector of perimeter distances from one point to the
%           next point, distances(i) = distance from vertices(i) to vertices(i+1)
%           mean: centroid xy coordinate of the polytope
%           area: area of the polytope
%   
%   testPointData: the 1x5 array representing the current point, expected to be a vertex of a polytope
% 
%   pointsWithData: p-by-5 matrix of all the points except start and finish
%
%   (optional inputs)
%
%   isConcave: set a 1 for an obstacle with a notch: corners seen across the
%       notch are then not blocked. If left blank or set to 0, every corner
%       but the two neighbors is blocked, which is right for convex
%       obstacles. To give it, give figNum after it too. A call with figNum
%       right after the required inputs, as before this input existed, still
%       works.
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
%   currentObstacleID: obstacle ID of the polytope that testPointData is a vertex of
%
%   selfBlockedCost: polytope traversal scaling of the polytope the testPointData is a vertex of
% 
%   pointsWithDataBlockedBySelf: the other vertices on the polytope that testPointData is a vertex of
%       that cannot be seen from testPointData (i.e. neither neighboring vertex which would be visible
%       by looking down the side of a convex polytope)
%
% DEPENDENCIES:
%
% fcn_VGraph_clearAndBlockedPoints
% fcn_MapGen_plotPolytopes
%
% EXAMPLES:
%
% For additional examples, see:
%    script_test_fcn_VGraph_selfBlockedPoints
%    See also the implementation of this in the through planner in
%    fcn_BoundedAStar_AstarBounded.
%
% This function was written in 2022_05 by Steve Harentt
% Questions or comments? sjh6473@psu.edu
%

% REVISION HISTORY:
%
% 2025_07_17 - K. Hayes, kxh1031@psu.edu
% - copied to new function from fcn_visibility_self_blocked_pts to
%   follow library convention
% 
% 2025_07_31 - K. Hayes
% - reformatted function and updated header
% - added input and debug capabilities
% 
% 2025_08_05 - K. Hayes
% - added plotting capabilities to fcn debug section
% 
% 2025_11_03 by Sean Brennan, sbrennan@psu.edu
% - cleaned up variable naming:
%   % * all+_pts to pointsWithData
%   % * cur+_pt to testPointData
%   % * cur+_obs_id to currentObstacleID
%   % * fi+g_num to figNum
%   % * sel+f_blocked_cost to selfBlockedCost
%   % pts_b+locked_by_self to pointsWithDataBlockedBySelf
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Changed global flags from _MAPGEN_ to _VGRAPH_
%
% As: fcn_VGraph_selfBlockedPoints
%
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed fcn_Visibility_selfBlockedPoints to fcn_VGraph_selfBlockedPoints
% - Cleared extra figure command out of Inputs section
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Input checks use MATLAB's own functions, not
%   % fcn_DebugTools_checkInputsToFunctions
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added the isConcave input, for obstacles with a notch
% - Simplified how the two neighbors are found
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Plot labels name no unit: plotting the polytopes had put one back
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - An isConcave other than 0, 1 or empty gives an error. Before, any other
%   % number turned concave mode on

% TO-DO:
% 2025_11_03 by Sean Brennan, sbrennan@psu.edu
% - (add items here)


%% Debugging and Input checks
% Check if flag_max_speed set. This occurs if the figNum variable input
% argument (varargin) is given a number of -1, which is not a valid figure
% number.
MAX_NARGIN = 5; % The largest Number of argument inputs to the function
flag_max_speed = 0;
if (nargin>=4 && isequal(varargin{end},-1)) % figNum is the last input in both ways to call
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

        % Check the testPointData input, make sure it has 5 columns
        if ~isnumeric(testPointData) || ~ismatrix(testPointData) || isempty(testPointData) || size(testPointData,2)~=5 || any(isnan(testPointData),'all')
            error('VGraph:selfBlockedPoints:badTestPointData', 'testPointData must be an N x 5 matrix of numbers, without NaN.');
        end

        % Check the pointsWithData input, make sure it has 5 columns
        if ~isnumeric(pointsWithData) || ~ismatrix(pointsWithData) || isempty(pointsWithData) || size(pointsWithData,2)~=5 || any(isnan(pointsWithData),'all')
            error('VGraph:selfBlockedPoints:badPointsWithData', 'pointsWithData must be an N x 5 matrix of numbers, without NaN.');
        end

    end
end

% The options are (isConcave), (figNum). In the older way to call, figNum
% alone follows the required inputs, so a single option is figNum
isConcave = 0; % Default is convex mode
if 5 == nargin
    temp = varargin{1};
    if ~isempty(temp)
        % This check is always on. A figNum given one position too early,
        % such as -1, would otherwise turn concave mode on without a word
        if ~isequal(temp,0) && ~isequal(temp,1)
            error('VGraph:selfBlockedPoints:badIsConcave', ...
                'isConcave must be 0, 1 or empty. If this value was meant as figNum, it is one position too early: give isConcave before it, such as ([]), (-1).');
        end
        isConcave = temp;
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed) && (nargin > 3)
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

currentObstacleID = testPointData(4);
if currentObstacleID == -1
    % this isn't on any polytope
    pointsWithDataBlockedBySelf = [];
    selfBlockedCost = 0;
    return
end

% find points with current point's obstacle id
[row, ~] = find(pointsWithData(:,4)==currentObstacleID);
pts_on_cur_poly = pointsWithData(row(1):row(end),:);

% find polytope that current point is on
cur_poly = polytopes(currentObstacleID);

% check that the testPointData is indeed a vertex of cur_poly
assert(ismember(testPointData(1),cur_poly.xv))
assert(ismember(testPointData(2),cur_poly.yv))


% find testPointData's position in vertices
[~,testPointData_indx]=ismember(testPointData,pts_on_cur_poly,'rows');

numCorners = size(pts_on_cur_poly,1);
isBlockedBySelf = true(numCorners,1);
if isConcave
    % Which corners does this obstacle, on its own, hide?
    [~,~,~,~,~,num_int] = fcn_VGraph_clearAndBlockedPoints(cur_poly, testPointData, pts_on_cur_poly, (isConcave), (-1));
    isBlockedBySelf = num_int~=0;
else
    % All but the two neighbors. The first and the last corner are neighbors
    isBlockedBySelf(mod(testPointData_indx-2, numCorners)+1) = false;
    isBlockedBySelf(mod(testPointData_indx,   numCorners)+1) = false;
end
isBlockedBySelf(testPointData_indx) = false; % the point itself
pointsWithDataBlockedBySelf = pts_on_cur_poly(isBlockedBySelf,:);
selfBlockedCost = cur_poly.cost;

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
    figure(figNum)
    hold on
    
    % Plot current polytope
    plotFormat.Color = 'blue';
    plotFormat.LineWidth = 2;
    plotFormat.DisplayName = 'Current Polytope';

    legend('Interpreter','none','Location','best');
    h_polytopes = fcn_MapGen_plotPolytopes(polytopes(currentObstacleID),plotFormat,[1 0 0 1 0.5],(figNum));
    set(h_polytopes, 'DisplayName','Polytopes')
    
    % Plot current point
    plot(testPointData(1),testPointData(2),'gx','MarkerSize',15,'LineWidth',2,'DisplayName','Current point')

    % Plot blocked points
    plot(pointsWithDataBlockedBySelf(:,1),pointsWithDataBlockedBySelf(:,2),'rx','MarkerSize',15,'LineWidth',2,'DisplayName','Self-blocked points');
    xlabel('x'); % plotting the polytopes writes a unit there
    ylabel('y');

end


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
