function [newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
fcn_VGraph_addObstacle(...
vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, varargin)
% fcn_VGraph_addObstacle
%
%   Recalculates the visibility graph after adding a polytope without
%   recalculating the entire visibility graph. Only the lines that the new
%   obstacle could block, and the lines to and from its corners, are
%   checked. This function also recalculates the
%   pointsWithData, startPointData, finishPointData, and polytopes data
%   structures as these are also affected by the addition of an obstacle.
%   See the demo script_demo_VGraph_addObstacle for what changes in the
%   graph.
%
% FORMAT:
%     [newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
%     fcn_VGraph_addObstacle(...
%     vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (isConcave), (figNum))
%
% INPUTS:
%
%     vGraph - nxn matrix, where n is the number of points in pointsWithData
%       a 1 in column i and row j indicates that pointsWithData(i,:) is visible from
%       pointsWithData(j,:).  This matrix is therefore symmetric
%
%     pointsWithData: p-by-5 matrix of all the possible start points
%       the information in the 5 columns is as follows:
%         x-coordinate
%         y-coordinate
%         point id number
%         obstacle id number
%         beginning/ending indication (1 if the point is a beginning or ending
%         point and 0 otherwise)
%         Ex: [x y point_id obs_id beg_end]
%
%     startPointData: 1-by-5 vector with the same info as route for the starting point
%     
%     finishPointData: same as startPointData for the finish point
%     
%     polytopes - the polytope struct array prior to modification EXCLUDING the polytope for additionk
%     
%     polytopeToAdd - struct of the polytope to add
%
%     (optional inputs)
%
%     isConcave: set a 1 if the graph was made with isConcave = 1, for
%         obstacles with a notch. If left blank or set to 0, convex mode is
%         used. To give it, give figNum after it too. A call with figNum
%         right after the required inputs, as before this input existed,
%         still works.
%         Any value but 0, 1 or empty stops with an error, also when
%         figNum is -1: it is probably a figNum given one position too early
%
%     figNum: a figure number to plot results. If set to -1, skips any
%         input checking or debugging, no figures will be generated, and sets
%         up code to maximize speed. As well, if given, this forces the
%         variable types to be displayed as output and as well makes the input
%         check process verbose
%
% OUTPUTS:
%
%     newVGraph: same as the visiblity_matrix input but modified so that the added
%         polytope now affects the visibility.  Note this may have more points than
%         the input matrix as points on the added polytope are now considered as nodes.
%
%     newPointsWithData: same as the pointsWithData input but with points on the added polytope.
%         May be reindexed.
%     
%     newStartPointData: same as startPointData input but reindexed to account for added points
%     
%     newFinishPointData: same as finishPointData input but reindexed to account for added points
%     
%     newPolytopes:  the polytope struct array after modification now including
%         the polytope for addition
%
% DEPENDENCIES:
%
%     fcn_VGraph_clearAndBlockedPoints
%
% EXAMPLES:
%
% See the scripts: 
%
%     script_test_fcn_VGraph_addObstacle
%     script_demo_VGraph_addObstacle
%
% for a full test suite.
%
% Questions or comments? contact sjh6473@psu.edu

% REVISION HISTORY:
% 
% As: fcn_visibility_graph_add_obstacle
% 
% 2024_03
% - first written by Steve Harnett
% 
% As: fcn_Visibility_addObstacle 
% 
% 2025_07_17 - K. Hayes, kxh1031@psu.edu
% - copied to new function from fcn_visibility_graph_add_obstacle to
%   % follow library convention
% 
% 2025_07_31 - K. Hayes
% - fixed formatting and header details
% - added input and debugging capabilities
% 
% 2025_08_01 - K. Hayes
% - moved plotting into function debug section
% 
% 2025_11_03 by Sean Brennan, sbrennan@psu.edu
% - updated variable naming:
%   % * fig_+num to figNum
%   % * visibility_+matrix to visibility+Matrix
%   % * all_+pts to pointsWithData
%   % * start_+new to newStartPointData
%   % * finish_+new to newFinishPointData
%   % * polytopes_+after to newPolytopes
%   % * visib+ilityMatrix_+new to newVisibility+Matrix
%   % * pointsWithData_+new to newPointsWithData
%   % * polytopes_+before to polytopes
%   % * sta+rt to startPointData
%   % * fin+ish to finis+hPointData
%   % * polytope_to+_add to polytopeToAdd
% - staged function to move into Visibility library
%   % * _MAPGEN_ changed to _VGRAPH_
% - fixed bug where start and finish data points not filled correctly
%
% As: fcn_VGraph_addObstacle
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed fcn_Visibility_addObstacle to fcn_VGraph_addObstacle
% - Cleared extra figure command out of Inputs section
% 
% 2025_11_03 by Sean Brennan, sbrennan@psu.edu
% - updated variable naming:
%   % * visibili+tyMatrix to vGraph\
%   % * newVis+ibilityMatrix to newVGraph
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Cleaned up variable naming in all functions
%   % vgra+ph to vGraph
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed bugs that gave a different vGraph than computing it from scratch:
%   % * newPointsWithData now has the same row order as newVGraph, with the
%   %   % start and finish last and their IDs equal to their row numbers
%   % * edges from old points to the added points are now checked
%   % * the diagonal stays 1
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Plot labels no longer name a unit: maps may use any one unit
% - Header points to the demo of this function, not to slides
% - Took out input checks that were commented out
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added the isConcave input. Before, a graph made in concave mode lost its
%   % edges across a notch
% - Faster: checks only the lines that the new obstacle could block, and all
%   % lines from one point in one call
% - Checks the pointsWithData input
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - An isConcave other than 0, 1 or empty gives an error. Before, any other
%   % number turned concave mode on

% TO-DO:
% 2025_11_21 by Sean Brennan, sbrennan@psu.edu
% - (add items here)

%% Debugging and Input checks
% Check if flag_max_speed set. This occurs if the figNum variable input
% argument (varargin) is given a number of -1, which is not a valid figure
% number.
MAX_NARGIN = 8; % The largest Number of argument inputs to the function
flag_max_speed = 0;
if (nargin>=7 && isequal(varargin{end},-1)) % figNum is the last input in both ways to call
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
        narginchk(6,MAX_NARGIN);

        % Check the pointsWithData input, make sure it has 5 columns
        if ~isnumeric(pointsWithData) || ~ismatrix(pointsWithData) || size(pointsWithData,2)~=5 || any(isnan(pointsWithData),'all')
            error('VGraph:addObstacle:badPointsWithData', 'pointsWithData must be an N x 5 matrix of numbers, without NaN.');
        end
    end
end

% The options are (isConcave), (figNum). In the older way to call, figNum
% alone follows the required inputs, so a single option is figNum
isConcave = 0; % Default is convex mode
if 8 == nargin
    temp = varargin{1};
    if ~isempty(temp)
        % This check is always on. A figNum given one position too early,
        % such as -1, would otherwise turn concave mode on without a word
        if ~isequal(temp,0) && ~isequal(temp,1)
            error('VGraph:addObstacle:badIsConcave', ...
                'isConcave must be 0, 1 or empty. If this value was meant as figNum, it is one position too early: give isConcave before it, such as ([]), (-1).');
        end
        isConcave = temp;
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed) && (nargin > 6)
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

%% initialize the modified vGraph, pts, startPointData, and finishPointData to the old values
old_point_count = size(vGraph,2);
newStartPointData = startPointData;
newFinishPointData = finishPointData;

% The start and finish, if given, are the last points in the vGraph. Every
% point before them is a point on an obstacle.
start_and_finish_count = double(~isempty(startPointData)) + double(~isempty(finishPointData));
old_obstacle_point_count = old_point_count - start_and_finish_count;

%% add polytope
newPolytopes = [polytopes, polytopeToAdd]; % append new polytope to polytope struct array


% remake pointsWithData table
new_point_tot = length([polytopeToAdd.xv]); % total number of vertices in the polytopes
beg_end = zeros(1,new_point_tot); % is the point the start/end of an obstacle
curpt = 0;
polytopeToAdd.obs_id = ones(1,new_point_tot)*(max([pointsWithData(:,4); 0])+1); % obs_id is the same for every vertex on a single polytope
beg_end([curpt+1,curpt+new_point_tot]) = 1; % the first and last vertices are marked with 1 and all others are 0
% curpt = curpt+new_point_tot;

obs_id = [polytopeToAdd.obs_id];
addedPointIDs = old_obstacle_point_count + (1:new_point_tot);
addedPointsWithData = [[polytopeToAdd.xv];[polytopeToAdd.yv];addedPointIDs;obs_id;beg_end]'; % all points [x y point_id obs_id beg_end]
% The rows must be in the same order as the new vGraph below: old obstacle
% points, then the added points, then the start and finish
newPointsWithData = [pointsWithData(1:old_obstacle_point_count,:); addedPointsWithData];
% if the user gave a startPointData or finish, reindex it
if ~isempty(newStartPointData)
    newStartPointData = [startPointData(1:2) size(newPointsWithData,1)+1 -1 1];
    newPointsWithData = [newPointsWithData; newStartPointData];
end
if ~isempty(newFinishPointData)
    newFinishPointData = [finishPointData(1:2) size(newPointsWithData,1)+1 -1 2];
    newPointsWithData = [newPointsWithData; newFinishPointData];
end
%% initialize new visibility matrix as block matrix
% the following code inserts the new points on the new polytope into the vGraph such that
% the start and finish are still the last two points in the matrix rather than simply appending
% new points to the end of the vGraph resulting in the start and finish being somewhere in
% the interior of the matrix
% a diagram of what this does is shown below
% old_vGraph =
%   ___________________________________________________________________
%   |  A                             | D                             |
%   |  the original vGraph           | original vGraph               |
%   |  block for points excluding    | block for start and finish    |
%   |  the start and the finish      | relative to other pts         |
%   ___________________________________________________________________
%   | D'                             |  F                            |
%   | original vGraph                |  original vGraph              |
%   | block for start and finish     |  block for start and finish   |
%   | relative to other pts          |  relative to themselves       |
%   ___________________________________________________________________
% new_vGraph =
%   ___________________________________________________________________________________________________
%   |  A                             | B                             | D                             |
%   |  the original vGraph           | block of zeros for new points | original vGraph               |
%   |  block for points excluding    | relative to other pts         | block for start and finish    |
%   |  the start and the finish      | init. to zero until checked   | relative to other pts         |
%   ___________________________________________________________________________________________________
%   |  B'                            | C                             | E                             |
%   |  block of zeros for new points | block for new points relative | block of zeros for new points |
%   |  relative to other pts         | to themselves.  Init. to      | relative to start and finish  |
%   |  init. to zero until checked   | identity until checked        | init. to zero until checked   |
%   ___________________________________________________________________________________________________
%   | D'                             | E'                            |  F                            |
%   | original vGraph                | block of zeros for new points |  original vGraph              |
%   | block for start and finish     | relative to start and finish  |  block for start and finish   |
%   | relative to other pts          | init. to zero until checked   |  relative to themselves       |
%   ___________________________________________________________________________________________________


A = vGraph(1:(old_point_count-start_and_finish_count),1:(old_point_count-start_and_finish_count));
assert(isequal(size(A) ,  [old_point_count - start_and_finish_count, old_point_count - start_and_finish_count]))
B = zeros(old_point_count-start_and_finish_count, new_point_tot);
assert(isequal(size(B) ,  [old_point_count - start_and_finish_count, new_point_tot]))
C = eye(new_point_tot, new_point_tot);
assert(isequal(size(C) ,  [new_point_tot, new_point_tot]))
if start_and_finish_count ~= 0
    D = vGraph(1:end-start_and_finish_count,end-start_and_finish_count+1:end);
    assert(isequal(size(D) ,  [old_point_count - start_and_finish_count, start_and_finish_count]))
    E = zeros(new_point_tot,start_and_finish_count);
    assert(isequal(size(E) ,  [new_point_tot, start_and_finish_count]))
    F = vGraph(end-start_and_finish_count+1:end,end-start_and_finish_count+1:end);
    assert(isequal(size(F) ,  [start_and_finish_count, start_and_finish_count]))
else
    D = [];
    E = [];
    F = [];
end
newVGraph = [A, B, D; B', C, E; D', E', F];
%% block the old edges that the added obstacle crosses
% A line that was blocked stays blocked, and only the added obstacle can
% block one that was clear. So each clear line is checked against that
% obstacle alone, and only if it comes near it.
numNewPoints = size(newVGraph,1);
isAddedPoint = false(numNewPoints,1);
isAddedPoint(addedPointIDs) = true;
for ith_from = find(~isAddedPoint)'
    isToCheck = (newVGraph(ith_from,:)'==1) & ~isAddedPoint & ...
        fcn_INTERNAL_touchesBox(newPointsWithData(ith_from,1:2), newPointsWithData(:,1:2), polytopeToAdd);
    isToCheck(ith_from) = false; % every point sees itself
    toCheck = find(isToCheck);
    if ~isempty(toCheck)
        [~,~,~,~,~,num_int] = fcn_VGraph_clearAndBlockedPoints(polytopeToAdd, ...
            newPointsWithData(ith_from,:), newPointsWithData(toCheck,:), (isConcave), (-1));
        newVGraph(ith_from,toCheck(num_int~=0)) = 0;
    end
end

%% find the edges of the added obstacle's corners
% These lines can be blocked by any obstacle. If one point sees another, the
% other sees it too, so each line is checked once and written in both places.
for ith_from = addedPointIDs
    [~,~,~,~,~,num_int] = fcn_VGraph_clearAndBlockedPoints(newPolytopes, ...
        newPointsWithData(ith_from,:), newPointsWithData, (isConcave), (-1));
    newVGraph(ith_from,:) = (num_int==0)';
    newVGraph(:,ith_from) = (num_int==0);
    newVGraph(ith_from,ith_from) = 1; % every point sees itself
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
    figure(figNum)
    hold on

    % Plot old map
    subplot(1,2,1)
    title('Previous map')
    fcn_MapGen_plotPolytopes(polytopes,'b',[1 0 0 0 0.5],figNum);
    box on
    xlabel('x')
    ylabel('y')
     % Plot new vGraph
    for i = 1:size(vGraph,1)
        for j = 1:size(vGraph,1)
            if vGraph(i,j) == 1
                plot([pointsWithData(i,1),pointsWithData(j,1)],[pointsWithData(i,2),pointsWithData(j,2)],'-g')
            end
        end
    end
  
    % Plot revised map
    subplot(1,2,2)
    title('Updated map')
    fcn_MapGen_plotPolytopes(newPolytopes,'b',[1 0 0 0 0.5],figNum);
    fcn_MapGen_plotPolytopes(polytopeToAdd,'y',[1 0 0 0 0.5],figNum);
    box on
    xlabel('x')
    ylabel('y')
       
    % Plot new vGraph
    for i = 1:size(newVGraph,1)
        for j = 1:size(newVGraph,1)
            if newVGraph(i,j) == 1
                plot([newPointsWithData(i,1),newPointsWithData(j,1)],[newPointsWithData(i,2),newPointsWithData(j,2)],'-g')
            end
        end
    end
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

%% fcn_INTERNAL_touchesBox
function touchesBox = fcn_INTERNAL_touchesBox(fromXY, toXY, obstacle)
% A quick test: which lines, from one point to each row of toXY, could touch
% the obstacle? A line whose own box (its smallest and largest x and y) is
% apart from the box around the obstacle cannot.
boxSmallest = [min(obstacle.xv) min(obstacle.yv)];
boxLargest  = [max(obstacle.xv) max(obstacle.yv)];
touchesBox = all(min(fromXY, toXY) <= boxLargest & max(fromXY, toXY) >= boxSmallest, 2);
end % Ends fcn_INTERNAL_touchesBox
