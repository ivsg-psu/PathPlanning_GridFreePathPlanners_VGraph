% script_test_fcn_VGraph_costCalculate
% Tests: fcn_VGraph_costCalculate

% REVISION HISTORY:
% 
% 2025_11_16 by Sean Brennan, sbrennan@psu.edu
% - first write of script
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Cleaned up variable naming in all functions
%   % fig+_num to figNum
%   % vis+ibilityMatrix to vGraph
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added TEST case 20901: inputs of the wrong kind are rejected
% - Added TEST cases from 20911 on: answers worked out by hand
% - Checks that a case's own figure has a plot, not that it is the current
%   % figure, which fails at random in hidden runs
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added TEST cases 20912 to 20914: the two costs of a move plus what is
%   % left to go
% - Added BUG case 90001: plotting a graph without any edge

% TO-DO:
% - set up fast mode tests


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

%% DEMO case: Two polytopes with clear space right down middle, cost calculation based on "distance to finish"
figNum = 10001;
titleString = sprintf('DEMO case: Two polytopes with clear space right down middle, cost calculation based on "distance to finish"');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Load some test data 
dataSetNumber = 1; % Two polytopes with clear space right down middle
[pointsWithData, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData_costCalculate(dataSetNumber);

% Plot the polytopes
fcn_INTERNAL_plotPolytopes(polytopes, figNum)
axis(goodAxis);

modeString = 'distance from finish';

% Call the function
cGraph = ...
    fcn_VGraph_costCalculate(...
    vGraph, pointsWithData, modeString, ...
    (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(cGraph));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(cGraph,1)==Npoints); 
assert(size(cGraph,1)==Npoints); 

% Check variable values
assert(round(max(cGraph(~isinf(cGraph)),[],'all'))==8);
assert(round(min(cGraph(~isinf(cGraph)),[],'all'))==0); 

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));



