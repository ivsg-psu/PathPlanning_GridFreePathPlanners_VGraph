% script_test_fcn_VGraph_classifySharedEdges
% Tests: fcn_VGraph_classifySharedEdges

% REVISION HISTORY:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script

% TO-DO:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu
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

%% DEMO case: take every shared edge out of the graph
figNum = 10001;
titleString = sprintf('DEMO case: take every shared edge out of the graph');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Three obstacles that touch: 1 and 2 along x = 2, 1 and 3 along y = 2
clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [2 0; 4 0; 4 2; 2 2; 2 0];
polytopes(3).vertices = [0 2; 2 2; 1.5 4; 0 4; 0 2];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
startXY  = [2 -1.5];
finishXY = [2.6 4.5];
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY, -1);
isConcave = [];
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));

% Call the function
isTraversable = 0; % 0: no shared edge can be used; 1: all of them can
[newVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes, (isTraversable), (figNum));
sgtitle(titleString, 'Interpreter','none');

% Check variable types and sizes
assert(isnumeric(newVGraph));
assert(islogical(isSharedEdge));
assert(isequal(size(newVGraph), size(vGraph)));
assert(isequal(size(isSharedEdge), size(vGraph)));

% Check variable values
assert(any(isSharedEdge,'all'));
assert(isequal(newVGraph, vGraph.*~isSharedEdge));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% DEMO case: one answer for each pair of obstacles
figNum = 10002;
titleString = sprintf('DEMO case: one answer for each pair of obstacles');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% The same map as in the first demo case
clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [2 0; 4 0; 4 2; 2 2; 2 0];
polytopes(3).vertices = [0 2; 2 2; 1.5 4; 0 4; 0 2];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [2 -1.5], [2.6 4.5], -1);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));

% Call the function
isTraversable = zeros(3); % one row and one column per obstacle
isTraversable(1,2) = 1;   % between obstacles 1 and 2 a path can pass
isTraversable(2,1) = 1;
newVGraph = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes, (isTraversable), (figNum));
sgtitle(titleString, 'Interpreter','none');

% The edge along x = 2 stays, the one along y = 2 goes. Corners 2 and 3 are
% at (2,0) and (2,2), corner 4 is at (0,2)
assert(newVGraph(2,3)==1);
assert(newVGraph(3,4)==0);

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

%% TEST case: hand-checked shared edges, and the paths with and without them
figNum = 20001;
fprintf(1,'Figure: %.0f: TEST case, hand-checked shared edges\n',figNum);

%   4-----3 8-----7
%   |      |      |        two squares that touch along x = 2: corners 2 and
%   1-----2 5-----6        5 are at (2,0), corners 3 and 8 at (2,2)
clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [2 0; 4 0; 4 2; 2 2; 2 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [2 -1], [2 3], -1);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));

% By hand: the shared side joins (2,0) and (2,2), and each has two points
expectedShared = false(10);
expectedShared([2 5],[3 8]) = true;
expectedShared([3 8],[2 5]) = true;

% Not traversable is the default. Between the points in one place, 2 and 5,
% the graph keeps its edge: that is no move along the side
[closedVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes);
assert(isequal(isSharedEdge, expectedShared));
assert(isequal(closedVGraph, vGraph.*~expectedShared));
assert(closedVGraph(2,5)==1);

% Traversable: the same edges are found, and the graph stays as it was
[openVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes, (1), (-1));
assert(isequal(isSharedEdge, expectedShared));
assert(isequal(openVGraph, vGraph));

% The shortest path, by hand: 4 long between the squares, or around one of
% them, by two slanted lines of sqrt(5) and one side of 2
pointsXY = pointsWithData(:,1:2);
[fromIDs, toIDs] = find(triu(openVGraph,1));
[~, pathLength] = shortestpath(graph(fromIDs, toIDs, vecnorm(pointsXY(fromIDs,:)-pointsXY(toIDs,:),2,2), 10), 9, 10);
assert(abs(pathLength - 4) < 1e-9);
[fromIDs, toIDs] = find(triu(closedVGraph,1));
[~, pathLength] = shortestpath(graph(fromIDs, toIDs, vecnorm(pointsXY(fromIDs,:)-pointsXY(toIDs,:),2,2), 10), 9, 10);
assert(abs(pathLength - (2 + 2*sqrt(5))) < 1e-9);

%% TEST case: a side shared in part, and obstacles that share no side
figNum = 20002;
fprintf(1,'Figure: %.0f: TEST case, a side shared in part\n',figNum);

