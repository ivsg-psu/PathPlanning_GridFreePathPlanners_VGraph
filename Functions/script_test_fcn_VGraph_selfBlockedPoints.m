% script_test_fcn_VGraph_selfBlockedPoints

% a basic test of calculation of points blocked by a 

% REVISION HISTORY:
%
% As: script_test_fcn_Visibility_selfBlockedPoints
% 
% 2025_08_05 - K. Hayes, kaeleahayes@psu.edu
% - first write of script using
%    % script_test_fcn_Visibility_clearAndBlockedPoints
% 
% 2025_10_03 - K. Hayes
% - fixed bug with missing variables in DEMO case 1
% 
% 2025_11_02 by Sean Brennan, sbrennan@psu.edu
% - changed fcn_BoundedAStar_polytopesGenerateAllPtsTable 
%   % to fcn_Visibility_polytopesGenerateAllPtsTable
%
% As: script_test_fcn_VGraph_selfBlockedPoints
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed script_test_fcn_Visibility_selfBlockedPoints to script_test_fcn_VGraph_selfBlockedPoints
% - Cleared extra figure command out of Inputs section
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added TEST case 20901: inputs of the wrong kind are rejected
% - Checks that a case's own figure has a plot, not that it is the current
%   % figure, which fails at random in hidden runs
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added cases:
%   % an obstacle with a notch (BUG 90001)
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added FAST mode cases 80001 to 80003
% - TEST case 20001 now has an answer to check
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
raw_polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 25],[], ([100 100]), (-1));

% Trim polytopes on edge of boundary
trim_polytopes = fcn_MapGen_polytopesDeleteByAABB( raw_polytopes, [0.1 0.1 99.9 99.9], (-1));

% Shrink polytopes to form obstacle field
polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes, 2.5, (-1));

% Create pointsWithData matrix
startXY = [-2.5, 1];
finishXY = startXY + [4 0];

if 1==1
    % Note: this includes start/finish points now
    pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);
else
    % % OLD:
    % pointsWithData = fcn_BoundedAStar_polytopesGenerateAllPtsTable(shrunk_polytopes, start, finish,-1);
end

testPointData = pointsWithData(6,:);
[currentObstacleID, selfBlockedCost, pointsWithDataBlockedBySelf] = ...
    fcn_VGraph_selfBlockedPoints(polytopes,testPointData,pointsWithData,(figNum));

axis([40 70 60 85])
sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(currentObstacleID));
assert(isnumeric(selfBlockedCost));
assert(isnumeric(pointsWithDataBlockedBySelf));

% Check variable sizes
Npolys = 10;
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

% Two squares that touch along x = 1. By hand: corner 2 of the first square, at
% (1,0), is hidden by its own square from corner 4 only, at (0,1). Corner 5 of
% the second square, at the same place, is hidden from corner 7, at (2,1)
clear polytopes
polytopes(1).vertices = [0 0; 1 0; 1 1; 0 1; 0 0];
polytopes(2).vertices = [1 0; 2 0; 2 1; 1 1; 1 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
[currentObstacleID, ~, blockedPoints] = fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(2,:), pointsWithData, (figNum));
assert(isequal(currentObstacleID,1));
assert(isequal(blockedPoints,pointsWithData(4,:)));
[currentObstacleID, ~, blockedPoints] = fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(5,:), pointsWithData, (-1));
assert(isequal(currentObstacleID,2));
assert(isequal(blockedPoints,pointsWithData(7,:)));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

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

%% FAST mode: an empty figNum gives an answer, and no figure
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
figure(figNum); close(figNum);

%   4---3
%   |   |      from corner 1, only corner 3 is hidden by the square itself
%   1---2
clear polytopes
polytopes(1).vertices = [0 0; 1 0; 1 1; 0 1; 0 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
[currentObstacleID, ~, blockedPoints] = fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData, ([]));
assert(isequal(currentObstacleID,1));
assert(isequal(blockedPoints,pointsWithData(3,:)));

% Make sure plot did NOT open up
assert(isempty(findall(groot,'Type','figure','Number',figNum)));

%% FAST mode: figNum of -1 gives the same answer, and no figure
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

