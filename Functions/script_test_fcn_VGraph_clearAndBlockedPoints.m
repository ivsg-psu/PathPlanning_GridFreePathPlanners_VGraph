% script_test_fcn_VGraph_clearAndBlockedPoints

% a basic test of calculation of clear and blocked points for visibility
% graph creation

% REVISION HISTORY:
%
% (In BoundedAStar)
% 
% As: script_test_fcn_Visibility_clearAndBlockedPoints
% 
% 2025_07_25 - K. Hayes, kxh1031@psu.edu
% - first write of script, code taken from example originally in
%   % fcn_visibility_clear_and_blocked_points
% 
% 2025_08_01 - K. Hayes
% - cleaning and reformatting of script
% - moved plotting capabilities into fcn debug options
% 
% (In Visibility Graph)
% 
% 2025_10_30 by Sean Brennan, sbrennan@psu.edu
% - set up fast mode tests
% - improved figure captions a bit
%
% As: script_test_fcn_VGraph_clearAndBlockedPoints
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed script_test_fcn_Visibility_clearAndBlockedPoints to script_test_fcn_VGraph_clearAndBlockedPoints
% - Cleared extra figure command out of Inputs section
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added BUG cases 90001 to 90003: start and finish on a clear map
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added TEST case 20901: inputs of the wrong kind are rejected
% - Checks that a case's own figure has a plot, not that it is the current
%   % figure, which fails at random in hidden runs
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added BUG case 90004: in concave mode, lines inside an obstacle are
%   % blocked
% - Added BUG cases 90005 and 90007: in convex mode too, where obstacles touch
% - Added BUG case 90006: a map without any obstacle
% - Added TEST case 20921: a start inside an obstacle
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Test of a wrong isConcave

% TO-DO:
% 2025_11_21 by Sean Brennan, sbrennan@psu.edu
% - (add items here)

%% Set up the workspace
close all

%% Code demos start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 1

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: find clear and blocked edges of polytopes in a map
figNum = 10001;
titleString = sprintf('DEMO case: find clear and blocked edges of polytopes in a map');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Create polytope field
polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 100],[], ([100 100]), (-1));

% Trim polytopes on edge of boundary
trim_polytopes = fcn_MapGen_polytopesDeleteByAABB( polytopes, [0.1 0.1 99.9 99.9], (-1));

% Shrink polytopes to form obstacle field
shrunk_polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes, 2.5, (-1));

% Get x and y coordinates of each polytope
xvert = [shrunk_polytopes.xv];
yvert = [shrunk_polytopes.yv];
point_tot = length(xvert);

% Create start and finish points
start = [0 50 point_tot+1 -1 0];
finish = [[100; xvert'] [50; yvert'] [point_tot+2; (1:point_tot)'] [0; ones(point_tot,1)] [0; zeros(point_tot,1)]];

% Call function to determine clear and blocked points
isConcave = [];
[clear_pts,blocked_pts]=fcn_VGraph_clearAndBlockedPoints(shrunk_polytopes,start,finish,(isConcave),(figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(clear_pts));
assert(isnumeric(blocked_pts));

% Check variable sizes
Npolys = 100;
assert(isequal(Npolys,length(polytopes))); 

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));


%% Test cases start here. These are very simple, usually trivial
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  _______ ______  _____ _______ _____
% |__   __|  ____|/ ____|__   __/ ____|
%    | |  | |__  | (___    | | | (___
%    | |  |  __|  \___ \   | |  \___ \
%    | |  | |____ ____) |  | |  ____) |
%    |_|  |______|_____/   |_| |_____/
%
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=TESTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST mode cases\n');

%% TEST case: zero gap between polytopes
figNum = 20001;
titleString = sprintf('TEST case: zero gap between polytopes');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;


%% Fast Mode Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 8

close all;
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic example - NO FIGURE
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
figure(figNum); close(figNum);

% Create polytope field
polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 100],[], ([100 100]), (-1));

% Trim polytopes on edge of boundary
trim_polytopes = fcn_MapGen_polytopesDeleteByAABB( polytopes, [0.1 0.1 99.9 99.9], (-1));

