% script_test_fcn_VGraph_generateDilationRobustnessMatrix
% Tests: fcn_VGraph_generateDilationRobustnessMatrix

% REVISION HISTORY:
% 
% As: script_test_fcn_algorithm_generate_dilation_robustness_matrix
% 
% 2024_02_01 by S. Harnett
% - first write of script
%
% As: script_test_fcn_BoundedAStar_generateDilationRobustnessMatrix
% 
% 2025_10_06 by Sean Brennan, sbrennan@psu.edu
% - removed addpath calls
% - removed calls to fcn_visibility_clear_and_blocked_points_global,
%   % replaced with fcn_Visibility_clearAndBlockedPointsGlobal
% - removed calls to fcn_algorithm_generate_dilation_robustness_matrix,
%   % replaced with fcn_BoundedAStar_generateDilationRobustnessMatrix
% - removed calls to fcn_MapGen_fillPolytopeFieldsFromVertices,
%   % replaced with fcn_MapGen_polytopesFillFieldsFromVertices
% 
% 2025_10_20 by Sean Brennan, sbrennan@psu.edu
% - refactored script to make test cases more clear, do fast mode, etc.
%
% As: script_test_fcn_Visibility_generateDilationRobustnessMatrix
% 
% 2025_10_31 by Sean Brennan, sbrennan@psu.edu
% - moved function to Visibility Graph library
% - cleaned up test cases near header that are now in demo sections
%
% As: script_test_fcn_VGraph_generateDilationRobustnessMatrix
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed script_test_fcn_Visibility_generateDilationRobustnessMatrix to script_test_fcn_VGraph_generateDilationRobustnessMatrix
%
% 2025_11_16 by Sean Brennan, sbrennan@psu.edu
% - Cleaned up variable naming
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Cleaned up variable naming in all functions
%   % fig+_num to figNum
%   % vis+ibilityMatrix to vGraph
%   % all_+pts to pointsWithData
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added TEST cases from 20911 on: answers worked out by hand
% - Checks that a case's own figure has a plot, not that it is the current
%   % figure, which fails at random in hidden runs
% - Writes its animations into the temporary folder, not into the repo
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Lists all corners counter-clockwise: since MapGenClass_v2026_12_25, MapGen
%   % turns a clockwise list around, which gave the corners other numbers
% - Added BUG case 90001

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

%% DEMO case: Two polytopes with clear space right down middle, edge 1 to 8 only
figNum = 10001;
titleString = sprintf('DEMO case: Two polytopes with clear space right down middle, edge 1 to 8 only');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load some test data 
dataSetNumber = 1; % Two polytopes with clear space right down middle
[pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(dataSetNumber);

% Set options
mode = '2d';
plottingOptions.axis = goodAxis;
plottingOptions.selectedFromToToPlot = [1 8];
plottingOptions.filename = fullfile(tempdir,'dilationAnimation.gif'); % Specify the output file name

% Call the function
dilation_robustness_matrix = ...
    fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData, start, finish, vGraph, mode, polytopes,...
    (plottingOptions), (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(dilation_robustness_matrix));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(dilation_robustness_matrix,1)==Npoints); 
assert(size(dilation_robustness_matrix,1)==Npoints); 

% Check variable values
% 1 is left, 2 is right
valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),1);
roundedValueToTest = round(valueToTest,2);
assert(isequal(roundedValueToTest,0.97));
valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),2);
roundedValueToTest = round(valueToTest,2);
assert(isequal(roundedValueToTest,0.97));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% DEMO case: Two polytopes with clear space right down middle, all edges
figNum = 10002;
titleString = sprintf('DEMO case: Two polytopes with clear space right down middle, all edges');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load some test data 
dataSetNumber = 1; % Two polytopes with clear space right down middle
[pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(dataSetNumber);

% Set options
mode = '2d';

plottingOptions.axis = goodAxis;
plottingOptions.selectedFromToToPlot = []; %[3 7];
plottingOptions.filename = []; % Specify the output file name

% Call the function
dilation_robustness_matrix = ...
    fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData, start, finish, vGraph, mode, polytopes,...
    (plottingOptions), (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(dilation_robustness_matrix));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(dilation_robustness_matrix,1)==Npoints); 
assert(size(dilation_robustness_matrix,1)==Npoints); 

