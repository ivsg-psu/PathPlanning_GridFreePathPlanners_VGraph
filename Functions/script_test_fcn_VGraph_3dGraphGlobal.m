% script_test_fcn_VGraph_3dGraphGlobal
% Tests: fcn_VGraph_3dGraphGlobal

% REVISION HISTORY:
%
% As: script_test_fcn_Visibility_3dGraphGlobal, in the BoundedAStar repo
%
% 2025_08_04 by K. Hayes, kxh1031@psu.edu
% - First write of script, using
%   % script_test_fcn_Visibility_addObstacle as a starter
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added a check of every edge against an independent calculation
%
% As: script_test_fcn_VGraph_3dGraphGlobal
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from the BoundedAStar repo. The obstacles are made in this
%   % script, so no other repo is needed
% - Added the reference answers, maps without a speed limit, and the bugs found
%   % during the move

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

%% DEMO case: the graph around a box that moves
figNum = 10001;
titleString = sprintf('DEMO case: the graph around a box that moves');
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

% The points a path may use: the corners at times 0, 5 and 10, one start, and
% a finish that can be reached at time 8 or at time 10
verts  = [early; (early+late)/2; late];
start  = [3 0 0];
finish = [4 6 8; 4 6 10];
speedLimit = 1.5; % distance per time

% Call the function
vGraph = fcn_VGraph_3dGraphGlobal(verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, FigNum=figNum);
title(titleString, 'Interpreter','none');

% Check variable types and sizes
assert(isnumeric(vGraph));
assert(isequal(size(vGraph), [15 15]));

% Check variable values: only 0 and 1, and nothing goes back in time
assert(all(vGraph==0 | vGraph==1,'all'));
allPoints = [verts; start; finish];
[fromID, toID] = find(vGraph & ~eye(15));
assert(~isempty(fromID));
assert(all(allPoints(toID,3) > allPoints(fromID,3)));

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

%% TEST case: every edge agrees with an independent calculation
figNum = 20001;
fprintf(1,'Figure: %.0f: TEST case, every edge agrees with an independent calculation\n',figNum);

% Three obstacles with slanted sides, on a map of 100 by 100, so that rounding
% errors matter. They stand still, then move
shapes = {[21.3 30.1; 38.7 27.9; 44.2 41.3; 29.8 47.7], [61.7 22.2; 79.1 31.3; 66.6 45.9], [40.4 61.2; 57.3 58.8; 63.9 71.7; 52.1 83.3; 39.2 76.5]};
movements = [4.1 -3.7; -2.9 3.3; 3.1 4.7];
for flagMoves = [0 1]
    clear timeSpacePolytopes
    allSurfels = [];
    verts = [];
    for ith_poly = 1:3
        [timeSpacePolytopes(ith_poly), surfels, points] = fcn_INTERNAL_makeObstacle(shapes{ith_poly}, flagMoves*movements(ith_poly,:), 0:5:20); %#ok<SAGROW>
        allSurfels = [allSurfels; surfels]; %#ok<AGROW>
        verts = [verts; points]; %#ok<AGROW>
    end
    for speedLimit = [1 5 1000]
        vGraph = fcn_VGraph_3dGraphGlobal(verts, [0 0.5 0], [70 90 20], allSurfels, speedLimit, timeSpacePolytopes, FigNum=-1);
        expected = fcn_INTERNAL_visibilityByClipping([verts; 0 0.5 0; 70 90 20], timeSpacePolytopes, 20, speedLimit);
        notSelf = ~eye(size(expected,1));
        assert(any(expected & notSelf,'all')); % the comparison is not empty
        assert(isequal(vGraph==1 & notSelf, expected & notSelf));
        assert(all(diag(vGraph)==1));
    end
end

%% TEST case: the same answers as before the move from BoundedAStar
figNum = 20002;
fprintf(1,'Figure: %.0f: TEST case, the same answers as before the move from BoundedAStar\n',figNum);

% Three maps with the answers of fcn_Visibility_3dGraphGlobal of 2026_12_26:
% a box that stands still, a wall without thickness that moves, and three
% obstacles that move
referenceData = load('DATA_fcn_VGraph_3dGraph_referenceAnswers.mat','referenceCases');
assert(isequal(length(referenceData.referenceCases),3));
for ith_case = 1:3
    thisCase = referenceData.referenceCases(ith_case);
    vGraph = fcn_VGraph_3dGraphGlobal(thisCase.verts, thisCase.start, thisCase.finish, thisCase.allSurfels, thisCase.speedLimit, thisCase.timeSpacePolytopes);
    assert(isequal(vGraph, thisCase.vGraph));