% Shrink polytopes to form obstacle field
shrunk_polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes, 2.5, (-1));

% Get x and y coordinates of each polytope
xvert = [shrunk_polytopes.xv];
yvert = [shrunk_polytopes.yv];
point_tot = length(xvert);

% Create start and finish points
start = [0 50 point_tot+1 -1 0];
finish = [[100; xvert'] [50; yvert'] [point_tot+2; (1:point_tot)'] [0; ones(point_tot,1)] [0; zeros(point_tot,1)]];

% Call function to determine clear and blocked points
isConcave = [];
[clear_pts,blocked_pts]=fcn_VGraph_clearAndBlockedPoints(shrunk_polytopes,start,finish,(isConcave),([]));

% Check variable types
assert(isnumeric(clear_pts));
assert(isnumeric(blocked_pts));

% Check variable sizes
Npolys = 100;
assert(isequal(Npolys,length(polytopes))); 


% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

% Create polytope field
polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 100],[], ([100 100]), (-1));

% Trim polytopes on edge of boundary
trim_polytopes = fcn_MapGen_polytopesDeleteByAABB( polytopes, [0.1 0.1 99.9 99.9], (-1));

% Shrink polytopes to form obstacle field
shrunk_polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes, 2.5, (-1));

% Get x and y coordinates of each polytope
xvert = [shrunk_polytopes.xv];
yvert = [shrunk_polytopes.yv];
point_tot = length(xvert);

% Create start and finish points
start = [0 50 point_tot+1 -1 0];
finish = [[100; xvert'] [50; yvert'] [point_tot+2; (1:point_tot)'] [0; ones(point_tot,1)] [0; zeros(point_tot,1)]];

% Call function to determine clear and blocked points
isConcave = [];
[clear_pts,blocked_pts]=fcn_VGraph_clearAndBlockedPoints(shrunk_polytopes,start,finish,(isConcave),(-1));

% Check variable types
assert(isnumeric(clear_pts));
assert(isnumeric(blocked_pts));

% Check variable sizes
Npolys = 100;
assert(isequal(Npolys,length(polytopes))); 


% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

% Load some test data 
% Create polytope field
polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 100],[], ([100 100]), (-1));

% Trim polytopes on edge of boundary
trim_polytopes = fcn_MapGen_polytopesDeleteByAABB( polytopes, [0.1 0.1 99.9 99.9], (-1));

% Shrink polytopes to form obstacle field
shrunk_polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes, 2.5, (-1));

% Get x and y coordinates of each polytope
xvert = [shrunk_polytopes.xv];
yvert = [shrunk_polytopes.yv];
point_tot = length(xvert);