%% DEMO case: Three polytopes with clear space right down middle, cost calculation based on "distance to finish"
figNum = 10002;
titleString = sprintf('DEMO case: Three polytopes with clear space right down middle, cost calculation based on "distance to finish"');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load some test data 
dataSetNumber = 2; % Two polytopes with clear space right down middle
[pointsWithData, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData_costCalculate(dataSetNumber);

% Plot the polytopes
fcn_INTERNAL_plotPolytopes(polytopes, figNum)
axis(goodAxis);

modeString = 'distance from finish';

% Call the function
cGraph = ...
    fcn_VGraph_costCalculate(...
    vGraph, pointsWithData, modeString, ...
    (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(cGraph));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(cGraph,1)==Npoints); 
assert(size(cGraph,1)==Npoints); 

% Check variable values
assert(round(max(cGraph(~isinf(cGraph)),[],'all'))==8);
assert(round(min(cGraph(~isinf(cGraph)),[],'all'))==0); 

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% DEMO case: Three polytopes, cost calculation based on "distance to finish"
figNum = 10003;
titleString = sprintf('DEMO case: Three polytopes, cost calculation based on "distance to finish"');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load some test data 
dataSetNumber = 3; % Two polytopes with clear space right down middle
[pointsWithData, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData_costCalculate(dataSetNumber);

% Plot the polytopes
fcn_INTERNAL_plotPolytopes(polytopes, figNum)
axis(goodAxis);

modeString = 'distance from finish';

% Call the function
cGraph = ...
    fcn_VGraph_costCalculate(...
    vGraph, pointsWithData, modeString, ...
    (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(cGraph));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(cGraph,1)==Npoints); 
assert(size(cGraph,1)==Npoints); 

% Check variable values
% assert(round(max(cGraph(~isinf(cGraph)),[],'all'))==8);
% assert(round(min(cGraph(~isinf(cGraph)),[],'all'))==0); 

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

%% TEST case: Two polytopes with clear space right down middle, "movement distance" test
figNum = 20001;
titleString = sprintf('TEST case: Two polytopes with clear space right down middle, cost calculation based on "movement distance"');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load some test data 
dataSetNumber = 1; % Two polytopes with clear space right down middle
[pointsWithData, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData_costCalculate(dataSetNumber);

% Plot the polytopes
fcn_INTERNAL_plotPolytopes(polytopes, figNum)
axis(goodAxis);

modeString = 'movement distance';

% Call the function
cGraph = ...
    fcn_VGraph_costCalculate(...
    vGraph, pointsWithData, modeString, ...
    (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(cGraph));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(cGraph,1)==Npoints); 
assert(size(cGraph,1)==Npoints); 

% Check variable values
assert(round(max(cGraph(~isinf(cGraph)),[],'all'))==8);
assert(round(min(cGraph(~isinf(cGraph)),[],'all'))==1); 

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

%% Basic example - NO FIGURE
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
figure(figNum); close(figNum);

% Load some test data 
dataSetNumber = 1; % Two polytopes with clear space right down middle
[pointsWithData, vGraph, ~, ~] = fcn_INTERNAL_loadExampleData_costCalculate(dataSetNumber);

% % Plot the polytopes
% fcn_INTERNAL_plotPolytopes(polytopes, figNum)
% axis(goodAxis);

modeString = 'distance from finish';

% Call the function
cGraph = ...
    fcn_VGraph_costCalculate(...
    vGraph, pointsWithData, modeString, ...
    ([]));

% Check variable types
assert(isnumeric(cGraph));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(cGraph,1)==Npoints); 
assert(size(cGraph,1)==Npoints); 

% Check variable values
assert(round(max(cGraph(~isinf(cGraph)),[],'all'))==8);
assert(round(min(cGraph(~isinf(cGraph)),[],'all'))==0); 

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

% Load some test data 
dataSetNumber = 1; % Two polytopes with clear space right down middle
[pointsWithData, vGraph, ~, ~] = fcn_INTERNAL_loadExampleData_costCalculate(dataSetNumber);

% % Plot the polytopes
% fcn_INTERNAL_plotPolytopes(polytopes, figNum)
% axis(goodAxis);

modeString = 'distance from finish';

% Call the function
cGraph = ...
    fcn_VGraph_costCalculate(...
    vGraph, pointsWithData, modeString, ...
    (-1));

% Check variable types
assert(isnumeric(cGraph));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(cGraph,1)==Npoints); 
assert(size(cGraph,1)==Npoints); 

% Check variable values
assert(round(max(cGraph(~isinf(cGraph)),[],'all'))==8);
assert(round(min(cGraph(~isinf(cGraph)),[],'all'))==0); 

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

% Load some test data 
dataSetNumber = 1; % Two polytopes with clear space right down middle
[pointsWithData, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData_costCalculate(dataSetNumber);

% % Plot the polytopes
% fcn_INTERNAL_plotPolytopes(polytopes, figNum)
% axis(goodAxis);

modeString = 'distance from finish';
 
Niterations = 10;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations
    % Call the function
    cGraph = ...
        fcn_VGraph_costCalculate(...
        vGraph, pointsWithData, modeString, ...
        ([]));
end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations
    % Call the function
    cGraph = ...
        fcn_VGraph_costCalculate(...
        vGraph, pointsWithData, modeString, ...
        (-1));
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

%% BUG case: plotting a graph in which no point sees another
figNum = 90001;
titleString = sprintf('BUG case: a graph without any edge can be plotted');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

pointsWithData = [0 0 1 1 1; 2 0 2 1 0; 2 2 3 1 2; -2 1 4 -1 1; 5 1 5 -1 2];
cGraph = fcn_VGraph_costCalculate(eye(5), pointsWithData, ('movement distance'), (figNum));
sgtitle(titleString, 'Interpreter','none');

assert(all(isinf(cGraph),'all')); % staying in place is not a move
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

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
    {ones(4,2), nan(4), {1, 2, 3}, true(4), 'text'}, ...
    @(badInput) fcn_VGraph_costCalculate(badInput, goodPoints), ...
    'VGraph:costCalculate:badVGraph';...
    {goodPoints(:,1:4), [goodPoints goodPoints(:,1)], nan(4,5), zeros(0,5), num2cell(goodPoints), goodPoints>0, 'text', goodPoints(1:3,:)}, ...
    @(badInput) fcn_VGraph_costCalculate(ones(4), badInput), ...
    'VGraph:costCalculate:badPointsWithData'};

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

%% TEST case: hand-checked costs for two squares between start and finish
figNum = 20911;
fprintf(1,'Figure: %.0f: TEST case, hand-checked costs\n',figNum);

%      4-----3     8-----7
%  9   |     |     |     |   10       corner 1 is at (0,0), corner 2 at (2,0)
%      1-----2     5-----6
pointsWithData = [...
    0 0 1 1 1; 2 0 2 1 0; 2 2 3 1 0; 0 2 4 1 2; ...
    4 0 5 2 1; 6 0 6 2 0; 6 2 7 2 0; 4 2 8 2 2; ...
    -2 1 9 -1 1; 8 1 10 -1 2];

% By hand: [from, to, length] of every edge
edgesByHand = [...
    1 2 2; 2 3 2; 3 4 2; 4 1 2; ...
    5 6 2; 6 7 2; 7 8 2; 8 5 2; ...
    2 5 2; 3 8 2; 2 8 sqrt(8); 3 5 sqrt(8); ...
    9 1 sqrt(5); 9 4 sqrt(5); ...
    10 6 sqrt(5); 10 7 sqrt(5)];
edgesByHand = [edgesByHand; edgesByHand(:,[2 1 3])]; % Both directions
edgePositions = sub2ind([10 10], edgesByHand(:,1), edgesByHand(:,2));
vGraph = eye(10);
vGraph(edgePositions) = 1;

% Movement distance: each edge costs its own length, all else costs Inf
expectedCosts = inf(10);
expectedCosts(edgePositions) = edgesByHand(:,3);
cGraph = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement distance'), (-1));
assert(isequal(isinf(cGraph), isinf(expectedCosts)));
assert(max(abs(cGraph(edgePositions) - expectedCosts(edgePositions))) < 1e-9);

% The shortest path goes along the bottom, or along the top: two slanted
% lines, two squares' sides and the gap between them
edgeWeights = cGraph;
edgeWeights(isinf(edgeWeights)) = 0; % digraph reads 0 as "no edge"
[pathIDs, pathLength] = shortestpath(digraph(edgeWeights), 9, 10);
assert(isequal(pathIDs, [9 1 2 5 6 10]) || isequal(pathIDs, [9 4 3 8 7 10]));
assert(abs(pathLength - (6 + 2*sqrt(5))) < 1e-9);

% Distance from finish: each edge costs the distance from its "to" point to
% the finish at (8,1), by hand
distancesByHand = sqrt([65 37 37 65 17 5 5 17 100 0]);
expectedCosts = inf(10);
expectedCosts(edgePositions) = distancesByHand(edgesByHand(:,2));
cGraph = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('distance from finish'), (-1));
assert(isequal(isinf(cGraph), isinf(expectedCosts)));
assert(max(abs(cGraph(edgePositions) - expectedCosts(edgePositions))) < 1e-9);