end

%% TEST case: without a speed limit, the third dimension can be height
figNum = 20003;
fprintf(1,'Figure: %.0f: TEST case, no speed limit\n',figNum);

% A block from height 0 to 10, given by its walls only. Lines at height 5 are
% blocked, lines at height 15 pass above it, and one goes down onto it
[block, allSurfels] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], [0 10]);
points = [
    0   50 5       % 1: left, low
    100 50 5       % 2: right, low
    0   50 15      % 3: left, high
    100 50 15      % 4: right, high
    50  50 15      % 5: above the middle of the block
    50  50 5];     % 6: inside the block
vGraph = fcn_VGraph_3dGraphGlobal(zeros(0,3), points, [], allSurfels, [], block);
expected = [
    1 0 1 0 0 0
    0 1 0 1 0 0
    1 0 1 1 1 0
    0 1 1 1 1 0
    0 0 1 1 1 0
    0 0 0 0 0 1];
% By hand for 1 to 4 and 1 to 5: they rise 10 in 100 and in 50. At x = 40, the
% first side of the block, they are at heights 9 and 13. The first is inside,
% and the second is above
expected(1,5) = 1; expected(5,1) = 1;
expected(2,5) = 1; expected(5,2) = 1;
assert(isequal(vGraph, expected));
assert(isequal(vGraph, vGraph'));

% A limit of Inf allows any speed, but not going down in the third dimension
upwardGraph = fcn_VGraph_3dGraphGlobal(zeros(0,3), points, [], allSurfels, Inf, block);
isUpward = points(:,3)' > points(:,3);
assert(isequal(upwardGraph, vGraph.*(isUpward | eye(6))));

%% TEST case: a map without obstacles
figNum = 20004;
fprintf(1,'Figure: %.0f: TEST case, a map without obstacles\n',figNum);

% By hand: 10 to the right in a time of 5 needs a speed of 2
start = [0 0 0];
finish = [10 0 5];
assert(isequal(fcn_VGraph_3dGraphGlobal([], start, finish, [], 3, []), [1 1; 0 1]));
assert(isequal(fcn_VGraph_3dGraphGlobal([], start, finish, [], 1, []), eye(2)));
assert(isequal(fcn_VGraph_3dGraphGlobal([], start, finish, [], 2, []), eye(2))); % exactly the limit is too fast
assert(isequal(fcn_VGraph_3dGraphGlobal([], start, finish, [], [], []), ones(2)));

%% TEST case: floors and ceilings make no difference
figNum = 20005;
fprintf(1,'Figure: %.0f: TEST case, floors and ceilings make no difference\n',figNum);

[box, walls, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [7 3], 0:5:20);
floorCorners   = [40 40 0; 60 40 0; 60 60 0; 40 60 0];
ceilingCorners = floorCorners + [7 3 20];
floorAndCeiling = [];
for corners = {floorCorners, ceilingCorners}
    c = corners{1};
    floorAndCeiling = [floorAndCeiling; c(1,:) c(2,:) c(3,:); c(1,:) c(3,:) c(4,:)]; %#ok<AGROW>
end
finish = [55 50 25; 100 50 30];  % the first is above the box, after its last time
wallsOnly = fcn_VGraph_3dGraphGlobal(verts, [0 50 0], finish, walls, 50, box);
allSides  = fcn_VGraph_3dGraphGlobal(verts, [0 50 0], finish, [walls; floorAndCeiling], 50, box);
assert(isequal(wallsOnly, allSides));

%% TEST case: one search to a virtual goal point finds the best time to arrive
figNum = 20006;
fprintf(1,'Figure: %.0f: TEST case, one search to a virtual goal point\n',figNum);

% The map and the method of panels 8 to 13 of script_demo_VGraph_movingObstacle.
% The finish can be reached at times 4, 6, 8 and 10. Each of them is linked, at a
% cost of 0, to one virtual point
[box, surfels, verts] = fcn_INTERNAL_makeObstacle([2 2; 5 2; 5 3.5; 2 3.5], [4 0], 0:2:10);
finish = [repmat([4.5 5.5],4,1) (4:2:10)'];
vGraph = fcn_VGraph_3dGraphGlobal(verts, [4.5 0.5 0], finish, surfels, 1.2, box);
allPoints = [verts; 4.5 0.5 0; finish];
numPoints = size(allPoints,1);
startID = size(verts,1)+1;
goalIDs = startID+(1:4)';
isLink = vGraph==1 & ~eye(numPoints);
isLink(goalIDs,:) = false; % a trip ends at the finish
[fromID, toID] = find(isLink);
linkDistances = vecnorm(allPoints(toID,1:2)-allPoints(fromID,1:2),2,2);
linkTimes = allPoints(toID,3)-allPoints(fromID,3);
pricesPerTime = [0 1 0.3];            % of one unit of time
weightsOfDistance = [1 0 1];
arrivalTimes = zeros(1,3);
for ith_cost = 1:3
    linkCosts = weightsOfDistance(ith_cost)*linkDistances + pricesPerTime(ith_cost)*linkTimes;
    withVirtual = digraph([fromID; goalIDs], [toID; repmat(numPoints+1,4,1)], [linkCosts; zeros(4,1)], numPoints+1);
    assert(isequal(4, indegree(withVirtual,numPoints+1))); % the links of cost 0 are there
    [tripIDs, bestCost] = shortestpath(withVirtual, startID, numPoints+1);
    arrivalTimes(ith_cost) = allPoints(tripIDs(end-1),3);

    % The same with one search per arrival time, without a virtual point
    costPerGoal = distances(digraph(fromID, toID, linkCosts, numPoints), startID, goalIDs);
    [lowestCost, bestGoal] = min(costPerGoal);
    assert(abs(bestCost-lowestCost)<1e-9);
    assert(isequal(arrivalTimes(ith_cost), finish(bestGoal,3)));
end
% Shortest: wait, and arrive last. Fastest: arrive first. Both: in between
assert(isequal(arrivalTimes, [10 6 8]));

%% TEST case: inputs of the wrong kind give this function's own error
figNum = 20901;
fprintf(1,'Figure: %.0f: TEST case, inputs of the wrong kind\n',figNum);

[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], [0 20]);
start = [0 50 0];
finish = [100 50 20];

% Each row: bad inputs, a call that uses one of them, and the error it must give
cases = {...
    {ones(4,2), [1 2 nan], {1}, 'text'}, ...
    @(badInput) fcn_VGraph_3dGraphGlobal(badInput, start, finish, surfels, 10, box), ...
    'VGraph:Visibility3dGraphGlobal:badVerts'; ...
    {[1 2], [1 2 inf], {1}, 'text'}, ...
    @(badInput) fcn_VGraph_3dGraphGlobal(verts, badInput, finish, surfels, 10, box), ...
    'VGraph:Visibility3dGraphGlobal:badStart'; ...
    {[1 2], [1 2 nan], {1}, 'text'}, ...
    @(badInput) fcn_VGraph_3dGraphGlobal(verts, start, badInput, surfels, 10, box), ...
    'VGraph:Visibility3dGraphGlobal:badFinish'; ...
    {0, -1, nan, [1 2], 'text', {1}}, ...
    @(badInput) fcn_VGraph_3dGraphGlobal(verts, start, finish, surfels, badInput, box), ...
    'VGraph:Visibility3dGraphGlobal:badSpeedLimit'; ...
    {ones(2,8), nan(1,9), 'text'}, ...
    @(badInput) fcn_VGraph_3dGraphGlobal(verts, start, finish, badInput, 10, box), ...
    'VGraph:Visibility3dEdgesThroughObstacles:badAllSurfels'; ...
    {5, struct('corners',1), 'text'}, ...
    @(badInput) fcn_VGraph_3dGraphGlobal(verts, start, finish, surfels, 10, badInput), ...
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
numFiguresBefore = length(findall(groot,'Type','figure'));
normalGraph = fcn_VGraph_3dGraphGlobal(verts, [0 50 0], [100 50 20], surfels, 10, box, FigNum=[]);
fastGraph   = fcn_VGraph_3dGraphGlobal(verts, [0 50 0], [100 50 20], surfels, 10, box, FigNum=-1);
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

%% BUG case: no edge enters an obstacle through a corner, at any time
figNum = 90001;
fprintf(1,'Figure: %.0f: BUG case, edges that enter a box through a corner\n',figNum);

% One square box that stands still for 20 seconds, with points every 5
[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], 0:5:20);
finish = [100 50 20];
startID = size(verts,1)+1;
opposite10 = find(ismember(verts,[60 60 10],'rows'),1);

% From (20,20) at 0, the way to (60,60) at 10 meets the corner (40,40) at
% exactly 5, where the map has a point, and goes on through the inside
vGraph = fcn_VGraph_3dGraphGlobal(verts, [20 20 0], finish, surfels, 1000, box);
assert(vGraph(startID,opposite10)==0);
assert(vGraph(startID,find(ismember(verts,[40 40 5],'rows'),1))==1); % up to the corner is allowed

% A start on the corner, at a time between the points
vGraph = fcn_VGraph_3dGraphGlobal(verts, [40 40 1.3], finish, surfels, 1000, box);
assert(vGraph(startID,opposite10)==0);
assert(vGraph(startID,find(ismember(verts,[60 40 5],'rows'),1))==1); % along a wall is allowed

%% BUG case: a map in a smaller unit gives the same graph (B003)
figNum = 90002;
fprintf(1,'Figure: %.0f: BUG case, a map in a smaller unit\n',figNum);

% Before, surfaces were missed on maps with small numbers, and edges went
% through the obstacles. A factor of a power of 2 changes no digit
[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 41; 57 60; 40 58], [6 -4], 0:5:20);
start = [0 50.5 0];
finish = [100 50.7 20];
vGraph = fcn_VGraph_3dGraphGlobal(verts, start, finish, surfels, 1000, box);
for unitFactor = 2.^[-7 -14 -30 10]
    smallBox.vertices = box.vertices.*[unitFactor*[1 1 1] 1];
    smallGraph = fcn_VGraph_3dGraphGlobal(verts*unitFactor, start*unitFactor, finish*unitFactor, surfels*unitFactor, 1000, smallBox);
    assert(isequal(smallGraph, vGraph));
end

%% BUG case: no speed limit, and a map with only one point (B004)
figNum = 90003;
fprintf(1,'Figure: %.0f: BUG case, no speed limit, and only one point\n',figNum);

% Both stopped with an error before
[box, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], [0 20]);
vGraph = fcn_VGraph_3dGraphGlobal(verts, [0 50 0], [100 50 20], surfels, [], box);
assert(isequal(vGraph, vGraph'));
assert(vGraph(9,10)==0); % the box is between start and finish
assert(isequal(fcn_VGraph_3dGraphGlobal([], [0 50 0], [], surfels, 10, box), 1));

%% BUG case: surfaces without their obstacles give an error, not an unsafe graph
figNum = 90004;
fprintf(1,'Figure: %.0f: BUG case, surfaces without their obstacles\n',figNum);

[~, surfels, verts] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60], [0 0], [0 20]);
for checkedFigNum = {[], -1} % in fast mode, too
    thisID = '(no error)';
    try
        fcn_VGraph_3dGraphGlobal(verts, [0 50 0], [100 50 20], surfels, 10, [], FigNum=checkedFigNum{1});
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