% Create start and finish points
start = [0 50 point_tot+1 -1 0];
finish = [[100; xvert'] [50; yvert'] [point_tot+2; (1:point_tot)'] [0; ones(point_tot,1)] [0; zeros(point_tot,1)]];

% Call function to determine clear and blocked points
isConcave = [];

Niterations = 50;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations
    % Call the function
    [clear_pts,blocked_pts]=fcn_VGraph_clearAndBlockedPoints(shrunk_polytopes,start,finish,(isConcave),([]));


end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations
    % Call the function
    [clear_pts,blocked_pts]=fcn_VGraph_clearAndBlockedPoints(shrunk_polytopes,start,finish,(isConcave),(-1));


end
fast_method = toc;

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

% Plot results as bar chart
figure(373737);
clf;
hold on;

X = categorical({'Normal mode','Fast mode'});
X = reordercats(X,{'Normal mode','Fast mode'}); % Forces bars to appear in this exact order, not alphabetized
Y = [slow_method fast_method ]*1000/Niterations;
bar(X,Y)
ylabel('Execution time (Milliseconds)')


% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% BUG cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% All bug case figures start with the number 9

% close all;

%% BUG case: start and finish see each other on a clear map
% Start and finish both have obstacle ID -1, and their codes are 1 and 2.
% Convex mode used to treat them as two points of one obstacle and block
% them from each other, even with nothing between them.
figNum = 90001;
fprintf(1,'Figure: %.0f: BUG case, start and finish on a clear map\n',figNum);

% One square, well away from the line from start to finish
square.vertices = [0 10; 1 10; 1 11; 0 11; 0 10];
square.xv = [0 1 1 0];
square.yv = [10 10 11 11];

startPointData  = [0 0   5 -1 1]; % [x y point_id obs_id beg_end]
finishPointData = [5 0.3 6 -1 2];

for isConcave = [0 1]
    [clear_pts, blocked_pts, D] = fcn_VGraph_clearAndBlockedPoints(square, startPointData, finishPointData, (isConcave), (-1));
    assert(isequal(clear_pts, finishPointData));
    assert(isempty(blocked_pts));
    assert(all(D==0,'all'));

    % The other way around
    clear_pts = fcn_VGraph_clearAndBlockedPoints(square, finishPointData, startPointData, (isConcave), (-1));
    assert(isequal(clear_pts, startPointData));
end

%% BUG case: an obstacle between start and finish still blocks them
figNum = 90002;
fprintf(1,'Figure: %.0f: BUG case, obstacle between start and finish\n',figNum);

square.vertices = [2 -1; 3 -1; 3 1; 2 1; 2 -1];
square.xv = [2 3 3 2];
square.yv = [-1 -1 1 1];

startPointData  = [0 0   5 -1 1];
finishPointData = [5 0.3 6 -1 2];

for isConcave = [0 1]
    clear_pts = fcn_VGraph_clearAndBlockedPoints(square, startPointData, finishPointData, (isConcave), (-1));
    assert(isempty(clear_pts));
end

%% BUG case: convex mode still blocks opposite corners of one obstacle
figNum = 90003;
fprintf(1,'Figure: %.0f: BUG case, corners of one obstacle\n',figNum);

square.vertices = [0 0; 1 0; 1 1; 0 1; 0 0];
square.xv = [0 1 1 0];
square.yv = [0 0 1 1];
corners = [0 0 1 1 1; 1 0 2 1 0; 1 1 3 1 0; 0 1 4 1 2];

% From corner 1: corners 2 and 4 are its neighbors, corner 3 is opposite
isConcave = 0;
clear_pts = fcn_VGraph_clearAndBlockedPoints(square, corners(1,:), corners(2:4,:), (isConcave), (-1));
assert(isequal(clear_pts(:,3), [2; 4]));

%% BUG case: convex mode blocks lines through an obstacle that touches another
figNum = 90005;
fprintf(1,'Figure: %.0f: BUG case, lines through a touching obstacle\n',figNum);

%   4-----3 8-----7
%   |      |      |        two squares that touch along x = 2: corners 2 and
%   1-----2 5-----6        5 are at (2,0), corners 3 and 8 at (2,2)
clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [2 0; 4 0; 4 2; 2 2; 2 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
corners = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);

% From corner 3 at (2,2), by hand: the lines along a side are clear. Those to
% corner 1 and to corner 6 run through a square, though corner 6 is not on the
% obstacle of corner 3
for isConcave = [0 1]
    clear_pts = fcn_VGraph_clearAndBlockedPoints(polytopes, corners(3,:), corners([1 2 4:8],:), (isConcave), (-1));
    assert(isequal(clear_pts(:,3), [2; 4; 5; 7; 8]));
end

%% BUG case: a map without any obstacle
figNum = 90006;
fprintf(1,'Figure: %.0f: BUG case, a map without any obstacle\n',figNum);

% Every point sees every other, whichever way "no obstacle" is written, for
% one end point and for several
start = [0 0 1 -1 1];
finishes = [1 0 2 -1 0; 1 2 3 -1 0; 4 4 4 -1 2];
square = struct('xv', [0 1 1 0], 'yv', [0 0 1 1]);
for noObstacles = {[], square([])}
    for isConcave = [0 1]
        for numFinishes = [1 3]
            [clear_pts, blocked_pts, ~, ~, ~, num_int] = fcn_VGraph_clearAndBlockedPoints(noObstacles{1}, start, finishes(1:numFinishes,:), (isConcave), (-1));
            assert(isequal(clear_pts, finishes(1:numFinishes,:)));
            assert(isempty(blocked_pts));
            assert(isequal(num_int, zeros(numFinishes,1)));
        end
    end
end

% It can be plotted, too
figure(figNum); clf;
clear_pts = fcn_VGraph_clearAndBlockedPoints([], start, finishes, ([]), (figNum));
assert(isequal(clear_pts, finishes));
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% BUG case: convex mode blocks a line to the corner of an obstacle that touches at that corner only
figNum = 90007;
fprintf(1,'Figure: %.0f: BUG case, obstacles that touch at a corner only\n',figNum);

% Found by AStar. Two squares share the corner (1,1). The line is the
% diagonal of the first one, and its end has the obstacle ID of the second
clear polytopes
polytopes(1).xv = [0 1 1 0];
polytopes(1).yv = [0 0 1 1];
polytopes(2).xv = [1 2 2 1];
polytopes(2).yv = [1 1 2 2];
for isConcave = [0 1]
    clear_pts = fcn_VGraph_clearAndBlockedPoints(polytopes, [0 0 1 1 1], [1 1 5 2 1], (isConcave), (-1));
    assert(isempty(clear_pts));
end

%% TEST case: in convex mode, a point inside an obstacle still sees its corners
figNum = 20921;
fprintf(1,'Figure: %.0f: TEST case, a start inside an obstacle\n',figNum);

% The bounded A-star planner of BoundedAStar relies on this: a path may start
% inside an obstacle, and leave it by a corner
square.vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
square.xv = [0 2 2 0];
square.yv = [0 0 2 2];
corners = [0 0 1 1 1; 2 0 2 1 0; 2 2 3 1 0; 0 2 4 1 2];
start = [0.7 0.9 5 -1 1];
isConcave = 0;
clear_pts = fcn_VGraph_clearAndBlockedPoints(square, start, corners, (isConcave), (-1));
assert(isequal(clear_pts(:,3), [1; 2; 3; 4]));
isConcave = 1;
clear_pts = fcn_VGraph_clearAndBlockedPoints(square, start, corners, (isConcave), (-1));
assert(isempty(clear_pts));

%% BUG case: concave mode blocks lines inside an obstacle
figNum = 90004;
fprintf(1,'Figure: %.0f: BUG case, lines inside a U shape\n',figNum);

%          10
%   8---7      4---3
%   |   |  9   |   |       corner 1 is at (0,0), corner 2 at (6,0)
%   |   6------5   |       the notch goes from x = 2 to 4, down to y = 2
%   1--------------2
clear polytopes
polytopes(1).vertices = [0 0; 6 0; 6 4; 4 4; 4 2; 2 2; 2 4; 0 4; 0 0];
flagIsNonConvex = 1;
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes, (flagIsNonConvex));
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [3 3], [3 6], -1);

