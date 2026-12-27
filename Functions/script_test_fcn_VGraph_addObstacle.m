% script_test_fcn_VGraph_addObstacle
% a basic test of adding obstacles to existing visibility graphs

% REVISION HISTORY:
% 
% As: fcn_Visibility_addObstacle
% 
% 2025_08_01 - K. Hayes, kxh1031@psu.edu
% - first write of script, using
%   % script_test_fcn_Visibility_clearAndBlockedPoints as a starter
% 
% 2025_08_04 - K. Hayes
% - moved plotting into fcn_Visibility_addObstacle debug
%
% As: fcn_VGraph_addObstacle
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed fcn_Visibility_addObstacle to fcn_VGraph_addObstacle
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Cleaned up variable naming in all functions
%   % vis+ibilityMatrix to vGraph
%   % newVi+sibilityMatrix to newVGraph
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added BUG cases 90001 to 90004: the result is compared with a vGraph
%   % computed from scratch
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Checks that a case's own figure has a plot, not that it is the current
%   % figure, which fails at random in hidden runs
% - Finds its data through the path, and never writes into the repo
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added cases:
%   % adding on a map with a notch (BUG 90005), both ways to call, random maps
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

%% DEMO case: add a polytope to the map
figNum = 10001;
titleString = sprintf('DEMO case: add a polytope to the map');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

dataFileName = 'DATA_fcn_VGraph_addObstacle_polytopeMapForTesting.mat';
fullDataFileWithPath = which(dataFileName); % The Data folder is on the path
if exist(fullDataFileWithPath, 'file')
    load(fullDataFileWithPath,'polytopes');
else
    % Create polytope field
    raw_polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 25],[], ([100 100]), (-1));

    % Trim polytopes on edge of boundary
    trim_polytopes = fcn_MapGen_polytopesDeleteByAABB( raw_polytopes, [0.1 0.1 99.9 99.9], (-1));

    % Shrink polytopes to form obstacle field
    polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes, 2.5, (-1));

    % Set costs to uniform values
    for ith_poly = 1:length(polytopes)
        polytopes(ith_poly).cost = 0.4;
    end


end

% Create pointsWithData matrix
startXY = [0, 50];
finishXY = [100, 50];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);

startPointData = pointsWithData(end-1,:);
finishPointData = pointsWithData(end,:);

% Create visibility graph
isConcave = [];
vGraph =fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave),(-1));

% add a polytope
polytopeToAdd = polytopes(1);
polytopeToAdd.xv = 0.5*polytopeToAdd.xv + 55;
polytopeToAdd.yv = 0.5*polytopeToAdd.yv - 10;
polytopeToAdd.vertices = [polytopeToAdd.xv' polytopeToAdd.yv'];

% Update vGraph with new polytope added
[newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
    fcn_VGraph_addObstacle(...
    vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(newVGraph));
assert(isnumeric(newPointsWithData));
assert(isnumeric(newStartPointData));
assert(isnumeric(newFinishPointData));
assert(isstruct(newPolytopes));

% Check variable sizes
NpointsOriginal= length(pointsWithData(:,1));
NpointsAdded = length(polytopeToAdd.vertices(:,1));
NpointsNew = NpointsOriginal + NpointsAdded;
assert(size(newVGraph,1)==NpointsNew); 
assert(size(newVGraph,2)==NpointsNew); 
assert(size(newPointsWithData,1)==NpointsNew); 
assert(size(newPointsWithData,2)==5); 
assert(size(newStartPointData,1)==1); 
assert(size(newStartPointData,2)==5); 
assert(size(newFinishPointData,1)==1); 
assert(size(newFinishPointData,2)==5); 
assert(size(newPolytopes,1)==1); 
assert(size(newPolytopes,2)==size(polytopes,2)+1); 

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

dataFileName = 'DATA_fcn_VGraph_addObstacle_polytopeMapForTesting.mat';
fullDataFileWithPath = which(dataFileName); % The Data folder is on the path
if exist(fullDataFileWithPath, 'file')
    load(fullDataFileWithPath,'polytopes');
else
    % Create polytope field
    raw_polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 25],[], ([100 100]), (-1));

    % Trim polytopes on edge of boundary
    trim_polytopes = fcn_MapGen_polytopesDeleteByAABB( raw_polytopes, [0.1 0.1 99.9 99.9], (-1));

    % Shrink polytopes to form obstacle field
    polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes, 2.5, (-1));

    % Set costs to uniform values
    for ith_poly = 1:length(polytopes)
        polytopes(ith_poly).cost = 0.4;
    end


