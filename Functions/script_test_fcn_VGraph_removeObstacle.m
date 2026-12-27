% script_test_fcn_VGraph_removeObstacle
% Tests: fcn_VGraph_removeObstacle

% a basic test of adding obstacles to existing visibility graphs

% REVISION HISTORY:
% 
% As: script_test_fcn_Visibility_removeObstacle
% 
% 2025_08_04 - K. Hayes, kxh1031@psu.edu
% - first write of script, using
%   % script_test_fcn_Visibility_addObstacle as a starter
% 
% 2025_10_03 - K. Hayes
% - fixed bug with missing variables in DEMO case 1
% 
% 2025_11_02 by Sean Brennan, sbrennan@psu.edu
% - changed fcn_BoundedAStar_polytopesGenerateAllPtsTable 
%   % to fcn_Visibility_polytopesGenerateAllPtsTable
% 
% 2025_11_03 by Sean Brennan, sbrennan@psu.edu
% - updated variable naming:
%   % * fig+_num to figNum
%   % * visibil+ity_matrix to vis+ibilityMatrix
%   % * al+l_pts to pointsWithData
%   % * start_+new to newStartPointData
%   % * finish+_new to newFinishPointData
%   % * newPo+lytopes to newPolytopes
%   % * visibi+lityMatrix_new to newVi+sibilityMatrix
%   % * points+WithData_new to newPointsWithData
%   % * polyt+opes to polytopes
%   % * sta+rt to startPointData
%   % * fin+ish to finishPointData
%   % * idx_+of_polytope_for_removal to indexOfPolytopeForRemoval
% - added fast mode tests
% - added data file loading to avoid constant errors with polytope maps
%
% As: script_test_fcn_VGraph_removeObstacle
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed script_test_fcn_Visibility_removeObstacle to script_test_fcn_VGraph_removeObstacle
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
% - Added BUG cases 90005 to 90007: obstacle IDs after a removal
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added TEST case 20901: inputs of the wrong kind are rejected
% - Checks that a case's own figure has a plot, not that it is the current
%   % figure, which fails at random in hidden runs
% - Finds its data through the path, and never writes into the repo
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added cases:
%   % removing on a map with a notch (BUG 90008), both ways to call, random maps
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

%% DEMO case: remove a polytope from the map
figNum = 10001;
titleString = sprintf('DEMO case: remove a polytope from the map');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

dataFileName = 'DATA_fcn_VGraph_removeObstacle_polytopeMapForTesting.mat';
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

% Create visibility graph
isConcave = [];

vGraph = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% remove a polytope
indexOfPolytopeForRemoval = 1;

