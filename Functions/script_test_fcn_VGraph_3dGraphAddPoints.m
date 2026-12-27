% script_test_fcn_VGraph_3dGraphAddPoints
% Tests: fcn_VGraph_3dGraphAddPoints

% REVISION HISTORY:
%
% As: script_test_fcn_Visibility_3dGraphAddPoints, in the BoundedAStar repo
%
% 2025_08_04 by K. Hayes, kxh1031@psu.edu
% - First write of script, using
%   % script_test_fcn_Visibility_addObstacle as a starter
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added a comparison with the whole graph, and two BUG cases
%
% As: script_test_fcn_VGraph_3dGraphAddPoints
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from the BoundedAStar repo. The obstacles are made in this
%   % script, so no other repo is needed
% - Added the reference answers, and the bugs found during the move

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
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

%% DEMO case: add two points to the graph around a box that moves
figNum = 10001;
titleString = sprintf('DEMO case: add two points to the graph around a box that moves');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% A box that moves 3 to the right from time 0 to time 10. One row per corner
% and time: [x y t corner]
boxStart = [2 2; 4 2; 4 4; 2 4];
boxEnd   = boxStart + [3 0];
timeSpacePolytopes(1).vertices = [boxStart zeros(4,1) (1:4)'; boxEnd 10*ones(4,1) (1:4)'];

% Its four walls in x, y and time, each as two triangles
nextCorner = [2 3 4 1];
early = [boxStart zeros(4,1)];
late  = [boxEnd 10*ones(4,1)];
allSurfels = [early early(nextCorner,:) late(nextCorner,:); early late(nextCorner,:) late];

% The graph so far
verts  = [early; (early+late)/2; late];
start  = [3 0 0];
finish = [4 6 8; 4 6 10];
speedLimit = 1.5; % distance per time
oldVGraph = fcn_VGraph_3dGraphGlobal(verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes);

% Two more places to pass, left of the box: [x y t]
newPoints = [1 3 3; 1.5 5 6];

% Call the function
newVGraph = fcn_VGraph_3dGraphAddPoints(verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, newPoints, oldVGraph, FigNum=figNum);
sgtitle(titleString, 'Interpreter','none', 'FontSize',11);

% Check variable types and sizes
assert(isnumeric(newVGraph));
assert(isequal(size(newVGraph), size(oldVGraph)+2));

% Check variable values: the old part stays, and the new points are joined
assert(isequal(newVGraph(1:15,1:15), oldVGraph));
assert(newVGraph(13,16)==1); % from the start to the first new point
assert(newVGraph(16,17)==1); % from there to the second one
assert(newVGraph(17,16)==0); % but not back in time