% Check variable values
% Nothing to check

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% DEMO case: Three polytopes with clear space right down middle, all edges
figNum = 10003;
titleString = sprintf('DEMO case: Two polytopes with clear space right down middle, all edges');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load some test data 
dataSetNumber = 2; % Two polytopes with clear space right down middle
[pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(dataSetNumber);

% Set options
mode = '2d';

plottingOptions.axis = goodAxis;
plottingOptions.selectedFromToToPlot = []; %[3 7];
plottingOptions.filename = []; % Specify the output file name

% Call the function
dilation_robustness_matrix = ...
    fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData, start, finish, vGraph, mode, polytopes,...
    (plottingOptions), (figNum));


sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(dilation_robustness_matrix));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(dilation_robustness_matrix,1)==Npoints); 
assert(size(dilation_robustness_matrix,1)==Npoints); 

% Check variable values
% Nothing to check

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% DEMO case: Three polytopes, MECC paper
figNum = 10004;
titleString = sprintf('DEMO case: Three polytopes, MECC paper');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load some test data 
dataSetNumber = 3; % Three polytopes, MECC paper
[pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(dataSetNumber);

% Set options
mode = '2d';
plottingOptions.axis = goodAxis;
plottingOptions.selectedFromToToPlot = [9 3];
plottingOptions.filename = fullfile(tempdir,'ThreePolytopesMECC.gif'); % Specify the output file name

% Call the function
dilation_robustness_matrix = ...
    fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData, start, finish, vGraph, mode, polytopes,...
    (plottingOptions), (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(dilation_robustness_matrix));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(dilation_robustness_matrix,1)==Npoints); 
assert(size(dilation_robustness_matrix,1)==Npoints); 

% Check variable values
% 1 is left, 2 is right
% valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),1);
% roundedValueToTest = round(valueToTest,2);
% assert(isequal(roundedValueToTest,0.97));
% valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),2);
% roundedValueToTest = round(valueToTest,2);
% assert(isequal(roundedValueToTest,0.97));

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% DEMO case: Three rectangles, MECC paper
figNum = 10005;
titleString = sprintf('DEMO case: Three rectangles, MECC paper');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load some test data 
dataSetNumber = 4; % Three polytopes, MECC paper
[pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(dataSetNumber);

% Set options
mode = '2d';
plottingOptions.axis = goodAxis;
plottingOptions.selectedFromToToPlot = [];
plottingOptions.filename = []; % Specify the output file name

% Call the function
dilation_robustness_matrix = ...
    fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData, start, finish, vGraph, mode, polytopes,...
    (plottingOptions), (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(dilation_robustness_matrix));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(dilation_robustness_matrix,1)==Npoints); 
assert(size(dilation_robustness_matrix,1)==Npoints); 

% Check variable values
% 1 is left, 2 is right
% valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),1);
% roundedValueToTest = round(valueToTest,2);
% assert(isequal(roundedValueToTest,0.97));
% valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),2);
% roundedValueToTest = round(valueToTest,2);
% assert(isequal(roundedValueToTest,0.97));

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

%% TEST case: Two polytopes with clear space right down middle, edge 5 to 6 on polytope
figNum = 20001;
titleString = sprintf('TEST case: Two polytopes with clear space right down middle, edge 5 to 6 on polytope');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Load some test data 
dataSetNumber = 1; % Two polytopes with clear space right down middle
[pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(dataSetNumber);

% Set options
mode = '2d';

plottingOptions.axis = goodAxis;
plottingOptions.selectedFromToToPlot = [5 6];
plottingOptions.filename = fullfile(tempdir,'dilationAnimation.gif'); % Specify the output file name

% Call the function
dilation_robustness_matrix = ...
    fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData, start, finish, vGraph, mode, polytopes,...
    (plottingOptions), (figNum));


sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(dilation_robustness_matrix));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(dilation_robustness_matrix,1)==Npoints); 
assert(size(dilation_robustness_matrix,1)==Npoints); 

% Check variable values
% 1 is left, 2 is right
valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),1);
roundedValueToTest = round(valueToTest,2);
assert(isequal(roundedValueToTest,00));
valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),2);
roundedValueToTest = round(valueToTest,2);
assert(isinf(roundedValueToTest));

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

[pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(dataSetNumber);
mode = '2d';

plottingOptions.axis = goodAxis;
plottingOptions.selectedFromToToPlot = [1 8];
plottingOptions.filename = fullfile(tempdir,'dilationAnimation.gif'); % Specify the output file name

% Call the function
dilation_robustness_matrix = ...
    fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData, start, finish, vGraph, mode, polytopes,...
    (plottingOptions), ([]));

% Check variable types
assert(isnumeric(dilation_robustness_matrix));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(dilation_robustness_matrix,1)==Npoints); 
assert(size(dilation_robustness_matrix,1)==Npoints); 