end

% Create pointsWithData matrix
startXY = [0, 50];
finishXY = [100, 50];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);

startPointData = pointsWithData(end-1,:);
finishPointData = pointsWithData(end,:);

% Create visibility graph
isConcave = [];
vGraph =fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave),(-1));

% add a polytope
polytopeToAdd = polytopes(1);
polytopeToAdd.xv = 0.5*polytopeToAdd.xv + 55;
polytopeToAdd.yv = 0.5*polytopeToAdd.yv - 10;
polytopeToAdd.vertices = [polytopeToAdd.xv' polytopeToAdd.yv'];

% Update vGraph with new polytope added
[newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
    fcn_VGraph_addObstacle(...
    vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, ([]));

% Check variable types
assert(isnumeric(newVGraph));
assert(isnumeric(newPointsWithData));
assert(isnumeric(newStartPointData));
assert(isnumeric(newFinishPointData));
assert(isstruct(newPolytopes));

% Check variable sizes
NpointsOriginal= length(pointsWithData(:,1));
NpointsAdded = length(polytopeToAdd.vertices(:,1));
NpointsNew = NpointsOriginal + NpointsAdded;
assert(size(newVGraph,1)==NpointsNew); 
assert(size(newVGraph,2)==NpointsNew); 
assert(size(newPointsWithData,1)==NpointsNew); 
assert(size(newPointsWithData,2)==5); 
assert(size(newStartPointData,1)==1); 
assert(size(newStartPointData,2)==5); 
assert(size(newFinishPointData,1)==1); 
assert(size(newFinishPointData,2)==5); 
assert(size(newPolytopes,1)==1); 
assert(size(newPolytopes,2)==size(polytopes,2)+1); 

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);


dataFileName = 'DATA_fcn_VGraph_addObstacle_polytopeMapForTesting.mat';
fullDataFileWithPath = which(dataFileName); % The Data folder is on the path
if exist(fullDataFileWithPath, 'file')
    load(fullDataFileWithPath,'polytopes');
else
    % Create polytope field
    raw_polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 25],[], ([100 100]), (-1));

    % Trim polytopes on edge of boundary
    trim_polytopes = fcn_MapGen_polytopesDeleteByAABB( raw_polytopes, [0.1 0.1 99.9 99.9], (-1));

    % Shrink polytopes to form obstacle field
    polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes, 2.5, (-1));

    % Set costs to uniform values
    for ith_poly = 1:length(polytopes)
        polytopes(ith_poly).cost = 0.4;
    end


end

% Create pointsWithData matrix
startXY = [0, 50];
finishXY = [100, 50];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);

startPointData = pointsWithData(end-1,:);
finishPointData = pointsWithData(end,:);

% Create visibility graph
isConcave = [];
vGraph =fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave),(-1));

% add a polytope
polytopeToAdd = polytopes(1);
polytopeToAdd.xv = 0.5*polytopeToAdd.xv + 55;
polytopeToAdd.yv = 0.5*polytopeToAdd.yv - 10;
polytopeToAdd.vertices = [polytopeToAdd.xv' polytopeToAdd.yv'];

% Update vGraph with new polytope added
[newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
    fcn_VGraph_addObstacle(...
    vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (-1));

% Check variable types
assert(isnumeric(newVGraph));
assert(isnumeric(newPointsWithData));
assert(isnumeric(newStartPointData));
assert(isnumeric(newFinishPointData));
assert(isstruct(newPolytopes));

% Check variable sizes
NpointsOriginal= length(pointsWithData(:,1));
NpointsAdded = length(polytopeToAdd.vertices(:,1));
NpointsNew = NpointsOriginal + NpointsAdded;
assert(size(newVGraph,1)==NpointsNew); 
assert(size(newVGraph,2)==NpointsNew); 
assert(size(newPointsWithData,1)==NpointsNew); 
assert(size(newPointsWithData,2)==5); 
assert(size(newStartPointData,1)==1); 
assert(size(newStartPointData,2)==5); 
assert(size(newFinishPointData,1)==1); 
assert(size(newFinishPointData,2)==5); 
assert(size(newPolytopes,1)==1); 
assert(size(newPolytopes,2)==size(polytopes,2)+1); 

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);


dataFileName = 'DATA_fcn_VGraph_addObstacle_polytopeMapForTesting.mat';
fullDataFileWithPath = which(dataFileName); % The Data folder is on the path
if exist(fullDataFileWithPath, 'file')
    load(fullDataFileWithPath,'polytopes');