% Make sure plot opened up, with both graphs
assert(isequal(2, length(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes'))));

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

%% TEST case: adding points later gives the same graph as having them from the start
figNum = 20001;
fprintf(1,'Figure: %.0f: TEST case, the same graph as with all points from the start\n',figNum);

% Three obstacles with slanted sides, which stand still, then move
shapes = {[21.3 30.1; 38.7 27.9; 44.2 41.3; 29.8 47.7], [61.7 22.2; 79.1 31.3; 66.6 45.9], [40.4 61.2; 57.3 58.8; 63.9 71.7; 52.1 83.3; 39.2 76.5]};
movements = [4.1 -3.7; -2.9 3.3; 3.1 4.7];
start  = [0 0.5 0];
finish = [70 90 20];
for flagMoves = [0 1]
    clear timeSpacePolytopes
    allSurfels = [];
    verts = [];
    for ith_poly = 1:3
        [timeSpacePolytopes(ith_poly), surfels, points] = fcn_INTERNAL_makeObstacle(shapes{ith_poly}, flagMoves*movements(ith_poly,:), 0:5:20); %#ok<SAGROW>
        allSurfels = [allSurfels; surfels]; %#ok<AGROW>
        verts = [verts; points]; %#ok<AGROW>
    end
    % Two points in free space, and four at corners of obstacles
    newPoints = [85 60 10; 50 15 0; verts([1 12 40 60],:)];
    for speedLimit = {5, 1000, []}
        oldVGraph = fcn_VGraph_3dGraphGlobal(verts, start, finish, allSurfels, speedLimit{1}, timeSpacePolytopes);
        newVGraph = fcn_VGraph_3dGraphAddPoints(verts, start, finish, allSurfels, speedLimit{1}, timeSpacePolytopes, newPoints, oldVGraph);
        % The points are in the same order when they are given as more finish points
        expected = fcn_VGraph_3dGraphGlobal(verts, start, [finish; newPoints], allSurfels, speedLimit{1}, timeSpacePolytopes);
        assert(isequal(newVGraph, expected));
    end
end

%% TEST case: the same answers as before the move from BoundedAStar
figNum = 20002;
fprintf(1,'Figure: %.0f: TEST case, the same answers as before the move from BoundedAStar\n',figNum);

referenceData = load('DATA_fcn_VGraph_3dGraph_referenceAnswers.mat','referenceCases');
assert(isequal(length(referenceData.referenceCases),3));
for ith_case = 1:3
    thisCase = referenceData.referenceCases(ith_case);
    newVGraph = fcn_VGraph_3dGraphAddPoints(thisCase.verts, thisCase.start, thisCase.finish, thisCase.allSurfels, ...
        thisCase.speedLimit, thisCase.timeSpacePolytopes, thisCase.newPoints, thisCase.vGraph);
    assert(isequal(newVGraph, thisCase.newVGraph));
end

%% TEST case: no new points, no old points, and no obstacles
figNum = 20003;
fprintf(1,'Figure: %.0f: TEST case, no new points, no old points, and no obstacles\n',figNum);

[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], [0 20]);
oldVGraph = fcn_VGraph_3dGraphGlobal(verts, [0 50 0], [], surfels, 10, box);
assert(isequal(fcn_VGraph_3dGraphAddPoints(verts, [0 50 0], [], surfels, 10, box, [], oldVGraph), oldVGraph));

fromNothing = fcn_VGraph_3dGraphAddPoints([], [], [], surfels, 10, box, [verts; 0 50 0], []);
assert(isequal(fromNothing, oldVGraph));

% By hand: 10 to the right in a time of 5, with a limit of 3
assert(isequal(fcn_VGraph_3dGraphAddPoints([], [0 0 0], [], [], 3, [], [10 0 5], 1), [1 1; 0 1]));

%% TEST case: inputs of the wrong kind give this function's own error
figNum = 20901;
fprintf(1,'Figure: %.0f: TEST case, inputs of the wrong kind\n',figNum);

[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], [0 20]);
start = [0 50 0];
finish = [100 50 20];
newPoint = [10 10 5];

% Each row: bad inputs, a call that uses one of them, and the error it must give
cases = {...
    {ones(8,2), [1 2 nan], {1}, 'text'}, ...
    @(badInput) fcn_VGraph_3dGraphAddPoints(badInput, start, finish, surfels, 10, box, newPoint, eye(10)), ...
    'VGraph:Visibility3dGraphAddPoints:badVerts'; ...
    {[1 2], [1 2 inf], {1}, 'text'}, ...
    @(badInput) fcn_VGraph_3dGraphAddPoints(verts, badInput, finish, surfels, 10, box, newPoint, eye(10)), ...
    'VGraph:Visibility3dGraphAddPoints:badStart'; ...
    {[1 2], [1 2 nan], {1}, 'text'}, ...
    @(badInput) fcn_VGraph_3dGraphAddPoints(verts, start, badInput, surfels, 10, box, newPoint, eye(10)), ...
    'VGraph:Visibility3dGraphAddPoints:badFinish'; ...
    {0, -1, nan, [1 2], 'text', {1}}, ...
    @(badInput) fcn_VGraph_3dGraphAddPoints(verts, start, finish, surfels, badInput, box, newPoint, eye(10)), ...
    'VGraph:Visibility3dGraphAddPoints:badSpeedLimit'; ...
    {[1 2], [1 2 nan], {1}, 'text'}, ...
    @(badInput) fcn_VGraph_3dGraphAddPoints(verts, start, finish, surfels, 10, box, badInput, eye(10)), ...
    'VGraph:Visibility3dGraphAddPoints:badNewPoints'; ...
    {eye(9), ones(10,9), nan(10), [], 'text', {1}}, ...
    @(badInput) fcn_VGraph_3dGraphAddPoints(verts, start, finish, surfels, 10, box, newPoint, badInput), ...
    'VGraph:Visibility3dGraphAddPoints:badOldVGraph'; ...
    {5, struct('corners',1), 'text'}, ...
    @(badInput) fcn_VGraph_3dGraphAddPoints(verts, start, finish, surfels, 10, badInput, newPoint, eye(10)), ...
    'VGraph:Visibility3dEdgesThroughObstacles:badTimeSpacePolytopes'};
fcn_INTERNAL_checkErrors(cases);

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

%% FAST mode: an empty FigNum and a FigNum of -1 give the same, and no figure
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty FigNum, and FigNum=-1\n',figNum);

[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [5 5], 0:5:20);
oldVGraph = fcn_VGraph_3dGraphGlobal(verts, [0 50 0], [100 50 20], surfels, 10, box);
numFiguresBefore = length(findall(groot,'Type','figure'));
normalGraph = fcn_VGraph_3dGraphAddPoints(verts, [0 50 0], [100 50 20], surfels, 10, box, [20 20 5], oldVGraph, FigNum=[]);
fastGraph   = fcn_VGraph_3dGraphAddPoints(verts, [0 50 0], [100 50 20], surfels, 10, box, [20 20 5], oldVGraph, FigNum=-1);
assert(isequal(normalGraph, fastGraph));
assert(isequal(length(findall(groot,'Type','figure')), numFiguresBefore));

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

close all;

%% BUG case: two added points that see each other
figNum = 90001;
fprintf(1,'Figure: %.0f: BUG case, two added points that see each other\n',figNum);

% One square box that stands still for 20 seconds
[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], 0:5:20);
start  = [0 50 0];
finish = [100 50 20];
oldVGraph = fcn_VGraph_3dGraphGlobal(verts, start, finish, surfels, 1000, box);