% Check variable values
% 1 is left, 2 is right
valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),1);
roundedValueToTest = round(valueToTest,2);
assert(isequal(roundedValueToTest,0.97));
valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),2);
roundedValueToTest = round(valueToTest,2);
assert(isequal(roundedValueToTest,0.97));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

% Load some test data 
dataSetNumber = 1; % Two polytopes with clear space right down middle

[pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(dataSetNumber);
mode = '2d';
plottingOptions.axis = goodAxis;
plottingOptions.selectedFromToToPlot = [1 8];
plottingOptions.filename = fullfile(tempdir,'dilationAnimation.gif'); % Specify the output file name

% Call the function
dilation_robustness_matrix = ...
    fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData, start, finish, vGraph, mode, polytopes,...
    (plottingOptions), (-1));

% Check variable types
assert(isnumeric(dilation_robustness_matrix));

% Check variable sizes
Npoints = size(vGraph,1);
assert(size(dilation_robustness_matrix,1)==Npoints); 
assert(size(dilation_robustness_matrix,1)==Npoints); 

% Check variable values
% 1 is left, 2 is right
valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),1);
roundedValueToTest = round(valueToTest,2);
assert(isequal(roundedValueToTest,0.97));
valueToTest = dilation_robustness_matrix(plottingOptions.selectedFromToToPlot(1), plottingOptions.selectedFromToToPlot(2),2);
roundedValueToTest = round(valueToTest,2);
assert(isequal(roundedValueToTest,0.97));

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

[pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(dataSetNumber);
mode = '2d';

plottingOptions.axis = goodAxis;
plottingOptions.selectedFromToToPlot = [1 8];
plottingOptions.filename = fullfile(tempdir,'dilationAnimation.gif'); % Specify the output file name

 
Niterations = 1;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations
    % Call the function
    dilation_robustness_matrix = ...
        fcn_VGraph_generateDilationRobustnessMatrix(...
        pointsWithData, start, finish, vGraph, mode, polytopes,...
        (plottingOptions), ([]));
end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations
    % Call the function
    dilation_robustness_matrix = ...
        fcn_VGraph_generateDilationRobustnessMatrix(...
        pointsWithData, start, finish, vGraph, mode, polytopes,...
        (plottingOptions), (-1));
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

%% BUG case: selecting an edge to plot that is not in the graph (B006)
figNum = 90001;
fprintf(1,'Figure %.0f: BUG case, selecting an edge that is not in the graph\n',figNum);

% Points 1 and 6 are at (0,0) and (3,-3), with the second obstacle between
% them. Before, this stopped with "Unrecognized function or variable"
[pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(1);
assert(vGraph(1,6)==0);
clear plottingOptions
plottingOptions.axis = goodAxis;
plottingOptions.selectedFromToToPlot = [1 6];
plottingOptions.filename = [];
thisID = '(no error)';
try
    fcn_VGraph_generateDilationRobustnessMatrix(pointsWithData, start, finish, vGraph, '2d', polytopes, (plottingOptions), (figNum));
catch ME
    thisID = ME.identifier;
end
assert(strcmp(thisID, 'VGraph:generateDilationRobustnessMatrix:badSelectedEdge'));

% Without a plot, a blocked edge has no room, as before
dilation_robustness_matrix = fcn_VGraph_generateDilationRobustnessMatrix(pointsWithData, start, finish, vGraph, '2d', polytopes, (plottingOptions), (-1));
assert(isequal(squeeze(dilation_robustness_matrix(1,6,:)), [0; 0]));

%% TEST case: hand-checked room to the left and right of an edge
figNum = 20911;
fprintf(1,'Figure: %.0f: TEST case, hand-checked room beside an edge\n',figNum);

% A corridor along the x axis: the obstacle above starts 1 away from it, the
% obstacle below 2 away
clear polytopes
polytopes(1).vertices = [0 1; 4 1; 4 3; 0 3; 0 1];
polytopes(2).vertices = [0 -4; 4 -4; 4 -2; 0 -2; 0 -4];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
[pointsWithData, startPointData, finishPointData] = ...
    fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-2 0], [6 0], -1);
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));

mode = '2d';
plottingOptions = [];
dilation_robustness_matrix = fcn_VGraph_generateDilationRobustnessMatrix(...
    pointsWithData(1:end-2,:), startPointData, finishPointData, vGraph, mode, polytopes, (plottingOptions), (-1));

% From the start (point 9) to the finish (point 10), left is up: 1 of room
% there, and 2 to the right. Looking back, the two sides change places.
assert(abs(dilation_robustness_matrix(9,10,1) - 1) < 1e-9);
assert(abs(dilation_robustness_matrix(9,10,2) - 2) < 1e-9);
assert(abs(dilation_robustness_matrix(10,9,1) - 2) < 1e-9);
assert(abs(dilation_robustness_matrix(10,9,2) - 1) < 1e-9);