%% TEST case: hand-checked costs of a move plus what is left to go
figNum = 20912;
fprintf(1,'Figure: %.0f: TEST case, hand-checked costs of a move plus what is left\n',figNum);

%      4-----3     8-----7
%  9   |     |     |     |   10       corner 1 is at (0,0), corner 2 at (2,0)
%      1-----2     5-----6
pointsWithData = [...
    0 0 1 1 1; 2 0 2 1 0; 2 2 3 1 0; 0 2 4 1 2; ...
    4 0 5 2 1; 6 0 6 2 0; 6 2 7 2 0; 4 2 8 2 2; ...
    -2 1 9 -1 1; 8 1 10 -1 2];

% By hand: [from, to, length] of every edge
edgesByHand = [...
    1 2 2; 2 3 2; 3 4 2; 4 1 2; ...
    5 6 2; 6 7 2; 7 8 2; 8 5 2; ...
    2 5 2; 3 8 2; 2 8 sqrt(8); 3 5 sqrt(8); ...
    9 1 sqrt(5); 9 4 sqrt(5); ...
    10 6 sqrt(5); 10 7 sqrt(5)];
edgesByHand = [edgesByHand; edgesByHand(:,[2 1 3])]; % Both directions
edgePositions = sub2ind([10 10], edgesByHand(:,1), edgesByHand(:,2));
vGraph = eye(10);
vGraph(edgePositions) = 1;