% Both points are left of the box, one a second after the other
newPoints = [10 50 1; 10 20 2];
newVGraph = fcn_VGraph_3dGraphAddPoints(verts, start, finish, surfels, 1000, box, newPoints, oldVGraph);
numOld = size(oldVGraph,1);
finishID = size(verts,1)+2;
assert(isequal(size(newVGraph), [numOld+2 numOld+2]));
assert(newVGraph(numOld+1,numOld+2)==1);  % they see each other ...
assert(newVGraph(numOld+2,numOld+1)==0);  % ... but nothing goes back in time
assert(newVGraph(numOld+1,finishID)==0);  % the box hides the finish from the first
assert(newVGraph(numOld+2,finishID)==1);  % the second sees it, past the box

%% BUG case: no edge goes through the inside of an obstacle
figNum = 90002;
fprintf(1,'Figure: %.0f: BUG case, edges through the inside of a box\n',figNum);

% The same standing box as above, from (40,40) to (60,60)
[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], 0:5:20);
start  = [0 50 0];
finish = [100 50 20];
oldVGraph = fcn_VGraph_3dGraphGlobal(verts, start, finish, surfels, 1000, box);
newPoints = [
    40 40 0       % 1: a corner of the box
    40 40 1.3     % 2: the same corner, at a time between the points
    20 20 0       % 3: outside, on the line through two opposite corners
    60 60 7.1];   % 4: the opposite corner, between the points