% By hand: what each point sees, apart from itself. Before the fix, the lines
% inside the U (such as 1 to 5, and 2 to 4) were called clear too.
seenByHand = {...
    [2 8]; [1 3]; [2 4 10]; [3 5 6 7 9 10]; [4 6 7 9 10]; ...
    [4 5 7 9 10]; [4 5 6 8 9 10]; [1 7 10]; [4 5 6 7 10]; [3 4 5 6 7 8 9]};

isConcave = 1;
for ith_from = 1:10
    otherPoints = pointsWithData([1:ith_from-1, ith_from+1:10],:);
    [clear_pts, blocked_pts, D, ~, ~, num_int] = fcn_VGraph_clearAndBlockedPoints(...
        polytopes, pointsWithData(ith_from,:), otherPoints, (isConcave), (-1));
    assert(isequal(clear_pts(:,3)', seenByHand{ith_from}));

    % The other outputs say the same
    assert(isequal(blocked_pts(:,3)', setdiff(otherPoints(:,3)', seenByHand{ith_from})));
    assert(isequal(num_int, sum(D,2)));
    assert(isequal(num_int==0, ismember(otherPoints(:,3), seenByHand{ith_from}')));
end

% A line from a point to itself is not inside anything
clear_pts = fcn_VGraph_clearAndBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData(1,:), (isConcave), (-1));
assert(isequal(clear_pts, pointsWithData(1,:)));

%% TEST case: inputs of the wrong kind give this function's own error
figNum = 20901;
fprintf(1,'Figure: %.0f: TEST case, inputs of the wrong kind\n',figNum);

square.vertices = [0 0; 1 0; 1 1; 0 1; 0 0];
square.xv = [0 1 1 0];
square.yv = [0 0 1 1];
square.cost = 0.4;
goodPoints = [0 0 1 1 1; 1 0 2 1 0; 1 1 3 1 0; 0 1 4 1 2]; % [x y point_id obs_id beg_end]

% Each row: bad inputs, a call that uses one of them, and the error it must give
cases = {...
    {goodPoints(:,1:4), [goodPoints goodPoints(:,1)], nan(4,5), zeros(0,5), num2cell(goodPoints), goodPoints>0, 'text'}, ...
    @(badInput) fcn_VGraph_clearAndBlockedPoints(square, badInput, goodPoints), ...
    'VGraph:clearAndBlockedPoints:badStart';...
    {goodPoints(:,1:4), [goodPoints goodPoints(:,1)], nan(4,5), zeros(0,5), num2cell(goodPoints), goodPoints>0, 'text'}, ...
    @(badInput) fcn_VGraph_clearAndBlockedPoints(square, goodPoints(1,:), badInput), ...
    'VGraph:clearAndBlockedPoints:badFinish'};

% For automatic testing only: turn the input checks on, and put the setting back afterward
oldCheckFlag = getenv('MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS');
oldDebugFlag = getenv('MATLABFLAG_VGRAPH_FLAG_DO_DEBUG');
setenv('MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS','1');
setenv('MATLABFLAG_VGRAPH_FLAG_DO_DEBUG','0');
errorIDs = {};
expectedIDs = {};
for ith_case = 1:size(cases,1)
    for ith_bad = 1:length(cases{ith_case,1})
        thisID = '(no error)';
        try
            cases{ith_case,2}(cases{ith_case,1}{ith_bad});
        catch ME
            thisID = ME.identifier;
        end
        errorIDs{end+1} = thisID; %#ok<SAGROW>
        expectedIDs{end+1} = cases{ith_case,3}; %#ok<SAGROW>
    end
end
setenv('MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS',oldCheckFlag);
setenv('MATLABFLAG_VGRAPH_FLAG_DO_DEBUG',oldDebugFlag);
assert(isequal(errorIDs, expectedIDs));

%% TEST case: an isConcave other than 0, 1 or empty gives an error
figNum = 20931;
fprintf(1,'Figure: %.0f: TEST case, a wrong isConcave\n',figNum);

clear polytopes polytopeToAdd
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [4 0; 6 0; 6 2; 4 2; 4 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-2 1], [8 1], -1);

% A figNum given one position too early, with nothing after it, is the
% mistake that this error is for
calls = {...
    @(value) fcn_VGraph_clearAndBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData, (value)), ...
    @(value) fcn_VGraph_clearAndBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData, (value), ([])), ...
    @(value) fcn_VGraph_clearAndBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData, (value), (-1))};

% For automatic testing only: the check also works with input checks turned
% off, so turn them off, and put the setting back afterward
oldCheckFlag = getenv('MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS');
oldDebugFlag = getenv('MATLABFLAG_VGRAPH_FLAG_DO_DEBUG');
errorIDs = {};
for checkInputs = {'1', '0'}
    setenv('MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS',checkInputs{1});
    setenv('MATLABFLAG_VGRAPH_FLAG_DO_DEBUG','0');
    for ith_call = 1:length(calls)
        for badValue = {-1, 2, 0.5, NaN, [1 1], 'text', {1}}
            thisID = '(no error)';
            try
                calls{ith_call}(badValue{1});
            catch ME
                thisID = ME.identifier;
            end
            errorIDs{end+1} = thisID; %#ok<SAGROW>
        end

        % These are allowed, and give no error
        for goodValue = {[], 0, 1, false, true}
            calls{ith_call}(goodValue{1});
        end
    end
end
setenv('MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS',oldCheckFlag);
setenv('MATLABFLAG_VGRAPH_FLAG_DO_DEBUG',oldDebugFlag);
assert(all(strcmp(errorIDs, 'VGraph:clearAndBlockedPoints:badIsConcave')));

%% Fail conditions
if 1==0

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