%   4---3
%   |   8---7      a tall and a short obstacle: only the part of x = 2 from
%   |   5---6      y = 1 to y = 3, between corners 5 and 8, is shared
%   1---2
clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 4; 0 4; 0 0];
polytopes(2).vertices = [2 1; 4 1; 4 3; 2 3; 2 1];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));
[newVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes, (0), (-1));
expectedShared = false(8);
expectedShared(5,8) = true;
expectedShared(8,5) = true;
assert(isequal(isSharedEdge, expectedShared));
assert(newVGraph(2,5)==1); % the free parts of the long side stay
assert(newVGraph(3,8)==1);

% Obstacles that meet at a corner only, or have a gap, share no side
for secondCorner = {[2 2], [2.1 0]}
    clear polytopes
    polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
    polytopes(2).vertices = polytopes(1).vertices + secondCorner{1};
    polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
    pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
    vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));
    [newVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes, (0), (-1));
    assert(~any(isSharedEdge,'all'));
    assert(isequal(newVGraph, vGraph));
end

% One obstacle has nothing to share
polytopes = polytopes(1);
[newVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(vGraph(1:4,1:4), pointsWithData(1:4,:), polytopes, (0), (-1));
assert(~any(isSharedEdge,'all'));
assert(isequal(newVGraph, vGraph(1:4,1:4)));

%% TEST case: in a sheet of obstacles without gaps, every inner side is shared
figNum = 20003;
fprintf(1,'Figure: %.0f: TEST case, a sheet of obstacles without gaps\n',figNum);

% A Voronoi tiling, whose sides have any slope. A second way to know the
% shared edges: both ends of the edge are corners of the same two obstacles
polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset',[11 21]);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
numPoints = size(pointsWithData,1);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));
[newVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes, (0), (-1));

isCornerOf = false(numPoints, length(polytopes));
for ith_poly = 1:length(polytopes)
    isCornerOf(:,ith_poly) = ismembertol(pointsWithData(:,1:2), [polytopes(ith_poly).xv' polytopes(ith_poly).yv'], 1e-6, 'ByRows', true);
end
isSamePlace = hypot(pointsWithData(:,1)-pointsWithData(:,1)', pointsWithData(:,2)-pointsWithData(:,2)') < 1e-6;
expectedShared = double(isCornerOf)*double(isCornerOf)' >= 2 & ~isSamePlace & vGraph==1;
assert(nnz(expectedShared) > 50);
assert(isequal(isSharedEdge, expectedShared));
assert(isequal(newVGraph, vGraph.*~expectedShared));
assert(isequal(newVGraph, newVGraph'));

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

%% FAST mode: an empty figNum and a figNum of -1 give the same, and no figure
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum, and figNum=-1\n',figNum);

clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [2 0; 4 0; 4 2; 2 2; 2 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));

numFiguresBefore = length(findall(groot,'Type','figure'));
[normalVGraph, normalShared] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes, ([]), ([]));
[fastVGraph, fastShared] = fcn_VGraph_classifySharedEdges(vGraph, pointsWithData, polytopes, ([]), (-1));
assert(isequal(normalVGraph, fastVGraph));
assert(isequal(normalShared, fastShared));
assert(nnz(fastShared)==8);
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

%% BUG

%% TEST case: inputs of the wrong kind give this function's own error
figNum = 20901;
fprintf(1,'Figure: %.0f: TEST case, inputs of the wrong kind\n',figNum);

square.xv = [0 1 1 0];
square.yv = [0 0 1 1];
goodPoints = [0 0 1 1 1; 1 0 2 1 0; 1 1 3 1 0; 0 1 4 1 2]; % [x y point_id obs_id beg_end]
twoSquares = [square square];

% Each row: bad inputs, a call that uses one of them, and the error it must give
cases = {...
    {ones(4,3), nan(4), {1, 2}, 'text'}, ...
    @(badInput) fcn_VGraph_classifySharedEdges(badInput, goodPoints, square), ...
    'VGraph:classifySharedEdges:badVGraph'; ...
    {goodPoints(:,1:4), nan(4,5), zeros(0,5), num2cell(goodPoints), 'text'}, ...
    @(badInput) fcn_VGraph_classifySharedEdges(ones(4), badInput, square), ...
    'VGraph:classifySharedEdges:badPointsWithData'; ...
    {2, nan, [0 1], ones(3), [0 1; 0 0], 'text', {1}}, ...
    @(badInput) fcn_VGraph_classifySharedEdges(ones(4), goodPoints, twoSquares, (badInput)), ...
    'VGraph:classifySharedEdges:badIsTraversable'};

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