% Update vGraph with new polytope added
[newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
    fcn_VGraph_removeObstacle(...
    vGraph, pointsWithData, pointsWithData(end-1,:), pointsWithData(end,:), polytopes, indexOfPolytopeForRemoval, (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(newVGraph));
assert(isnumeric(newPointsWithData));
assert(isnumeric(newStartPointData));
assert(isnumeric(newFinishPointData));
assert(isstruct(newPolytopes));

% Check variable sizes
NpointsOriginal= length(pointsWithData(:,1));
NpointsRemoved = length(find(pointsWithData(:,4)==indexOfPolytopeForRemoval));
NpointsNew = NpointsOriginal - NpointsRemoved;
assert(size(newVGraph,1)==NpointsNew); 
assert(size(newVGraph,2)==NpointsNew); 
assert(size(newPointsWithData,1)==NpointsNew); 
assert(size(newPointsWithData,2)==5); 
assert(size(newStartPointData,1)==1); 
assert(size(newStartPointData,2)==5); 
assert(size(newFinishPointData,1)==1); 
assert(size(newFinishPointData,2)==5); 
assert(size(newPolytopes,1)==1); 
assert(size(newPolytopes,2)==length(polytopes)-1); 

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


dataFileName = 'DATA_fcn_VGraph_removeObstacle_polytopeMapForTesting.mat';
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

% Create visibility graph
isConcave = [];

vGraph = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% remove a polytope
indexOfPolytopeForRemoval = 1;

% Update vGraph with new polytope added
[newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
    fcn_VGraph_removeObstacle(...
    vGraph, pointsWithData, pointsWithData(end-1,:), pointsWithData(end,:),...
    polytopes, indexOfPolytopeForRemoval, ([]));

% Check variable types
assert(isnumeric(newVGraph));
assert(isnumeric(newPointsWithData));
assert(isnumeric(newStartPointData));
assert(isnumeric(newFinishPointData));
assert(isstruct(newPolytopes));

% Check variable sizes
NpointsOriginal= length(pointsWithData(:,1));
NpointsRemoved = length(find(pointsWithData(:,4)==indexOfPolytopeForRemoval));
NpointsNew = NpointsOriginal - NpointsRemoved;
assert(size(newVGraph,1)==NpointsNew); 
assert(size(newVGraph,2)==NpointsNew); 
assert(size(newPointsWithData,1)==NpointsNew); 
assert(size(newPointsWithData,2)==5); 
assert(size(newStartPointData,1)==1); 
assert(size(newStartPointData,2)==5); 
assert(size(newFinishPointData,1)==1); 
assert(size(newFinishPointData,2)==5); 
assert(size(newPolytopes,1)==1); 
assert(size(newPolytopes,2)==length(polytopes)-1); 

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);


dataFileName = 'DATA_fcn_VGraph_removeObstacle_polytopeMapForTesting.mat';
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

% Create visibility graph
isConcave = [];

vGraph = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% remove a polytope
indexOfPolytopeForRemoval = 1;

% Update vGraph with new polytope added
[newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
    fcn_VGraph_removeObstacle(...
    vGraph, pointsWithData, pointsWithData(end-1,:), pointsWithData(end,:),...
    polytopes, indexOfPolytopeForRemoval, (-1));

% Check variable types
assert(isnumeric(newVGraph));
assert(isnumeric(newPointsWithData));
assert(isnumeric(newStartPointData));
assert(isnumeric(newFinishPointData));
assert(isstruct(newPolytopes));

% Check variable sizes
NpointsOriginal= length(pointsWithData(:,1));
NpointsRemoved = length(find(pointsWithData(:,4)==indexOfPolytopeForRemoval));
NpointsNew = NpointsOriginal - NpointsRemoved;
assert(size(newVGraph,1)==NpointsNew); 
assert(size(newVGraph,2)==NpointsNew); 
assert(size(newPointsWithData,1)==NpointsNew); 
assert(size(newPointsWithData,2)==5); 
assert(size(newStartPointData,1)==1); 
assert(size(newStartPointData,2)==5); 
assert(size(newFinishPointData,1)==1); 
assert(size(newFinishPointData,2)==5); 
assert(size(newPolytopes,1)==1); 
assert(size(newPolytopes,2)==length(polytopes)-1); 

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);


dataFileName = 'DATA_fcn_VGraph_removeObstacle_polytopeMapForTesting.mat';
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

% Create visibility graph
isConcave = [];

vGraph = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% remove a polytope
indexOfPolytopeForRemoval = 1;

Niterations = 2;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations
    % Update vGraph with new polytope added
    [newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
        fcn_VGraph_removeObstacle(...
        vGraph, pointsWithData, pointsWithData(end-1,:), pointsWithData(end,:),...
        polytopes, indexOfPolytopeForRemoval, ([]));
end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations
    % Update vGraph with new polytope added
    [newVGraph, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
        fcn_VGraph_removeObstacle(...
        vGraph, pointsWithData, pointsWithData(end-1,:), pointsWithData(end,:),...
        polytopes, indexOfPolytopeForRemoval, (-1));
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

%% BUG case: removing one of two obstacles with the same x values
% Points used to be chosen by x and by y separately, so points of the
% wrong obstacle were removed, or some were missed.
figNum = 90001;
fprintf(1,'Figure: %.0f: BUG case, obstacles with the same x values\n',figNum);

polytopes = [...
    fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1]), ...
    fcn_INTERNAL_makePolytope([0 3; 1 3; 1 4; 0 4])];
fcn_INTERNAL_checkRemovals(polytopes, 1, [-1 2], [2 2.1]);
fcn_INTERNAL_checkRemovals(polytopes, 2, [-1 2], [2 2.1]);

%% BUG case: removing an obstacle that touches others
% Three rectangles in a row; the middle one shares two vertices with each
% neighbor
figNum = 90002;
fprintf(1,'Figure: %.0f: BUG case, touching obstacles\n',figNum);

polytopes = [...
    fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1]), ...
    fcn_INTERNAL_makePolytope([1 0; 2 0; 2 1; 1 1]), ...
    fcn_INTERNAL_makePolytope([2 0; 3 0; 3 1; 2 1])];