% By hand: what is left from each point to the finish at (8,1), in a straight
% line, and along the shortest route around the squares
straightByHand = sqrt([65 37 37 65 17 5 5 17 100 0]);
routeByHand = [6 4 4 6 2 0 0 2 6 0] + sqrt(5)*[1 1 1 1 1 1 1 1 2 0];

modesAndRemainders = {...
    'movement plus distance from finish', straightByHand; ...
    'movement plus route to finish', routeByHand};
for ith_mode = 1:2
    cGraph = fcn_VGraph_costCalculate(vGraph, pointsWithData, (modesAndRemainders{ith_mode,1}), (-1));
    remainders = modesAndRemainders{ith_mode,2};
    expectedCosts = inf(10);
    expectedCosts(edgePositions) = edgesByHand(:,3) + remainders(edgesByHand(:,2))';
    assert(isequal(isinf(cGraph), isinf(expectedCosts)));
    assert(max(abs(cGraph(edgePositions) - expectedCosts(edgePositions))) < 1e-9);
end

%% TEST case: a greedy planner with 'movement plus route to finish' finds the shortest path
figNum = 20913;
fprintf(1,'Figure: %.0f: TEST case, greedy planner compared with the shortest path\n',figNum);

% Random points, of which about a third see each other. The greedy planner
% takes the cheapest next move each time, and never goes back to a point.
rng(1);
numCompared = 0;
for ith_graph = 1:50
    numPoints = 12;
    pointsWithData = [10*rand(numPoints,2) (1:numPoints)' -ones(numPoints,1) zeros(numPoints,1)];
    isEdge = triu(rand(numPoints)<0.35, 1);
    vGraph = double(isEdge | isEdge' | eye(numPoints));
    startID = numPoints - 1;

    % The answer to compare with: MATLAB's own shortest path
    [fromIDs, toIDs] = find(isEdge);
    edgeLengths = vecnorm(pointsWithData(fromIDs,1:2) - pointsWithData(toIDs,1:2), 2, 2);
    [~, shortestLength] = shortestpath(graph(fromIDs, toIDs, edgeLengths, numPoints), startID, numPoints);
    if isinf(shortestLength)
        continue % the finish cannot be reached
    end

    cGraph = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement plus route to finish'), (-1));
    greedyLength = fcn_INTERNAL_walkGreedy(cGraph, pointsWithData(:,1:2), startID);
    assert(abs(greedyLength - shortestLength) < 1e-9);
    assert(abs(min(cGraph(startID,:)) - shortestLength) < 1e-9);

    % The straight line can mislead the planner, but never beat that path
    cGraph = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement plus distance from finish'), (-1));
    greedyLength = fcn_INTERNAL_walkGreedy(cGraph, pointsWithData(:,1:2), startID);
    assert(greedyLength > shortestLength - 1e-9);
    numCompared = numCompared + 1;
end
assert(numCompared > 30);

%% TEST case: points in one place, and a finish that cannot be reached
figNum = 20914;
fprintf(1,'Figure: %.0f: TEST case, points in one place, and a finish that cannot be reached\n',figNum);

% Points 1 and 2 are corners of two touching obstacles, in one place: the
% move between them is 0 long, and is still a move. The only route goes by
% both: 3 to 1 (3 long), 1 to 2 (0 long), 2 to 4 (4 long).
pointsWithData = [3 0 1 1 1; 3 0 2 2 1; 0 0 3 -1 1; 7 0 4 -1 2];
vGraph = eye(4);
vGraph([1 3],[1 3]) = 1;
vGraph([1 2],[1 2]) = 1;
vGraph([2 4],[2 4]) = 1;
cGraph = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement plus route to finish'), (-1));
assert(abs(cGraph(3,1) - 7) < 1e-9);
assert(abs(cGraph(1,2) - 4) < 1e-9);
assert(abs(cGraph(2,4) - 4) < 1e-9);

% Without the last line the finish cannot be reached: every move costs Inf,
% and the plot still works
figure(figNum); clf;
vGraph(2,4) = 0;
vGraph(4,2) = 0;
cGraph = fcn_VGraph_costCalculate(vGraph, pointsWithData, ('movement plus route to finish'), (figNum));
assert(all(isinf(cGraph),'all'));
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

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

function INTERNAL_plot_results(tempXYdata,cell_array_of_entry_indices,cell_array_of_lap_indices,cell_array_of_exit_indices,figNum) %#ok<DEFNU>
figure(figNum);
clf

% Make first subplot
subplot(1,3,1);  
axis square
hold on;
title('Laps');
legend_text = {};
    
for ith_lap = 1:length(cell_array_of_lap_indices)
    plot(tempXYdata(cell_array_of_lap_indices{ith_lap},1),tempXYdata(cell_array_of_lap_indices{ith_lap},2),'.-','Linewidth',3);
    legend_text = [legend_text, sprintf('Lap %d',ith_lap)]; %#ok<AGROW>    
end
h_legend = legend(legend_text);
set(h_legend,'AutoUpdate','off');
temp1 = axis;

% Make second subplot
subplot(1,3,2);  
axis square
hold on;
title('Entry');
legend_text = {};
    
for ith_lap = 1:length(cell_array_of_entry_indices)
    plot(tempXYdata(cell_array_of_entry_indices{ith_lap},1),tempXYdata(cell_array_of_entry_indices{ith_lap},2),'.-','Linewidth',3);
    legend_text = [legend_text, sprintf('Lap %d',ith_lap)]; %#ok<AGROW>    
end
h_legend = legend(legend_text);
set(h_legend,'AutoUpdate','off');
temp2 = axis;

% Make third subplot
subplot(1,3,3);  
axis square
hold on;
title('Exit');
legend_text = {};
    
for ith_lap = 1:length(cell_array_of_exit_indices)
    plot(tempXYdata(cell_array_of_exit_indices{ith_lap},1),tempXYdata(cell_array_of_exit_indices{ith_lap},2),'.-','Linewidth',3);
    legend_text = [legend_text, sprintf('Lap %d',ith_lap)]; %#ok<AGROW>    
end
h_legend = legend(legend_text);
set(h_legend,'AutoUpdate','off');
temp3 = axis;

% Set all axes to same value, maximum range
max_axis = max([temp1; temp2; temp3]);
min_axis = min([temp1; temp2; temp3]);
good_axis = [min_axis(1) max_axis(2) min_axis(3) max_axis(4)];
subplot(1,3,1); axis(good_axis);
subplot(1,3,2); axis(good_axis);
subplot(1,3,3); axis(good_axis);


end

%% fcn_INTERNAL_loadExampleData_costCalculate
function [pointsWithData, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData_costCalculate(dataSetNumber)
% Load some test data
switch dataSetNumber
    case 1
        % Two polytopes with clear space right down middle
        clear polytopes
        polytopes(1).vertices = [0 0; 4,0; 4 2; 2 2.5; 0 0];
        polytopes(2).vertices = [0 -1; 4 -1; 5 -2; 3 -3; 0 -1];
        polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
        goodAxis = [-3 7 -4 4];
        start = [-2 -0.5];
        finish = start;
        finish(1) = 6;

        % Make sure all have same cost
        for ith_poly = 1:length(polytopes)
            polytopes(ith_poly).cost = 0.4;
        end

        point_tot = length([polytopes.xv]); % total number of vertices in the polytopes
        beg_end = zeros(1,point_tot); % is the point the start/end of an obstacle
        curpt = 0;
        for poly = 1:size(polytopes,2) % check each polytope
            verts = length(polytopes(poly).xv);
            polytopes(poly).obs_id = ones(1,verts)*poly; % obs_id is the same for every vertex on a single polytope
            beg_end([curpt+1,curpt+verts]) = 1; % the first and last vertices are marked with 1 and all others are 0
            curpt = curpt+verts;
        end
        obs_id = [polytopes.obs_id];
        vertexPointsWithData = [[polytopes.xv];[polytopes.yv];1:point_tot;obs_id;beg_end]'; % all points [x y point_id obs_id beg_end]

        start = [start size(vertexPointsWithData,1)+1 -1 1];
        finish = [finish size(vertexPointsWithData,1)+2 -1 1];

        finishes = [vertexPointsWithData; start; finish];
        starts = [vertexPointsWithData; start; finish];
        isConcave = 1;
        [vGraph, ~] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, starts, finishes, isConcave,-1);
        % fcn_VGraph_plotVGraph(vGraph, [pointsWithData; start; finish], 'g-');
        pointsWithData = starts;
    case 2
        % Three polytopes with clear space right down middle
        clear polytopes
        polytopes(1).vertices = [0 0; 4,0; 4 1; 1 1; 0 0];
        polytopes(2).vertices = [1.5 1.5; 4 1.5; 4 2; 2 2.5; 1.5 1.5];
        polytopes(3).vertices = [0 -1; 4 -1; 3 -3; 0 -1];
        polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
        goodAxis = [-3 7 -4 4];


        start = [-2 1.25];
        finish = start;
        finish(1) = 6;

        % Make sure all have same cost
        for ith_poly = 1:length(polytopes)
            polytopes(ith_poly).cost = 0.4;
        end

        point_tot = length([polytopes.xv]); % total number of vertices in the polytopes
        beg_end = zeros(1,point_tot); % is the point the start/end of an obstacle
        curpt = 0;
        for poly = 1:size(polytopes,2) % check each polytope
            verts = length(polytopes(poly).xv);
            polytopes(poly).obs_id = ones(1,verts)*poly; % obs_id is the same for every vertex on a single polytope
            beg_end([curpt+1,curpt+verts]) = 1; % the first and last vertices are marked with 1 and all others are 0
            curpt = curpt+verts;
        end
        obs_id = [polytopes.obs_id];
        vertexPointsWithData = [[polytopes.xv];[polytopes.yv];1:point_tot;obs_id;beg_end]'; % all points [x y point_id obs_id beg_end]

        start = [start size(vertexPointsWithData,1)+1 -1 1];
        finish = [finish size(vertexPointsWithData,1)+2 -1 1];

        finishes = [vertexPointsWithData; start; finish];
        starts = [vertexPointsWithData; start; finish];
        isConcave = 1;
        [vGraph, ~] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, starts, finishes, isConcave,-1);
        % fcn_VGraph_plotVGraph(vGraph, [pointsWithData; start; finish], 'g-');
        pointsWithData = starts;
    case 3 % Three polytopes for MECC paper
        clear polytopes
        polytopes(1).vertices = [-10 5; 2 2; -5 -5; -10 5];
        polytopes(2).vertices = [-1 -10; 10 2; 30 2; 40 -10; -1 -10];
        polytopes(3).vertices = [9 7; 7 15; 35 15; 30 7; 9 7];
        
        polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
        goodAxis = [-20 50 -15 20];
        start = [-15 5];
        finish = [45 5];

        % Make sure all have same cost
        for ith_poly = 1:length(polytopes)
            polytopes(ith_poly).cost = 0.4;
        end

        point_tot = length([polytopes.xv]); % total number of vertices in the polytopes
        beg_end = zeros(1,point_tot); % is the point the start/end of an obstacle
        curpt = 0;
        for poly = 1:size(polytopes,2) % check each polytope
            verts = length(polytopes(poly).xv);
            polytopes(poly).obs_id = ones(1,verts)*poly; % obs_id is the same for every vertex on a single polytope
            beg_end([curpt+1,curpt+verts]) = 1; % the first and last vertices are marked with 1 and all others are 0
            curpt = curpt+verts;
        end
        obs_id = [polytopes.obs_id];
        vertexPointsWithData = [[polytopes.xv];[polytopes.yv];1:point_tot;obs_id;beg_end]'; % all points [x y point_id obs_id beg_end]

        start = [start size(vertexPointsWithData,1)+1 -1 1];
        finish = [finish size(vertexPointsWithData,1)+2 -1 1];

        finishes = [vertexPointsWithData; start; finish];
        starts = [vertexPointsWithData; start; finish];
        isConcave = 1;
        [vGraph, ~] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, starts, finishes, isConcave,-1);
        fcn_VGraph_plotVGraph(vGraph, [vertexPointsWithData; start; finish], 'g-');
        % Plot the polytopes
        figNum = gcf().Number;
        fcn_INTERNAL_plotPolytopes(polytopes, figNum)
        pointsWithData = starts;

    case 4 % Three rectangles, MECC presentation
        % OLD test case 2, called "Stacked sets of squares"

        clear polytopes
        polytopes(1).vertices = [0 0; 10 0; 10 1; 0 1; 0 0];
        polytopes(2).vertices = polytopes(1).vertices+[0,2];
        polytopes(3).vertices = polytopes(1).vertices+[0,5];
        polytopes(4).vertices = polytopes(1).vertices+[0,10];
        
        polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
        goodAxis = [-5 15 -5 15];
        start = [-3,8];
        finish = [13, 8];

        % Make sure all have same cost
        for ith_poly = 1:length(polytopes)
            polytopes(ith_poly).cost = 0.4;
        end

        point_tot = length([polytopes.xv]); % total number of vertices in the polytopes
        beg_end = zeros(1,point_tot); % is the point the start/end of an obstacle
        curpt = 0;
        for poly = 1:size(polytopes,2) % check each polytope
            verts = length(polytopes(poly).xv);
            polytopes(poly).obs_id = ones(1,verts)*poly; % obs_id is the same for every vertex on a single polytope
            beg_end([curpt+1,curpt+verts]) = 1; % the first and last vertices are marked with 1 and all others are 0
            curpt = curpt+verts;
        end
        obs_id = [polytopes.obs_id];
        vertexPointsWithData = [[polytopes.xv];[polytopes.yv];1:point_tot;obs_id;beg_end]'; % all points [x y point_id obs_id beg_end]

        start = [start size(vertexPointsWithData,1)+1 -1 1];
        finish = [finish size(vertexPointsWithData,1)+2 -1 1];

        finishes = [vertexPointsWithData; start; finish];
        starts = [vertexPointsWithData; start; finish];
        isConcave = 1;
        [vGraph, ~] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, starts, finishes, isConcave,-1);
        fcn_VGraph_plotVGraph(vGraph, [vertexPointsWithData; start; finish], 'g-');
        % Plot the polytopes
        figNum = gcf().Number;
        fcn_INTERNAL_plotPolytopes(polytopes, figNum)
        pointsWithData = starts;