newVGraph = fcn_VGraph_3dGraphAddPoints(verts, start, finish, surfels, 1000, box, newPoints, oldVGraph);

newIDs     = size(oldVGraph,1) + (1:4);
opposite5  = find(ismember(verts,[60 60 5],'rows'),1);
opposite10 = find(ismember(verts,[60 60 10],'rows'),1);
beside5    = find(ismember(verts,[60 40 5],'rows'),1);
assert(newVGraph(newIDs(1),opposite5)==0);   % along the diagonal, inside
assert(newVGraph(newIDs(2),opposite5)==0);
assert(newVGraph(newIDs(1),newIDs(4))==0);   % the same, between two added points
assert(newVGraph(newIDs(3),opposite10)==0);  % enters through the corner, at time 5
assert(newVGraph(newIDs(1),beside5)==1);     % along a wall is allowed
assert(newVGraph(newIDs(3),newIDs(2))==1);   % up to the corner is allowed

%% BUG case: one added point (B004)
figNum = 90003;
fprintf(1,'Figure: %.0f: BUG case, one added point\n',figNum);

% This stopped with an error before
[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], [0 20]);
start  = [0 50 0];
finish = [100 50 20];
oldVGraph = fcn_VGraph_3dGraphGlobal(verts, start, finish, surfels, 1000, box);
newVGraph = fcn_VGraph_3dGraphAddPoints(verts, start, finish, surfels, 1000, box, [10 20 2], oldVGraph);
assert(isequal(newVGraph, fcn_VGraph_3dGraphGlobal(verts, start, [finish; 10 20 2], surfels, 1000, box)));

%% BUG case: surfaces without their obstacles give an error, not an unsafe graph
figNum = 90004;
fprintf(1,'Figure: %.0f: BUG case, surfaces without their obstacles\n',figNum);

[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], [0 20]);
oldVGraph = fcn_VGraph_3dGraphGlobal(verts, [], [], surfels, 10, box);
for checkedFigNum = {[], -1} % in fast mode, too
    thisID = '(no error)';
    try
        fcn_VGraph_3dGraphAddPoints(verts, [], [], surfels, 10, [], [10 10 5], oldVGraph, FigNum=checkedFigNum{1});
    catch ME
        thisID = ME.identifier;
    end
    assert(strcmp(thisID, 'VGraph:Visibility3dEdgesThroughObstacles:noTimeSpacePolytopes'));
end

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

%% fcn_INTERNAL_makeObstacle
function [timeSpacePolytope, surfels, points] = fcn_INTERNAL_makeObstacle(corners, movement, times)
% One obstacle that moves by [dx dy] between the first and the last of the
% times. The surfels are its walls. The points are its corners at each time
Ncorners = size(corners,1);
ids = (1:Ncorners)';
early = [corners, times(1)*ones(Ncorners,1)];
late  = [corners+movement, times(end)*ones(Ncorners,1)];
timeSpacePolytope.vertices = [early ids; late ids];
next = [2:Ncorners 1]';
surfels = [early, early(next,:), late(next,:); early, late(next,:), late]; % two triangles per wall
points = [];
for thisTime = times
    portion = (thisTime-times(1))/(times(end)-times(1));
    points = [points; corners+portion*movement, thisTime*ones(Ncorners,1)]; %#ok<AGROW>
end
end % Ends fcn_INTERNAL_makeObstacle

%% fcn_INTERNAL_checkErrors
function fcn_INTERNAL_checkErrors(cases)
% Each bad input must give the error of its row, with the input checks on. The
% settings are put back afterward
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
        errorIDs{end+1} = thisID; %#ok<AGROW>
        expectedIDs{end+1} = cases{ith_case,3}; %#ok<AGROW>
    end
end
setenv('MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS',oldCheckFlag);
setenv('MATLABFLAG_VGRAPH_FLAG_DO_DEBUG',oldDebugFlag);
assert(isequal(errorIDs, expectedIDs));
end % Ends fcn_INTERNAL_checkErrors