for ith_poly = 1:3
    fcn_INTERNAL_checkRemovals(polytopes, ith_poly, [-1 0.4], [4 0.6]);
end

%% BUG case: two removals, one after the other
% After the first removal, a polytope's index and the obstacle ID in the
% points table can differ
figNum = 90003;
fprintf(1,'Figure: %.0f: BUG case, two removals\n',figNum);

polytopes = [...
    fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1]), ...
    fcn_INTERNAL_makePolytope([0 3; 1 3; 1 4; 0 4]), ...
    fcn_INTERNAL_makePolytope([3 0; 4 0; 4 1; 3 1])];
fcn_INTERNAL_checkRemovals(polytopes, [1 1], [-1 2], [5 2.1]); % Leaves the third
fcn_INTERNAL_checkRemovals(polytopes, [1 2], [-1 2], [5 2.1]); % Leaves the second

%% BUG case: removing an obstacle from a map without start and finish
figNum = 90004;
fprintf(1,'Figure: %.0f: BUG case, remove without start and finish\n',figNum);

polytopes = [...
    fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1]), ...
    fcn_INTERNAL_makePolytope([0 3; 1 3; 1 4; 0 4])];
fcn_INTERNAL_checkRemovals(polytopes, 1, [], []);

%% BUG case: self-blocked points use the right obstacle after a removal
% fcn_VGraph_selfBlockedPoints uses the obstacle ID in the points table as
% an index into the polytopes. The IDs used to keep their old values after
% a removal, so they pointed to the wrong polytope, or past the last one.
figNum = 90005;
fprintf(1,'Figure: %.0f: BUG case, self-blocked points after a removal\n',figNum);

polytopes = [...
    fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1]), ...
    fcn_INTERNAL_makePolytope([0 3; 1 3; 1 4; 0 4]), ...
    fcn_INTERNAL_makePolytope([3 0; 4 0; 4 1; 3 1])];
polytopes(1).cost = 0.1;
polytopes(2).cost = 0.2;
polytopes(3).cost = 0.3;
pointsWithData = fcn_INTERNAL_makePointsTable(polytopes, [-1 2], [5 2.1]);
isConcave = 0;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

indexToRemove = 1;
[~, newPointsWithData, ~, ~, newPolytopes] = ...
    fcn_VGraph_removeObstacle(...
    vGraph, pointsWithData, pointsWithData(end-1,:), pointsWithData(end,:), polytopes, indexToRemove, (-1));

% The two obstacles left are now numbers 1 and 2, with costs 0.2 and 0.3
expectedCosts = [0.2 0.3];
for ith_poly = 1:2
    testPointData = newPointsWithData(4*(ith_poly-1)+1,:); % First vertex of this obstacle
    [currentObstacleID, selfBlockedCost, pointsWithDataBlockedBySelf] = ...
        fcn_VGraph_selfBlockedPoints(newPolytopes, testPointData, newPointsWithData, (-1));
    assert(currentObstacleID==ith_poly);
    assert(selfBlockedCost==expectedCosts(ith_poly));
    assert(isequal(pointsWithDataBlockedBySelf(:,3), 4*(ith_poly-1)+3)); % Only the opposite corner
end

%% BUG case: edge weights after a removal are the same as starting over
% fcn_VGraph_findEdgeWeights also uses the obstacle ID as an index
figNum = 90006;
fprintf(1,'Figure: %.0f: BUG case, edge weights after a removal\n',figNum);