%% fcn_INTERNAL_visibilityByClipping
function isVisible = fcn_INTERNAL_visibilityByClipping(points, movingPolytopes, finalTime, speedLimit)
% The same answer in another way, without triangles. For each obstacle, the
% edge is seen from the obstacle, which then stands still. The part of the edge
% inside a convex obstacle is found by cutting it at each side
Npoints = size(points,1);
isVisible = false(Npoints);
for ith = 1:Npoints
    for jth = 1:Npoints
        a = points(ith,:);
        d = points(jth,:) - a;
        if d(3)<=0 || norm(d(1:2))/d(3) >= speedLimit, continue, end
        isBlocked = false;
        for kth = 1:length(movingPolytopes)
            vertices = movingPolytopes(kth).vertices; % first at time 0, then at the final time
            Nsides   = size(vertices,1)/2;
            velocity = (vertices(Nsides+1,1:2) - vertices(1,1:2))/finalTime;
            seenA = a(1:2) - a(3)*velocity;
            seenD = d(1:2) - d(3)*velocity;
            enters = 0; leaves = 1; % portions of the edge
            corners = vertices(1:Nsides,1:2);
            next    = corners([2:Nsides 1],:);
            normals = [corners(:,2)-next(:,2), next(:,1)-corners(:,1)]; % point inside
            normals = normals./vecnorm(normals,2,2);
            depthA = sum((seenA - corners).*normals,2); % depth at the start of the edge
            depthD = normals*seenD';                    % change of depth along it
            for side = 1:Nsides
                if abs(depthD(side))<1e-12
                    if depthA(side)<=0, leaves = -1; end % beside this side all along
                elseif depthD(side)>0
                    enters = max(enters, -depthA(side)/depthD(side));
                else
                    leaves = min(leaves, -depthA(side)/depthD(side));
                end
            end
            % Touching a corner or a side is allowed; going inside is not
            if leaves>enters && min(depthA + (enters+leaves)/2*depthD)>1e-7
                isBlocked = true;
            end
        end
        isVisible(ith,jth) = ~isBlocked;
    end
end
end % Ends fcn_INTERNAL_visibilityByClipping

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