else
    % Create polytope field
    raw_polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 25],[], ([100 100]), (-1));

    % Trim polytopes on edge of boundary
    trim_polytopes = fcn_MapGen_polytopesDeleteByAABB( raw_polytopes, [0.1 0.1 99.9 99.9], (-1));

    % Shrink polytopes to form obstacle field
    polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes, 2.5, (-1));

    % Set costs to uniform values
    for ith_poly = 1:length(polytopes)
        polytopes(ith_poly).cost = 0.4;
    end


end

% Create pointsWithData matrix
startXY = [0, 50];
finishXY = [100, 50];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);

startPointData = pointsWithData(end-1,:);
finishPointData = pointsWithData(end,:);

% Create visibility graph
isConcave = [];
vGraph =fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave),(-1));

% add a polytope
polytopeToAdd = polytopes(1);
polytopeToAdd.xv = 0.5*polytopeToAdd.xv + 55;
polytopeToAdd.yv = 0.5*polytopeToAdd.yv - 10;
polytopeToAdd.vertices = [polytopeToAdd.xv' polytopeToAdd.yv'];

Niterations = 3;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations
    % Update vGraph with new polytope added
    [newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
        fcn_VGraph_addObstacle(...
        vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, ([]));
end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations
    % Update vGraph with new polytope added
    [newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
        fcn_VGraph_addObstacle(...
        vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (-1));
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

%% BUG case: adding an obstacle gives the same vGraph as starting over
% The points table used to be in a different order than the vGraph, and
% edges from old points to the added points were never checked.
figNum = 90001;
fprintf(1,'Figure: %.0f: BUG case, add compared with computing from scratch\n',figNum);

oldPolytopes = [...
    fcn_INTERNAL_makePolytope([0 0; 2 0.3; 2.2 2; 0.1 1.8]), ...
    fcn_INTERNAL_makePolytope([5 1; 7 1.4; 6.8 3; 5.2 2.9])];
polytopeToAdd = fcn_INTERNAL_makePolytope([3 4; 4.5 4.2; 4.4 5.5; 3.1 5.3]);
fcn_INTERNAL_checkAddMatchesFromScratch(oldPolytopes, polytopeToAdd, [-2 3.3], [9 3.7]);

%% BUG case: the added obstacle blocks the path from start to finish
figNum = 90002;
fprintf(1,'Figure: %.0f: BUG case, added obstacle blocks start from finish\n',figNum);

oldPolytopes  = fcn_INTERNAL_makePolytope([0 5; 2 5.3; 2.2 7; 0.1 6.8]);
polytopeToAdd = fcn_INTERNAL_makePolytope([3 -1; 4 -1.2; 4.1 1; 3.2 1.1]);
[vGraph, newVGraph] = fcn_INTERNAL_checkAddMatchesFromScratch(oldPolytopes, polytopeToAdd, [-2 0], [9 0.1]);
assert(vGraph(end-1,end)==1);    % Before: start sees finish
assert(newVGraph(end-1,end)==0); % After: the new obstacle is in the way

%% BUG case: adding an obstacle to a map without start and finish
figNum = 90003;
fprintf(1,'Figure: %.0f: BUG case, add without start and finish\n',figNum);

oldPolytopes = [...
    fcn_INTERNAL_makePolytope([0 0; 2 0.3; 2.2 2; 0.1 1.8]), ...
    fcn_INTERNAL_makePolytope([5 1; 7 1.4; 6.8 3; 5.2 2.9])];
polytopeToAdd = fcn_INTERNAL_makePolytope([3 0; 4.5 0.2; 4.4 2.5; 3.1 2.3]);
fcn_INTERNAL_checkAddMatchesFromScratch(oldPolytopes, polytopeToAdd, [], []);

%% BUG case: adding obstacles one at a time to random maps
figNum = 90004;
fprintf(1,'Figure: %.0f: BUG case, random maps\n',figNum);

rng(1234);
for ith_map = 1:20
    % Put one random triangle in each cell of a 3x3 grid, so none overlap
    clear polytopes
    cellOrder = randperm(9);
    for ith_poly = 1:5
        cellXY = 4*[mod(cellOrder(ith_poly)-1,3), floor((cellOrder(ith_poly)-1)/3)];
        angles = sort([0; 2*pi/3; 4*pi/3] + rand(3,1));
        polytopes(ith_poly) = fcn_INTERNAL_makePolytope(cellXY + (1+rand(1))*[cos(angles) sin(angles)]);
    end
    fcn_INTERNAL_checkAddMatchesFromScratch(polytopes(1:4), polytopes(5), [-4 8*rand(1)], [12 8*rand(1)]);
end

%% BUG case: on a map with a notch, adding keeps the edges of concave mode
figNum = 90005;
fprintf(1,'Figure: %.0f: BUG case, adding an obstacle to a map with a notch\n',figNum);

%   8---7      4---3
%   |   |      |   |       corner 1 is at (0,0), corner 2 at (6,0)
%   |   6------5   |       the notch goes from x = 2 to 4, down to y = 2
%   1--------------2
clear polytopes
polytopes(1).vertices = [0 0; 6 0; 6 4; 4 4; 4 2; 2 2; 2 4; 0 4; 0 0];
flagIsNonConvex = 1;
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes, (flagIsNonConvex));
[pointsWithData, startPointData, finishPointData] = ...
    fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-3 7], [25 7], -1);