polytopes = [...
    fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1]), ...
    fcn_INTERNAL_makePolytope([0 3; 1 3; 1 4; 0 4]), ...
    fcn_INTERNAL_makePolytope([3 0; 4 0; 4 1; 3 1])];
polytopes(1).cost = 0.1;
polytopes(2).cost = 0.2;
polytopes(3).cost = 0.3;
pointsWithData = fcn_INTERNAL_makePointsTable(polytopes, [], []);
isConcave = 0;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

indexToRemove = 2;
[~, newPointsWithData, ~, ~, newPolytopes] = ...
    fcn_VGraph_removeObstacle(...
    vGraph, pointsWithData, [], [], polytopes, indexToRemove, (-1));

gapSize = 2;
cGraph         = fcn_VGraph_findEdgeWeights(newPolytopes, newPointsWithData, gapSize, (-1));
expectedPoints = fcn_INTERNAL_makePointsTable(polytopes([1 3]), [], []);
expectedCGraph = fcn_VGraph_findEdgeWeights(polytopes([1 3]), expectedPoints, gapSize, (-1));
assert(isequal(cGraph, expectedCGraph));

%% BUG case: an obstacle added after a removal gets the right ID
figNum = 90007;
fprintf(1,'Figure: %.0f: BUG case, add after a removal\n',figNum);

polytopes = [...
    fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1]), ...
    fcn_INTERNAL_makePolytope([0 3; 1 3; 1 4; 0 4]), ...
    fcn_INTERNAL_makePolytope([3 0; 4 0; 4 1; 3 1])];
pointsWithData = fcn_INTERNAL_makePointsTable(polytopes, [-1 2], [5 2.1]);
isConcave = 0;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

indexToRemove = 1;
[vGraph, pointsWithData, startPointData, finishPointData, polytopesLeft] = ...
    fcn_VGraph_removeObstacle(...
    vGraph, pointsWithData, pointsWithData(end-1,:), pointsWithData(end,:), polytopes, indexToRemove, (-1));
[newVGraph, newPointsWithData, ~, ~, newPolytopes] = ...
    fcn_VGraph_addObstacle(...
    vGraph, pointsWithData, startPointData, finishPointData, polytopesLeft, polytopes(1), (-1));

expectedPoints = fcn_INTERNAL_makePointsTable(newPolytopes, [-1 2], [5 2.1]);
expectedVGraph = fcn_VGraph_clearAndBlockedPointsGlobal(newPolytopes, expectedPoints, expectedPoints, (isConcave), (-1));
assert(isequal(newPointsWithData(:,1:4), expectedPoints(:,1:4)));
assert(isequal(newVGraph, expectedVGraph));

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
    @(badInput) fcn_VGraph_removeObstacle(ones(4), badInput, [], [], square, 1), ...
    'VGraph:removeObstacle:badPointsWithData'};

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

%% BUG case: on a map with a notch, removing brings back the edges of concave mode
figNum = 90008;
fprintf(1,'Figure: %.0f: BUG case, removing an obstacle from a map with a notch\n',figNum);

% The U shape of the test script of fcn_VGraph_addObstacle, and an obstacle
% across the line from its corner 4 to its corner 7
clear polytopes
polytopes(1).vertices = [0 0; 6 0; 6 4; 4 4; 4 2; 2 2; 2 4; 0 4; 0 0];
polytopes(2).vertices = [2.2 3.8; 3.8 3.8; 3.8 4.4; 2.2 4.4; 2.2 3.8];
flagIsNonConvex = 1;
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes, (flagIsNonConvex));
[pointsWithData, startPointData, finishPointData] = ...
    fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-3 7], [25 7], -1);
isConcave = 1;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
assert(isequal(vGraph(4,7), 0));

indexOfPolytopeForRemoval = 2;
[newVGraph, newPointsWithData, ~, ~, newPolytopes] = fcn_VGraph_removeObstacle(...
    vGraph, pointsWithData, startPointData, finishPointData, polytopes, indexOfPolytopeForRemoval, (isConcave), (-1));