end % Ends switch
end % Ends fcn_INTERNAL_loadExampleData_costCalculate

%% fcn_INTERNAL_walkGreedy
function walkLength = fcn_INTERNAL_walkGreedy(cGraph, pointsXY, startID)
% The length of the path of a greedy planner: from each point it makes the
% cheapest move to a point where it has not been yet, until it is at the
% finish, the last point. Inf if it gets stuck.
finishID = size(cGraph,1);
isVisited = false(1,finishID);
walkLength = 0;
currentID = startID;
while currentID ~= finishID
    isVisited(currentID) = true;
    moveCosts = cGraph(currentID,:);
    moveCosts(isVisited) = Inf;
    [lowestCost, nextID] = min(moveCosts);
    if isinf(lowestCost)
        walkLength = Inf;
        return
    end
    walkLength = walkLength + norm(pointsXY(nextID,:) - pointsXY(currentID,:));
    currentID = nextID;
end
end % Ends fcn_INTERNAL_walkGreedy

%% fcn_INTERNAL_plotPolytopes
function fcn_INTERNAL_plotPolytopes(polytopes, figNum)
% A wrapper function for plotPolytopes, to plot the polytopes with same
% format

% axes_limits = [0 1 0 1]; % x and y axes limits
% axis_style = 'square'; % plot axes style
plotFormat.Color = 'Blue'; % edge line plotting
plotFormat.LineStyle = '-';
plotFormat.LineWidth = 2; % linewidth of the edge
fillFormat = [1 0 0 1 0.4];
% FORMAT: fcn_MapGen_plotPolytopes(polytopes,figNum,line_spec,line_width,axes_limits,axis_style);
fcn_MapGen_plotPolytopes(polytopes,(plotFormat),(fillFormat),(figNum));
hold on
box on
% axis([-0.1 1.1 -0.1 1.1]);
xlabel('x');
ylabel('y');
end % Ends fcn_INTERNAL_plotPolytopes
