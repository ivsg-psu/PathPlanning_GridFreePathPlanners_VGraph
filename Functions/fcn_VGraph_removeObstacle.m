function [newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
fcn_VGraph_removeObstacle(...
vGraph, pointsWithData, startPointData, finishPointData, polytopes, indexOfPolytopeForRemoval, varargin)
% fcn_VGraph_removeObstacle
%   recalculates the visibility graph after deleting a polytope without
%   recalculating the entire visibility graph. Only the lines that the
%   removed obstacle could have blocked are checked. This function also
%   recalculates the
%   pointsWithData, startPointData, finishPointData, and polytopes data
%   structures as these are also affected by the removal of an obstacle.
% 
%   See the demo script_demo_VGraph_removeObstacle for what changes in the
%   graph.
%
% FORMAT:
%
% [newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
%     fcn_VGraph_removeObstacle(...
%     vGraph, pointsWithData, startPointData, finishPointData, polytopes, indexOfPolytopeForRemoval, (isConcave), (figNum))
%
% INPUTS:
%
%     vGraph: nxn matrix, where n is the number of points in pointsWithData
%       a 1 in column i and row j indicates that pointsWithData(i,:) is visible from
%       pointsWithData(j,:).  This matrix is therefore symmetric
%     
%     pointsWithData: p-by-5 matrix of all the polytope points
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
%     finishPointData: same as startPointData for the finishPointData point
%
%     polytopes: the polytope struct array prior to modification INCLUDING the polytope for removal
%     
%     indexOfPolytopeForRemoval: the index of the polytope to be removed in the polytopes struct array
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
%     newVGraph: same as the visiblity_matrix input but modified so that the removed
%         removed polytope no longer affects the visibility.  Note this may have fewer points than
%         the input matrix as points on the removed polytope are deleted.
%
%     newPointsWithData: same as the pointsWithData input but with points on the removed polytope deleted.
%         The point IDs and obstacle IDs are renumbered: a point's obstacle ID is the index of its
%         polytope in newPolytopes
%
%     newStartPointData: same as startPointData input but reindexed to account for removed points
%     
%     newFinishPointData: same as finishPointData input but reindexed to account for removed points
%     
%     newPolytopes:  the polytope struct array after modification no longer including
%         the polytope for removal
%
% DEPENDENCIES:
%     fcn_VGraph_clearAndBlockedPoints
%
% EXAMPLES:
%
% See the scripts: 
%
%     script_test_fcn_VGraph_removeObstacle and 
%     script_demo_VGraph_removeObstacle
%
% for a full test suite.
%
% Questions or comments? contact sjh6473@psu.edu

% REVISION HISTORY:
%
% As: fcn_visibility_graph_remove_obstacle
% 
% 2024_03
% - first written by Steve Harnett
%
% As: fcn_Visibility_removeObstacle
% 
% 2025_07_17 - K. Hayes, kxh1031@psu.edu
% - copied to new function from fcn_visibility_graph_remove_obstacle
%   % to follow library convention
% 
% 2025_07_31 - K. Hayes
% - updated function formatting and header
% - added input and debug checks
% 
% 2025_08_04 - K. Hayes
% - added debug plotting
% 
% 2025_11_03 by Sean Brennan, sbrennan@psu.edu
% - updated variable naming:
%   % * fig+_num to figNum
%   % * vis+ibility_matrix to visi+bilityMatrix
%   % * all+_pts to pointsWithData
%   % * sta+rt_new to newStartPointData
%   % * fin+ish_new to newFinishPointData
%   % * ne+wPolytopes to newPolytopes
%   % * vi+sibilityMatrix_new to newV+isibilityMatrix
%   % * poi+ntsWithData_new to newPointsWithData
%   % * pol+ytopes to polytopes
%   % * sta+rt to startPointData
%   % * fin+ish to finishPointData
%   % * idx_o+f_polytope_for_removal to indexOfPolytopeForRemoval
% - staged function to move into Visibility library
%   % * _MAP+GEN_ changed to _VGRAPH_
%
% As: fcn_VGraph_removeObstacle
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed fcn_Visibility_removeObstacle to fcn_VGraph_removeObstacle
% 
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history in all functions
% - Cleaned up variable naming in all functions
%   % vis+ibilityMatrix to vGraph
%   % newVi+sibilityMatrix to newVGraph
%   % vgra+ph to vGraph
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed bug where points were chosen by x and by y separately, which
%   % missed some points of the removed obstacle, or removed points of
%   % another obstacle with the same x or y
% - Fixed bug where the obstacle IDs in newPointsWithData kept their old
%   % values, and no longer matched the order of newPolytopes
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Input checks use MATLAB's own functions, not
%   % fcn_DebugTools_checkInputsToFunctions
% - Plot labels no longer name a unit: maps may use any one unit
% - Header points to the demo of this function, not to slides
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added the isConcave input. Before, a graph made in concave mode did not
%   % get back its edges across a notch
% - Faster: checks only the lines that the removed obstacle could have
%   % blocked, and all lines from one point in one call
% - Removing the only obstacle works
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
        if ~isnumeric(pointsWithData) || ~ismatrix(pointsWithData) || isempty(pointsWithData) || size(pointsWithData,2)~=5 || any(isnan(pointsWithData),'all')
            error('VGraph:removeObstacle:badPointsWithData', 'pointsWithData must be an N x 5 matrix of numbers, without NaN.');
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
            error('VGraph:removeObstacle:badIsConcave', ...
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
newVGraph = vGraph;
newPointsWithData = pointsWithData;
newStartPointData = startPointData;
newFinishPointData = finishPointData;

%% remove polytope from vGraph and pointsWithData
polytope_of_interest = polytopes(indexOfPolytopeForRemoval); % get polytope for removal
polytope_vertices = [[polytope_of_interest.xv]',[polytope_of_interest.yv]'];

% delete polytope
newPolytopes = polytopes;
newPolytopes(indexOfPolytopeForRemoval) = [];
% find the verts of that polytope in pointsWithData table
% A point matches only if its x and y both match the same vertex. Another
% obstacle can touch this one and share some vertices, so the obstacle ID
% with the most matches is the one to remove. (The index of the polytope is
% not used as the ID: in a points table from an older version of this
% function, the two can differ.)
isMatchingPoint = ismember(pointsWithData(:,1:2), polytope_vertices, 'rows') & pointsWithData(:,4)>0;
obstacleIDForRemoval = mode(pointsWithData(isMatchingPoint,4));
idx_of_points_on_polytope = find(pointsWithData(:,4)==obstacleIDForRemoval);
NtoDelete = length(idx_of_points_on_polytope);
% vGraph edges that start or end on this obstacle should be removed
newVGraph(idx_of_points_on_polytope,:) = [];
newVGraph(:,idx_of_points_on_polytope) = [];
% remove points on that polytope from pointsWithData table
newPointsWithData(idx_of_points_on_polytope,:) = [];
% size of vGraph has now changed so points need to be re-indexed
% reindex pointsWithData, start, and finish
num_pts_after_removal = size(newPointsWithData,1);
newPointsWithData(:,3) = (1:num_pts_after_removal)';
% The polytopes after the removed one moved down one place in newPolytopes,
% so their obstacle IDs do too. Other functions use the ID as an index into
% the polytopes.
isLaterObstacle = newPointsWithData(:,4)>obstacleIDForRemoval;
newPointsWithData(isLaterObstacle,4) = newPointsWithData(isLaterObstacle,4) - 1;

% if the user gave a startPointData or finishPointData, reindex it
if ~isempty(startPointData)
    newStartPointData(3) = startPointData(3)-NtoDelete;
end
if ~isempty(finishPointData)
    newFinishPointData(3) = finishPointData(3)-NtoDelete;
end

%% open the edges that only the removed obstacle blocked
% A line that was clear stays clear. A line that was blocked can open only if
% it came near the removed obstacle, so only those are checked again.
for ith_from = 1:num_pts_after_removal
    isToCheck = (newVGraph(ith_from,:)'==0) & ...
        fcn_INTERNAL_touchesBox(newPointsWithData(ith_from,1:2), newPointsWithData(:,1:2), polytope_of_interest);
    toCheck = find(isToCheck);
    if isempty(newPolytopes)
        newVGraph(ith_from,toCheck) = 1; % no obstacle is left to block a line
    elseif ~isempty(toCheck)
        [~,~,~,~,~,num_int] = fcn_VGraph_clearAndBlockedPoints(newPolytopes, ...
            newPointsWithData(ith_from,:), newPointsWithData(toCheck,:), (isConcave), (-1));
        newVGraph(ith_from,toCheck(num_int==0)) = 1;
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