fromScratch = fcn_VGraph_clearAndBlockedPointsGlobal(newPolytopes, newPointsWithData, newPointsWithData, (isConcave), (-1));
assert(isequal(newVGraph, fromScratch));
assert(isequal(newVGraph(4,7), 1)); % by hand: the line across the notch is free again

%% TEST case: the older way to call, and removing the only obstacle
figNum = 20911;
fprintf(1,'Figure: %.0f: TEST case, older and newer ways to call\n',figNum);

clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [4 0; 6 0; 6 2; 4 2; 4 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
[pointsWithData, startPointData, finishPointData] = ...
    fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-2 1], [8 1], -1);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));
[older, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
    fcn_VGraph_removeObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, 2, (-1));
newer = fcn_VGraph_removeObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, 2, ([]), (-1));
noOptions = fcn_VGraph_removeObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, 2);
assert(isequal(older, newer));
assert(isequal(older, noOptions));

% With no obstacle left, only the start and the finish are, and they see each other
emptyMap = fcn_VGraph_removeObstacle(older, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes, 1, (-1));
assert(isequal(emptyMap, ones(2)));

%% TEST case: random maps, many with notches, agree with starting over
figNum = 20912;
fprintf(1,'Figure: %.0f: TEST case, random maps\n',figNum);

oldRandomState = rng(20912); % For automatic testing only: the same maps every time
numDifferent = 0;
for ith_map = 1:10
    isConcave = double(ith_map<=6); % six maps with notches, four without
    polytopes = fcn_INTERNAL_randomMap(isConcave);
    [pointsWithData, startPointData, finishPointData] = ...
        fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-1 rand], [3 rand], -1);
    vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
    [newVGraph, newPointsWithData, ~, ~, newPolytopes] = fcn_VGraph_removeObstacle(...
        vGraph, pointsWithData, startPointData, finishPointData, polytopes, randi(6), (isConcave), (-1));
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
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));

calls = {...
    @(value) fcn_VGraph_removeObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, 2, (value), ([])), ...
    @(value) fcn_VGraph_removeObstacle(vGraph, pointsWithData, startPointData, finishPointData, polytopes, 2, (value), (-1))};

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
assert(all(strcmp(errorIDs, 'VGraph:removeObstacle:badIsConcave')));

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

function fcn_INTERNAL_checkRemovals(polytopes, indicesToRemove, startXY, finishXY)
% Removes obstacles one after the other, and checks each result against a
% vGraph computed from scratch for the obstacles that are left
isConcave = 0;

% The map before
pointsWithData = fcn_INTERNAL_makePointsTable(polytopes, startXY, finishXY);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
startPointData  = [];
finishPointData = [];
if ~isempty(startXY)
    startPointData  = pointsWithData(end-1,:);
    finishPointData = pointsWithData(end,:);
end

for indexToRemove = indicesToRemove
    expectedPolytopes = polytopes;
    expectedPolytopes(indexToRemove) = [];

    % Remove the obstacle
    [vGraph, pointsWithData, startPointData, finishPointData, polytopes] = ...
        fcn_VGraph_removeObstacle(...
        vGraph, pointsWithData, startPointData, finishPointData, polytopes, indexToRemove, (-1));

    % The same map, computed from scratch
    expectedPoints = fcn_INTERNAL_makePointsTable(expectedPolytopes, startXY, finishXY);
    expectedVGraph = fcn_VGraph_clearAndBlockedPointsGlobal(expectedPolytopes, expectedPoints, expectedPoints, (isConcave), (-1));

    % The same points table, all five columns
    assert(isequal(pointsWithData, expectedPoints));
    assert(isequal(vGraph, expectedVGraph));
    assert(isequal(polytopes, expectedPolytopes));
    if ~isempty(startXY)
        assert(isequal(startPointData,  pointsWithData(end-1,:)));
        assert(isequal(finishPointData, pointsWithData(end,:)));
    end
end
end % Ends fcn_INTERNAL_checkRemovals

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