isConcave = 1;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% Far away; just above the notch; and across the line from corner 4 to 7
addedVertices = {...
    [20 0; 22 0; 22 2; 20 2; 20 0]; ...
    [2.5 4.5; 3.5 4.5; 3.5 5.5; 2.5 5.5; 2.5 4.5]; ...
    [2.2 3.8; 3.8 3.8; 3.8 4.4; 2.2 4.4; 2.2 3.8]};
for ith_map = 1:length(addedVertices)
    clear polytopeToAdd
    polytopeToAdd.vertices = addedVertices{ith_map};
    polytopeToAdd = fcn_MapGen_polytopesFillFieldsFromVertices(polytopeToAdd);
    [newVGraph, newPointsWithData, ~, ~, newPolytopes] = fcn_VGraph_addObstacle(...
        vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (isConcave), (-1));
    fromScratch = fcn_VGraph_clearAndBlockedPointsGlobal(newPolytopes, newPointsWithData, newPointsWithData, (isConcave), (-1));
    assert(isequal(newVGraph, fromScratch));

    % By hand: corner 4 still sees corner 7, unless the obstacle is between them
    assert(isequal(newVGraph(4,7), double(ith_map<3)));
end

%% TEST case: the older way to call, with figNum as the seventh input, still works
figNum = 20911;
fprintf(1,'Figure: %.0f: TEST case, older and newer ways to call\n',figNum);

clear polytopes polytopeToAdd
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
polytopeToAdd.vertices = [4 0; 6 0; 6 2; 4 2; 4 0];
polytopeToAdd = fcn_MapGen_polytopesFillFieldsFromVertices(polytopeToAdd);
[pointsWithData, startPointData, finishPointData] = ...
    fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-2 1], [8 1], -1);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));
older = fcn_VGraph_addObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (-1));
newer = fcn_VGraph_addObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, ([]), (-1));
noOptions = fcn_VGraph_addObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd);
assert(isequal(older, newer));
assert(isequal(older, noOptions));
assert(isequal(nnz(triu(older,1)), 16)); % by hand: see the test script of fcn_VGraph_clearAndBlockedPointsGlobal

%% TEST case: random maps, many with notches, agree with starting over
figNum = 20912;
fprintf(1,'Figure: %.0f: TEST case, random maps\n',figNum);

oldRandomState = rng(20912); % For automatic testing only: the same maps every time
numDifferent = 0;
for ith_map = 1:10
    isConcave = double(ith_map<=6); % six maps with notches, four without
    allPolytopes = fcn_INTERNAL_randomMap(isConcave);
    polytopes = allPolytopes(1:5);
    polytopeToAdd = allPolytopes(6);
    [pointsWithData, startPointData, finishPointData] = ...
        fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-1 rand], [3 rand], -1);
    vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
    [newVGraph, newPointsWithData, ~, ~, newPolytopes] = fcn_VGraph_addObstacle(...
        vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (isConcave), (-1));
    fromScratch = fcn_VGraph_clearAndBlockedPointsGlobal(newPolytopes, newPointsWithData, newPointsWithData, (isConcave), (-1));
    numDifferent = numDifferent + nnz(newVGraph ~= fromScratch);
end
rng(oldRandomState);
assert(isequal(numDifferent, 0));

%% TEST case: an isConcave other than 0, 1 or empty gives an error
figNum = 20931;
fprintf(1,'Figure: %.0f: TEST case, a wrong isConcave\n',figNum);

clear polytopes polytopeToAdd
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [4 0; 6 0; 6 2; 4 2; 4 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
[pointsWithData, startPointData, finishPointData] = ...
    fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-2 1], [8 1], -1);
