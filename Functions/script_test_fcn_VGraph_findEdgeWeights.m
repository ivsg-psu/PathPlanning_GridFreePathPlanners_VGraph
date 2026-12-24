% script_test_fcn_VGraph_findEdgeWeights
% Tests: fcn_VGraph_findEdgeWeights

% REVISION HISTORY:
% 
% As: fcn_general_calculation_euclidean_point_to_point_distance
% 
% 2022_11_01 by S. Harnett
% - first write of script
%
% As: fcn_BoundedAStar_findEdgeWeights
% 
% 2025_07_08 - K. Hayes, kxh1031@psu.edu
% - Replaced fcn_general_calculation_euclidean_point_to_point_distance
%   % with vector sum method 
% 
% 2025_08_07 - K. Hayes 
% - moved test to new script 
% - fixed script formatting
% - moved plotting to function debug 
% 
% 2025_10_03 - K. Hayes
% - fixed bug causing assertion failure in DEMO case 1
% 
% 2025_11_02 by Sean Brennan, sbrennan@psu.edu
% - changed fcn_BoundedAStar_polytopesGenerateAllPtsTable 
%   % to fcn_Visibility_polytopesGenerateAllPtsTable
%   % WARNING: inputs/outputs to this changed slightly. Function needs to 
%   % be rechecked
%
% As: fcn_VGraph_findEdgeWeights
% 
% 2025_11_06 by Sean Brennan, sbrennan@psu.edu
% - Renamed function
%   % * from fcn_BoundedAStar_findEdgeWeights
%   % * to fcn_VGraph_findEdgeWeights
% - Cleaned up variable naming:
%   % * From fig+_num to figNum
%   % * From all+_pts to pointsWithData
%   % * From ga+_size to gapSize
%   % * From cg+raph to cost+Graph
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Cleaned up variable naming in all functions
%   % cos+tGraph to cGraph
%   % vgra+ph to vGraph
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added TEST case 20901: inputs of the wrong kind are rejected
% - Checks that a case's own figure has a plot, not that it is the current
%   % figure, which fails at random in hidden runs
% - Finds its data through the path, and never writes into the repo
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added cases:
%   % costs worked out by hand (TEST 20911 to 20914)

% TO-DO:
% - (add items here)


%%%%%%%%%%%%%%§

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

%% DEMO case: find edge weights
figNum = 10001;
titleString = sprintf('DEMO case: find edge weights');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

fileName = 'DATA_testing_fcn_VGraph_findEdgeWeights.mat';
fullPath = which(fileName); % The Data folder is on the path
if (1==0) && exist(fullPath, 'file')
    load(fullPath,'polytopes','pointsWithData','gapSize');
else

    %%%%%%%%%%
    mapStretch = [1 1];
    set_range = [11 15];

    rng(1234);

    Nsets = 1;
    seedGeneratorNames  = cell(Nsets,1);
    seedGeneratorRanges = cell(Nsets,1);
    AABBs               = cell(Nsets,1);
    mapStretchs        = cell(Nsets,1);

    ith_set = 0;

    ith_set = ith_set+1;
    seedGeneratorNames{ith_set,1} = 'haltonset';
    seedGeneratorRanges{ith_set,1} = set_range;
    AABBs{ith_set,1} = [0 0 1 1];
    mapStretchs{ith_set,1} = mapStretch;

    [tiled_polytopes] = fcn_MapGen_generatePolysFromSeedGeneratorNames(...
        seedGeneratorNames,...  % string or cellArrayOf_strings with the name of the seed generator to use
        seedGeneratorRanges,... % vector or cellArrayOf_vectors with the range of points from generator to use
        (AABBs),...             % vector or cellArrayOf_vectors with the axis-aligned bounding box for each generator to use
        (mapStretchs),...       % vector or cellArrayOf_vectors to specify how to stretch X and Y axis for each set
        (figNum));

    % shink the polytopes so that they are no longer tiled
    gapSize = 0.05; % desired cut distance
    polytopes = fcn_MapGen_polytopesShrinkEvenly(tiled_polytopes,gapSize, figNum);

    % Generate all points table
    start_xy = [0 0];
    finish_xy = [0 0];
    if 1==1
        pointsWithDataRaw = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes,start_xy,finish_xy,-1);
        % Remove start and end
        pointsWithData = pointsWithDataRaw(1:end-2,:);
    else
        % % OLD:
        % pointsWithData = fcn_BoundedAStar_polytopesGenerateAllPtsTable(polytopes,start_xy,finish_xy,-1);
    end
    
    %%%%%