% The bottom side of the obstacle above (points 1 to 2) has no room on its left
assert(abs(dilation_robustness_matrix(1,2,1)) < 1e-9);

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

%% fcn_INTERNAL_loadExampleData
function [pointsWithData, start, finish, vGraph, polytopes, goodAxis] = fcn_INTERNAL_loadExampleData(dataSetNumber)
% Load some test data
switch dataSetNumber
    case 1
        % Two polytopes with clear space right down middle
        clear polytopes
        polytopes(1).vertices = [0 0; 4,0; 4 2; 2 2.5; 0 0];
        polytopes(2).vertices = [0 -1; 3 -3; 5 -2; 4 -1; 0 -1]; % counter-clockwise, or MapGen turns the order around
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
        pointsWithData = [[polytopes.xv];[polytopes.yv];1:point_tot;obs_id;beg_end]'; % all points [x y point_id obs_id beg_end]

        start = [start size(pointsWithData,1)+1 -1 1];
        finish = [finish size(pointsWithData,1)+2 -1 1];

        finishes = [pointsWithData; start; finish];
        starts = [pointsWithData; start; finish];
        isConcave = 1;
        [vGraph, ~] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, starts, finishes, isConcave,-1);
        % fcn_VGraph_plotVGraph(vGraph, [pointsWithData; start; finish], 'g-');
    case 2
        % Three polytopes with clear space right down middle
        clear polytopes
        polytopes(1).vertices = [0 0; 4,0; 4 1; 1 1; 0 0];
        polytopes(2).vertices = [1.5 1.5; 4 1.5; 4 2; 2 2.5; 1.5 1.5];
        polytopes(3).vertices = [0 -1; 3 -3; 4 -1; 0 -1];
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
        pointsWithData = [[polytopes.xv];[polytopes.yv];1:point_tot;obs_id;beg_end]'; % all points [x y point_id obs_id beg_end]

        start = [start size(pointsWithData,1)+1 -1 1];
        finish = [finish size(pointsWithData,1)+2 -1 1];

        finishes = [pointsWithData; start; finish];
        starts = [pointsWithData; start; finish];
        isConcave = 1;
        [vGraph, ~] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, starts, finishes, isConcave,-1);
        % fcn_VGraph_plotVGraph(vGraph, [pointsWithData; start; finish], 'g-');
    case 3 % Three polytopes for MECC paper
        clear polytopes
        polytopes(1).vertices = [-10 5; -5 -5; 2 2; -10 5];
        polytopes(2).vertices = [-1 -10; 40 -10; 30 2; 10 2; -1 -10];
        polytopes(3).vertices = [9 7; 30 7; 35 15; 7 15; 9 7];
        
        polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
        goodAxis = [-20 50 -15 20];
        start = [nan nan]; % [-15 5];
        finish = [nan nan]; %[45 5];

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
        pointsWithData = [[polytopes.xv];[polytopes.yv];1:point_tot;obs_id;beg_end]'; % all points [x y point_id obs_id beg_end]

        start = [start size(pointsWithData,1)+1 -1 1];
        finish = [finish size(pointsWithData,1)+2 -1 1];

        finishes = [pointsWithData; start; finish];
        starts = [pointsWithData; start; finish];
        isConcave = 1;
        [vGraph, ~] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, starts, finishes, isConcave,-1);
        fcn_VGraph_plotVGraph(vGraph, [pointsWithData; start; finish], 'g-');
        % Plot the polytopes
        figNum = gcf().Number;
        fcn_INTERNAL_plotPolytopes(polytopes, figNum)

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
        pointsWithData = [[polytopes.xv];[polytopes.yv];1:point_tot;obs_id;beg_end]'; % all points [x y point_id obs_id beg_end]

        start = [start size(pointsWithData,1)+1 -1 1];
        finish = [finish size(pointsWithData,1)+2 -1 1];

        finishes = [pointsWithData; start; finish];
        starts = [pointsWithData; start; finish];
        isConcave = 1;
        [vGraph, ~] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, starts, finishes, isConcave,-1);
        fcn_VGraph_plotVGraph(vGraph, [pointsWithData; start; finish], 'g-');
        % Plot the polytopes
        figNum = gcf().Number;
        fcn_INTERNAL_plotPolytopes(polytopes, figNum)

end % Ends switch
end % Ends fcn_INTERNAL_loadExampleData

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