polytopeToAdd.vertices = [2.5 4; 3.5 4; 3.5 5; 2.5 5; 2.5 4];
polytopeToAdd = fcn_MapGen_polytopesFillFieldsFromVertices(polytopeToAdd);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));

calls = {...
    @(value) fcn_VGraph_addObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (value), ([])), ...
    @(value) fcn_VGraph_addObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (value), (-1))};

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
assert(all(strcmp(errorIDs, 'VGraph:addObstacle:badIsConcave')));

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

function [vGraph, newVGraph] = fcn_INTERNAL_checkAddMatchesFromScratch(oldPolytopes, polytopeToAdd, startXY, finishXY)
% Adds an obstacle, then checks the result against a vGraph computed from
% scratch for the same map
isConcave = 0;

% The map before
pointsWithData = fcn_INTERNAL_makePointsTable(oldPolytopes, startXY, finishXY);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(oldPolytopes, pointsWithData, pointsWithData, (isConcave), (-1));
startPointData  = [];
finishPointData = [];
if ~isempty(startXY)
    startPointData  = pointsWithData(end-1,:);
    finishPointData = pointsWithData(end,:);
end

% Add the obstacle
[newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
    fcn_VGraph_addObstacle(...
    vGraph, pointsWithData, startPointData, finishPointData, oldPolytopes, polytopeToAdd, (-1));

% The same map, computed from scratch
allPolytopes   = [oldPolytopes polytopeToAdd];
expectedPoints = fcn_INTERNAL_makePointsTable(allPolytopes, startXY, finishXY);
expectedVGraph = fcn_VGraph_clearAndBlockedPointsGlobal(allPolytopes, expectedPoints, expectedPoints, (isConcave), (-1));

% Same points in the same order: x, y, point ID and obstacle ID
assert(isequal(newPointsWithData(:,1:4), expectedPoints(:,1:4)));
assert(isequal(newVGraph, expectedVGraph));
assert(isequal(newVGraph, newVGraph'));
assert(length(newPolytopes)==length(allPolytopes));
if ~isempty(startXY)
    assert(isequal(newStartPointData,  newPointsWithData(end-1,:)));
    assert(isequal(newFinishPointData, newPointsWithData(end,:)));
end
end % Ends fcn_INTERNAL_checkAddMatchesFromScratch

function polytope = fcn_INTERNAL_makePolytope(verticesXY)
% Builds the polytope fields that the visibility functions use
polytope.vertices = [verticesXY; verticesXY(1,:)];
polytope.xv = verticesXY(:,1)';
polytope.yv = verticesXY(:,2)';
end % Ends fcn_INTERNAL_makePolytope

function pointsWithData = fcn_INTERNAL_makePointsTable(polytopes, startXY, finishXY)
% Builds the points table, coded as fcn_VGraph_polytopesGenerateAllPtsTable
% does: [x y point_id obs_id beg_end]
pointsWithData = [];
for ith_poly = 1:length(polytopes)
    Nvertices = length(polytopes(ith_poly).xv);
    beg_end = zeros(Nvertices,1);
    beg_end(1) = 1;
    beg_end(end) = 2;
    pointsWithData = [pointsWithData; ...
        polytopes(ith_poly).xv' polytopes(ith_poly).yv' zeros(Nvertices,1) ith_poly*ones(Nvertices,1) beg_end]; %#ok<AGROW>
end
if ~isempty(startXY)
    pointsWithData = [pointsWithData; startXY 0 -1 1; finishXY 0 -1 2];
end
pointsWithData(:,3) = (1:size(pointsWithData,1))';
end % Ends fcn_INTERNAL_makePointsTable

%% fcn_INTERNAL_randomMap
function polytopes = fcn_INTERNAL_randomMap(isConcave)
% Six random obstacles, each inside its own circle, so none overlap. With
% isConcave = 1 their corners lie at random distances from the middle, which
% gives most of them notches.
for ith_poly = 1:6
    numCorners = randi([4 7]);
    cornerAngles = 2*pi*((0:numCorners-1)' + 0.6*rand(numCorners,1))/numCorners;
    distances = 0.44*ones(numCorners,1);
    if isConcave
        distances = distances.*(0.35 + 0.65*rand(numCorners,1));
    end
    middleXY = [mod(ith_poly-1,3) floor((ith_poly-1)/3)];
    cornersXY = middleXY + distances.*[cos(cornerAngles) sin(cornerAngles)];
    polytopes(ith_poly).vertices = [cornersXY; cornersXY(1,:)]; %#ok<AGROW>
end
flagIsNonConvex = isConcave;
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes, (flagIsNonConvex));
end % Ends fcn_INTERNAL_randomMap