end

% Calculate weighted visibility graph (cost graph)
[cGraph, vGraph] = fcn_VGraph_findEdgeWeights(polytopes, pointsWithData, gapSize, figNum);

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(cGraph));
assert(isnumeric(vGraph));

% Check variable sizes
Npoly = 5;
assert(isequal(Npoly,length(polytopes))); 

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

%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

% map_name = "HST 1 100 SQT 0 1 0 1 SMV 0.01 0.001 1e-6 1111";
% plot_flag = 1; 
% disp_name = 0; 
% 
% line_style = 'r-';
% line_width = 2;
% 
% Niterations = 10;
% 
% % Do calculation without pre-calculation
% tic;
% for ith_test = 1:Niterations
%     % Call the function
%     [polytopes, h_fig] = fcn_MapGen_generatePolysFromName(map_name, plot_flag, disp_name, ([]), (line_style), (line_width));
% end
% slow_method = toc;
% 
% % Do calculation with pre-calculation, FAST_MODE on
% tic;
% for ith_test = 1:Niterations
%     % Call the function
%     [polytopes, h_fig] = fcn_MapGen_generatePolysFromName(map_name, plot_flag, disp_name, (-1), (line_style), (line_width));
% end
% fast_method = toc;
% 
% % Make sure plot did NOT open up
% figHandles = get(groot, 'Children');
% assert(~any(figHandles==figNum));
% 
% % Plot results as bar chart
% figure(373737);
% clf;
% hold on;
% 
% X = categorical({'Normal mode','Fast mode'});
% X = reordercats(X,{'Normal mode','Fast mode'}); % Forces bars to appear in this exact order, not alphabetized
% Y = [slow_method fast_method ]*1000/Niterations;
% bar(X,Y)
% ylabel('Execution time (Milliseconds)')
% 
% 
% % Make sure plot did NOT open up
% figHandles = get(groot, 'Children');
% assert(~any(figHandles==figNum));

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
    @(badInput) fcn_VGraph_findEdgeWeights(square, badInput, 1), ...
    'VGraph:findEdgeWeights:badPointsWithData'};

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

%% TEST case: hand-checked costs around and through two squares
figNum = 20911;
fprintf(1,'Figure: %.0f: TEST case, hand-checked costs around and through\n',figNum);

%      4-----3     8-----7
%  9   |     |     |     |   10       corner 1 is at (0,0), corner 2 at (2,0)
%      1-----2     5-----6
clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [4 0; 6 0; 6 2; 4 2; 4 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
polytopes(1).cost = 0.5; % half as hard again as free space
polytopes(2).cost = 1;   % twice as hard as free space
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-2 1], [8 1], -1);
gapSize = 2;

% By hand: [from, to, cost]. The first 16 are free lines and cost their
% length. The last four are the diagonals, through a square: 1 + cost times
% their length
edgesByHand = [...
    1 2 2; 2 3 2; 3 4 2; 4 1 2; ...
    5 6 2; 6 7 2; 7 8 2; 8 5 2; ...
    2 5 2; 3 8 2; 2 8 sqrt(8); 3 5 sqrt(8); ...
    9 1 sqrt(5); 9 4 sqrt(5); ...
    10 6 sqrt(5); 10 7 sqrt(5); ...
    1 3 1.5*sqrt(8); 2 4 1.5*sqrt(8); ...
    5 7 2*sqrt(8); 6 8 2*sqrt(8)];