clear polytopes
polytopes(1).vertices = [0 0; 1 0; 1 1; 0 1; 0 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
[normalID, normalCost, normalPoints] = fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData, ([]));
[fastID, fastCost, fastPoints] = fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData, (-1));
assert(isequal(fastID,normalID));
assert(isequal(fastCost,normalCost));
assert(isequal(fastPoints,normalPoints));

% Make sure plot did NOT open up
assert(isempty(findall(groot,'Type','figure','Number',figNum)));

%% FAST mode: compare the speed of normal mode and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);

clear polytopes
polytopes(1).vertices = [0 0; 1 0; 1 1; 0 1; 0 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
Niterations = 50;
tic;
for ith_test = 1:Niterations
    fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData, ([]));
end
slow_method = toc;
tic;
for ith_test = 1:Niterations
    fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData, (-1));
end
fast_method = toc;

% Plot results as bar chart. Which one is faster is not checked: it can change
% by chance on a busy computer
figure(figNum); clf;
X = categorical({'Normal mode','Fast mode'});
X = reordercats(X,{'Normal mode','Fast mode'}); % Forces bars to appear in this exact order, not alphabetized
bar(X,[slow_method fast_method]*1000/Niterations)
ylabel('Execution time (Milliseconds)')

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

%% BUG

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
    @(badInput) fcn_VGraph_selfBlockedPoints(square, badInput, goodPoints), ...
    'VGraph:selfBlockedPoints:badTestPointData';...
    {goodPoints(:,1:4), [goodPoints goodPoints(:,1)], nan(4,5), zeros(0,5), num2cell(goodPoints), goodPoints>0, 'text'}, ...
    @(badInput) fcn_VGraph_selfBlockedPoints(square, goodPoints(1,:), badInput), ...
    'VGraph:selfBlockedPoints:badPointsWithData'};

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

%% BUG case: on an obstacle with a notch, corners seen across the notch are not blocked
figNum = 90001;
fprintf(1,'Figure: %.0f: BUG case, corners of an obstacle with a notch\n',figNum);

%   8---7      4---3
%   |   |      |   |
%   |   6------5   |
%   1--------------2
clear polytopes
polytopes(1).vertices = [0 0; 6 0; 6 4; 4 4; 4 2; 2 2; 2 4; 0 4; 0 0];
flagIsNonConvex = 1;
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes, (flagIsNonConvex));
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);

% By hand: corner 4 sees its neighbors 3 and 5, and 6 and 7 across the notch
testPointData = pointsWithData(4,:);
isConcave = 1;
[~, ~, blockedPoints] = fcn_VGraph_selfBlockedPoints(polytopes, testPointData, pointsWithData, (isConcave), (-1));
assert(isequal(blockedPoints(:,3)', [1 2 8]));

% Convex mode, the default, still blocks every corner but the neighbors, in
% the older way to call and in the newer
[~, ~, blockedPoints] = fcn_VGraph_selfBlockedPoints(polytopes, testPointData, pointsWithData, (-1));
assert(isequal(blockedPoints(:,3)', [1 2 6 7 8]));
[~, ~, blockedPoints] = fcn_VGraph_selfBlockedPoints(polytopes, testPointData, pointsWithData, ([]), (-1));
assert(isequal(blockedPoints(:,3)', [1 2 6 7 8]));

% The first and the last corner are neighbors
[~, ~, blockedPoints] = fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(8,:), pointsWithData, (-1));
assert(isequal(blockedPoints(:,3)', 2:6));

%% TEST case: an isConcave other than 0, 1 or empty gives an error
figNum = 20931;
fprintf(1,'Figure: %.0f: TEST case, a wrong isConcave\n',figNum);

clear polytopes polytopeToAdd
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [4 0; 6 0; 6 2; 4 2; 4 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-2 1], [8 1], -1);

calls = {...
    @(value) fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData, (value), ([])), ...
    @(value) fcn_VGraph_selfBlockedPoints(polytopes, pointsWithData(1,:), pointsWithData, (value), (-1))};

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
assert(all(strcmp(errorIDs, 'VGraph:selfBlockedPoints:badIsConcave')));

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