expectedCosts = inf(10);
expectedCosts(sub2ind([10 10], edgesByHand(:,1), edgesByHand(:,2))) = edgesByHand(:,3);
expectedCosts = min(expectedCosts, expectedCosts');

[cGraph, vGraph] = fcn_VGraph_findEdgeWeights(polytopes, pointsWithData, gapSize, (-1));
assert(isequal(isinf(cGraph), isinf(expectedCosts)));
isEdge = ~isinf(expectedCosts);
assert(max(abs(cGraph(isEdge) - expectedCosts(isEdge))) < 1e-9);

% vGraph holds the free lines only
assert(isequal(nnz(triu(vGraph,1)), 16));
assert(isequal(vGraph(1,3), 0));

%% TEST case: a planner goes through a cheap obstacle and around a costly one
figNum = 20912;
fprintf(1,'Figure: %.0f: TEST case, through or around\n',figNum);

% From corner 1 at (0,0) to corner 3 at (3,3): around is 6, through is
% 1 + cost times sqrt(18) = 4.24. Through is shorter below a cost of 0.414
clear polytopes
polytopes(1).vertices = [0 0; 3 0; 3 3; 0 3; 0 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
costsToTry = [0 0.4 0.45 2];
for ith_cost = 1:length(costsToTry)
    polytopes(1).cost = costsToTry(ith_cost);
    edgeWeights = fcn_VGraph_findEdgeWeights(polytopes, pointsWithData, 1, (-1));
    edgeWeights(isinf(edgeWeights)) = 0; % digraph reads 0 as "no edge"
    [pathIDs, pathLength] = shortestpath(digraph(edgeWeights), 1, 3);
    assert(isequal(length(pathIDs)==2, costsToTry(ith_cost)<0.41));
    assert(abs(pathLength - min(6, (1+costsToTry(ith_cost))*sqrt(18))) < 1e-9);
end

%% TEST case: touching obstacles share the cheaper cost
figNum = 20913;
fprintf(1,'Figure: %.0f: TEST case, touching obstacles\n',figNum);

% Two squares with a common side, from (2,0) to (2,2). Each has its own copy
% of the two shared corners: points 2 and 3, and points 5 and 8
clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [2 0; 4 0; 4 2; 2 2; 2 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
polytopes(1).cost = 0.5;
polytopes(2).cost = 1;
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
gapSize = 0;
cGraph = fcn_VGraph_findEdgeWeights(polytopes, pointsWithData, gapSize, (-1));
assert(abs(cGraph(1,3) - 1.5*sqrt(8)) < 1e-9); % through square 1
assert(abs(cGraph(5,7) - 2*sqrt(8)) < 1e-9);   % through square 2
assert(abs(cGraph(1,8) - 1.5*sqrt(8)) < 1e-9); % point 8 is the same corner as point 3
assert(abs(cGraph(3,6) - 2*sqrt(8)) < 1e-9);   % point 3 is the same corner as point 8
assert(abs(cGraph(2,3) - 2) < 1e-9);           % the common side is free
assert(isinf(cGraph(1,7)));                    % through both squares: not a single obstacle

%% TEST case: a line that leaves an obstacle through its notch is not a way through
figNum = 20914;
fprintf(1,'Figure: %.0f: TEST case, an obstacle with a notch\n',figNum);

%   8---7      4---3
%   |   |      |   |
%   |   6------5   |
%   1--------------2
clear polytopes
polytopes(1).vertices = [0 0; 6 0; 6 4; 4 4; 4 2; 2 2; 2 4; 0 4; 0 0];
flagIsNonConvex = 1;
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes, (flagIsNonConvex));
polytopes(1).cost = 1;
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);
cGraph = fcn_VGraph_findEdgeWeights(polytopes, pointsWithData, 1, (-1));
assert(abs(cGraph(4,7) - 2) < 1e-9);           % across the notch, in free space
assert(abs(cGraph(1,5) - 2*sqrt(20)) < 1e-9);  % inside the U
assert(isinf(cGraph(3,6)));                    % partly inside, partly in the notch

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
