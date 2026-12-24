% script_test_fcn_VGraph_polytopePointsInPolytopes
% tests: fcn_VGraph_polytopePointsInPolytopes

% REVISION HISTORY:
% 
% As: script_test_fcn_BoundedAStar_polytopePointsInPolytopes
% 
% 2025_08_13 - K. Hayes, kxh1031@psu.edu
% - initial write of script
% 
% 2025_11_13 by Sean Brennan, sbrennan@psu.edu
% (in fcn_BoundedAStar_polytopePointsInPolytopes)
% - Refactored code to change from structure inputs to vector inputs
% - Refactored code to vectorize outputs
% - Deleted extra figure call in input section
% - Fixed bad function formatting at end
% - Changed variable inputs to names that are more clear or that fit style
%   % standards
%   % from A (structure) to startXY (1x2 vector)
%   % from B (structure) to finishXY (1x2 vector)
%   % fig+_num to figNum
%   % throw_error to flagThrowError
%   % edge_check to flagEdgeCheck
%   % Apoly to startPolys
%   % Bpoly to finishPolys
%   % err to flagsAtLeastOnePointIsInPoly
%
% As: script_test_fcn_VGraph_polytopePointsInPolytopes
% 
% 2024_11_14 by Sean Brennan, sbrennan@psu.edu
% - renamed script after moving from BoundedAStar repo
%   % * from script_test_fcn_BoundedAStar_polytopePointsInPolytopes
%   % * to script_test_fcn_VGraph_polytopePointsInPolytopes
% - fixed header listing of script name - it was incorrect!
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Cleaned up variable naming in all functions
%   % fig+_num to figNum
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added BUG cases 90001 to 90003: points on an edge, and flagThrowError
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added TEST case 20901: inputs of the wrong kind are rejected
% - Checks that a case's own figure has a plot, not that it is the current
%   % figure, which fails at random in hidden runs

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

%% DEMO case: check if single point is inside a single polytope
figNum = 10001;
titleString = sprintf('DEMO case: check if single point is inside a single polytope');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Set up polytope with specified vertices
verticesXY = [
    -2 -1;
    -1 -2;
    1 -2;
    2 -1;
    1 2;
    -1 2;
    -2 1];
xv = verticesXY(:,1)';
yv = verticesXY(:,2)';

clear polytopes
polytopes = struct;
polytopes.vertices = [verticesXY; verticesXY(1,:)];
polytopes.xv = xv;
polytopes.yv = yv;

polytopes.distances = sum((polytopes.vertices(1:end-1,:) - polytopes.vertices(2:end,:)).^2,2).^0.5;
[C,polytope.area] = fcn_MapGen_polytopeCentroidAndArea([[xv xv(1)]',[yv yv(1)]']);

polytopes.mean = C;
polytopes.max_radius = max(sum((polytopes.vertices(1:end-1,:) - ones(length(xv),1)*polytopes.mean).^2,2).^0.5);
polytopes.cost = 0.5;

% Set up two sample points
startXY = [0 0];
finishXY = [5 5];

flagThrowError = 0;
flagEdgeCheck = 0;

[flagsAtLeastOnePointIsInPoly, startPolys, finishPolys, flagsStartIsInPoly, flagsFinishIsInPoly] = ...
    fcn_VGraph_polytopePointsInPolytopes( ...
    startXY, finishXY, polytopes, ...
    (flagThrowError), (flagEdgeCheck), (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(islogical(flagsAtLeastOnePointIsInPoly));
assert(isnumeric(startPolys));
assert(isnumeric(finishPolys));
assert(islogical(flagsStartIsInPoly));
assert(islogical(flagsFinishIsInPoly));

% Check variable sizes
Npoints = length(startXY(:,1));
assert(size(flagsAtLeastOnePointIsInPoly,1)==Npoints); 
assert(size(flagsAtLeastOnePointIsInPoly,2)==1); 
assert(size(startPolys,1)==Npoints); 
assert(size(startPolys,2)==1); 
assert(size(finishPolys,1)==Npoints); 
assert(size(finishPolys,2)==1); 
assert(size(flagsStartIsInPoly,1)==Npoints); 
assert(size(flagsStartIsInPoly,2)==1); 
assert(size(flagsFinishIsInPoly,1)==Npoints); 
assert(size(flagsFinishIsInPoly,2)==1); 

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% DEMO case: check if many points are inside several polytopes
figNum = 10002;
titleString = sprintf('DEMO case: check if many points are inside several polytopes');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Set up polytopes

% Use tiling to generate 8 polytopes
startingIndex = 345;
fullyTiledPolytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [startingIndex startingIndex+7], ([]), ([10 10]), -1);

% Trim polytopes along edge
trimmedPolytopes = fcn_MapGen_polytopesDeleteByAABB( fullyTiledPolytopes, [0 0 100 100], (-1));

% Shrink polytopes to form obstacles
polytopes = fcn_MapGen_polytopesShrinkEvenly(trimmedPolytopes, 0.75, (-1));

% Set up many sample points
Npoints = 20;
startXY = rand(Npoints,2)*10;
finishXY = rand(Npoints,2)*10;

flagThrowError = 0;
flagEdgeCheck = 0;

[flagsAtLeastOnePointIsInPoly, startPolys, finishPolys, flagsStartIsInPoly, flagsFinishIsInPoly] = ...
    fcn_VGraph_polytopePointsInPolytopes( ...
    startXY, finishXY, polytopes, ...
    (flagThrowError), (flagEdgeCheck), (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(islogical(flagsAtLeastOnePointIsInPoly));
assert(isnumeric(startPolys));
assert(isnumeric(finishPolys));
assert(islogical(flagsStartIsInPoly));
assert(islogical(flagsFinishIsInPoly));

% Check variable sizes
Npoints = length(startXY(:,1));
assert(size(flagsAtLeastOnePointIsInPoly,1)==Npoints); 
assert(size(flagsAtLeastOnePointIsInPoly,2)==1); 
assert(size(startPolys,1)==Npoints); 
assert(size(startPolys,2)==1); 
assert(size(finishPolys,1)==Npoints); 
assert(size(finishPolys,2)==1); 
assert(size(flagsStartIsInPoly,1)==Npoints); 
assert(size(flagsStartIsInPoly,2)==1); 
assert(size(flagsFinishIsInPoly,1)==Npoints); 
assert(size(flagsFinishIsInPoly,2)==1); 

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

%% TEST case: This one returns nothing since there is no portion of the path in criteria
figNum = 20001;
titleString = sprintf('TEST case: This one returns nothing since there is no portion of the path in criteria');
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

% dataSetNumber = 9;
% 
% % Load some test data 
% tempXYdata = fcn_INTERNAL_loadExampleData(dataSetNumber);
% 
% start_definition = [10 3 0 0]; % Radius 10, 3 points must pass near [0,0]
% end_definition = [30 3 0 -60]; % Radius 30, 3 points must pass near [0,-60]
% excursion_definition = []; % empty
% 
% [cell_array_of_lap_indices, ...
%     cell_array_of_entry_indices, cell_array_of_exit_indices] = ...
%     fcn_Laps_breakDataIntoLapIndices(...
%     tempXYdata,...
%     start_definition,...
%     end_definition,...
%     excursion_definition,...
%     ([]));
% 
% % Check variable types
% assert(iscell(cell_array_of_lap_indices));
% assert(iscell(cell_array_of_entry_indices));
% assert(iscell(cell_array_of_exit_indices));
% 
% % Check variable sizes
% Nlaps = 3;
% assert(isequal(Nlaps,length(cell_array_of_lap_indices))); 
% assert(isequal(Nlaps,length(cell_array_of_entry_indices))); 
% assert(isequal(Nlaps,length(cell_array_of_exit_indices))); 
% 
% % Check variable values
% % Are the laps starting at expected points?
% assert(isequal(2,min(cell_array_of_lap_indices{1})));
% assert(isequal(102,min(cell_array_of_lap_indices{2})));
% assert(isequal(215,min(cell_array_of_lap_indices{3})));
% 
% % Are the laps ending at expected points?
% assert(isequal(88,max(cell_array_of_lap_indices{1})));
% assert(isequal(199,max(cell_array_of_lap_indices{2})));
% assert(isequal(293,max(cell_array_of_lap_indices{3})));
% 
% % Make sure plot did NOT open up
% figHandles = get(groot, 'Children');
% assert(~any(figHandles==figNum));
% 
% 
% %% Basic fast mode - NO FIGURE, FAST MODE
% figNum = 80002;
% fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
% figure(figNum); close(figNum);
% 
% dataSetNumber = 9;
% 
% % Load some test data 
% tempXYdata = fcn_INTERNAL_loadExampleData(dataSetNumber);
% 
% start_definition = [10 3 0 0]; % Radius 10, 3 points must pass near [0,0]
% end_definition = [30 3 0 -60]; % Radius 30, 3 points must pass near [0,-60]
% excursion_definition = []; % empty
% 
% [cell_array_of_lap_indices, ...
%     cell_array_of_entry_indices, cell_array_of_exit_indices] = ...
%     fcn_Laps_breakDataIntoLapIndices(...
%     tempXYdata,...
%     start_definition,...
%     end_definition,...
%     excursion_definition,...
%     (-1));
% 
% % Check variable types
% assert(iscell(cell_array_of_lap_indices));
% assert(iscell(cell_array_of_entry_indices));
% assert(iscell(cell_array_of_exit_indices));
% 
% % Check variable sizes
% Nlaps = 3;
% assert(isequal(Nlaps,length(cell_array_of_lap_indices))); 
% assert(isequal(Nlaps,length(cell_array_of_entry_indices))); 
% assert(isequal(Nlaps,length(cell_array_of_exit_indices))); 
% 
% % Check variable values
% % Are the laps starting at expected points?
% assert(isequal(2,min(cell_array_of_lap_indices{1})));
% assert(isequal(102,min(cell_array_of_lap_indices{2})));
% assert(isequal(215,min(cell_array_of_lap_indices{3})));
% 
% % Are the laps ending at expected points?
% assert(isequal(88,max(cell_array_of_lap_indices{1})));
% assert(isequal(199,max(cell_array_of_lap_indices{2})));
% assert(isequal(293,max(cell_array_of_lap_indices{3})));
% 
% % Make sure plot did NOT open up
% figHandles = get(groot, 'Children');
% assert(~any(figHandles==figNum));
% 
% 
% %% Compare speeds of pre-calculation versus post-calculation versus a fast variant
% figNum = 80003;
% fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
% figure(figNum);
% close(figNum);
% 
% dataSetNumber = 9;
% 
% % Load some test data 
% tempXYdata = fcn_INTERNAL_loadExampleData(dataSetNumber);
% 
% start_definition = [10 3 0 0]; % Radius 10, 3 points must pass near [0,0]
% end_definition = [30 3 0 -60]; % Radius 30, 3 points must pass near [0,-60]
% excursion_definition = []; % empty
% 
% 
% Niterations = 50;
% 
% % Do calculation without pre-calculation
% tic;
% for ith_test = 1:Niterations
%     % Call the function
%     [cell_array_of_lap_indices, ...
%         cell_array_of_entry_indices, cell_array_of_exit_indices] = ...
%         fcn_Laps_breakDataIntoLapIndices(...
%         tempXYdata,...
%         start_definition,...
%         end_definition,...
%         excursion_definition,...
%         ([]));
% end
% slow_method = toc;
% 
% % Do calculation with pre-calculation, FAST_MODE on
% tic;
% for ith_test = 1:Niterations
%     % Call the function
%     [cell_array_of_lap_indices, ...
%         cell_array_of_entry_indices, cell_array_of_exit_indices] = ...
%         fcn_Laps_breakDataIntoLapIndices(...
%         tempXYdata,...
%         start_definition,...
%         end_definition,...
%         excursion_definition,...
%         (-1));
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

%% BUG case: flagEdgeCheck decides whether edge points are inside
% MATLAB's inpolygon counts edge points as "in", so with flagEdgeCheck = 0
% points on an edge were still reported as inside.
figNum = 90001;
fprintf(1,'Figure: %.0f: BUG case, points on an edge\n',figNum);

square.vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
square.xv = [0 2 2 0];
square.yv = [0 0 2 2];

% Inside, on an edge, on a corner, outside
testXY = [1 1; 2 1; 0 0; 3 1];
farXY  = 10*ones(4,2);
flagThrowError = 0;

% Edges are outside
flagEdgeCheck = 0;
[flagsEither, startPolys, finishPolys, flagsStart, flagsFinish] = ...
    fcn_VGraph_polytopePointsInPolytopes(testXY, farXY, square, (flagThrowError), (flagEdgeCheck), (-1));
assert(isequal(flagsStart,  logical([1; 0; 0; 0])));
assert(isequal(flagsEither, logical([1; 0; 0; 0])));
assert(isequal(flagsFinish, false(4,1)));
assert(isequaln(startPolys, [1; nan; nan; nan]));
assert(all(isnan(finishPolys)));

% The same for finish points
[~, ~, finishPolys, ~, flagsFinish] = ...
    fcn_VGraph_polytopePointsInPolytopes(farXY, testXY, square, (flagThrowError), (flagEdgeCheck), (-1));
assert(isequal(flagsFinish, logical([1; 0; 0; 0])));
assert(isequaln(finishPolys, [1; nan; nan; nan]));

% Edges are inside
flagEdgeCheck = 1;
[~, startPolys, ~, flagsStart] = ...
    fcn_VGraph_polytopePointsInPolytopes(testXY, farXY, square, (flagThrowError), (flagEdgeCheck), (-1));
assert(isequal(flagsStart, logical([1; 1; 1; 0])));
assert(isequaln(startPolys, [1; 1; 1; nan]));

%% BUG case: with flagThrowError on, a clear map gives all five outputs
% The last two outputs were not set when no error was thrown
figNum = 90002;
fprintf(1,'Figure: %.0f: BUG case, all outputs with flagThrowError on\n',figNum);

square.vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
square.xv = [0 2 2 0];
square.yv = [0 0 2 2];

flagThrowError = 1;
flagEdgeCheck = 0;
[flagsEither, startPolys, finishPolys, flagsStart, flagsFinish] = ...
    fcn_VGraph_polytopePointsInPolytopes([3 1; 4 1], [5 1; 6 1], square, (flagThrowError), (flagEdgeCheck), (-1));
assert(isequal(flagsEither, false(2,1)));
assert(isequal(flagsStart,  false(2,1)));
assert(isequal(flagsFinish, false(2,1)));
assert(all(isnan(startPolys)));
assert(all(isnan(finishPolys)));

%% BUG case: flagThrowError throws for inside points, and follows flagEdgeCheck
figNum = 90003;
fprintf(1,'Figure: %.0f: BUG case, when an error is thrown\n',figNum);

square.vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
square.xv = [0 2 2 0];
square.yv = [0 0 2 2];

% Columns: point to test, flagEdgeCheck, should there be an error?
cases = [...
    1 1 0 1;   % Inside
    2 1 0 0;   % On an edge, edges are outside
    2 1 1 1;   % On an edge, edges are inside
    3 1 1 0];  % Outside
flagThrowError = 1;
for ith_case = 1:size(cases,1)
    flagWasThrown = false;
    try
        fcn_VGraph_polytopePointsInPolytopes(cases(ith_case,1:2), [10 10], square, (flagThrowError), (cases(ith_case,3)), (-1));
    catch
        flagWasThrown = true;
    end
    assert(flagWasThrown==cases(ith_case,4));
end

%% TEST case: inputs of the wrong kind give this function's own error
figNum = 20901;
fprintf(1,'Figure: %.0f: TEST case, inputs of the wrong kind\n',figNum);

square.vertices = [0 0; 1 0; 1 1; 0 1; 0 0];
square.xv = [0 1 1 0];
square.yv = [0 0 1 1];
square.cost = 0.4;

% Each row: bad inputs, a call that uses one of them, and the error it must give
cases = {...
    {zeros(0,2), [1 2 3], 1, [nan 1], {1, 2}, true(1,2), 'ab'}, ...
    @(badInput) fcn_VGraph_polytopePointsInPolytopes(badInput, [1 1], square), ...
    'VGraph:polytopePointsInPolytopes:badStartXY';...
    {zeros(0,2), [1 2 3], 1, [nan 1], {1, 2}, true(1,2), 'ab'}, ...
    @(badInput) fcn_VGraph_polytopePointsInPolytopes([1 1], badInput, square), ...
    'VGraph:polytopePointsInPolytopes:badFinishXY'};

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
    %
        %% Fails because start_definition is not correct type
        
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

% Examples:
%      
%    
%
%      % Example 2
%      cur_path = pwd;
%      main_folder = '!Voronoi Tiling Obstacles - Organized';
%      parent_dir = cur_path(1:strfind(cur_path,main_folder)-2);
%      addpath([parent_dir '\' main_folder '\General_Calculation'])
%      addpath([parent_dir '\' main_folder '\Plotting'])
%      addpath([parent_dir '\' main_folder '\Map_Generation\polytope_calculation'])
%      xv = [-2 -1 1 2 2 1 -1 -2];
%      yv = [-1 -2 -2 -1 1 2 2 1];
%      polytopes.vertices = [[xv xv(1)]' [yv yv(1)]'];
%      polytopes.xv = xv;
%      polytopes.yv = yv;
%      polytopes.distances = sum((polytopes.vertices(1:end-1) - polytopes.vertices(2:end,:)).^2,2).^0.5;
%      [Cx,Cy,polytope.area] = fcn_MapGen_polytopeCentroidAndArea ([[xv xv(1)]',[yv yv(1)]']);
%      polytopes.mean = [Cx, Cy];
%      polytopes.max_radius = max(sum((polytopes.vertices(1:end-1,:) - ones(length(xv),1)*polytopes.mean).^2,2).^0.5);
%      A.x = -5;
%      A.y = -5;
%      B.x = 0;
%      B.y = 0;
%      fcn_BoundedAStar_plotPolytopes(polytopes,102,'b-',2,[-6 6 -6 6],'square')
%      plot([A.x B.x],[A.y B.y],'kx','linewidth',2)
%      try
%          fcn_VGraph_polytopePointsInPolytopes(A,B,polytopes)
%      catch
%          plot([A.x B.x],[A.y B.y],'rx','linewidth',2)
%      end
%
%      % Example 3
%      cur_path = pwd;
%      main_folder = '!Voronoi Tiling Obstacles - Organized';
%      parent_dir = cur_path(1:strfind(cur_path,main_folder)-2);
%      addpath([parent_dir '\' main_folder '\General_Calculation'])
%      addpath([parent_dir '\' main_folder '\Plotting'])
%      addpath([parent_dir '\' main_folder '\Map_Generation\polytope_calculation'])
%      xv = [-2 -1 1 2 2 1 -1 -2];
%      yv = [-1 -2 -2 -1 1 2 2 1];
%      polytopes.vertices = [[xv xv(1)]' [yv yv(1)]'];
%      polytopes.xv = xv;
%      polytopes.yv = yv;
%      polytopes.distances = sum((polytopes.vertices(1:end-1,:) - polytopes.vertices(2:end,:)).^2,2).^0.5;
%      [Cx,Cy,polytope.area] = fcn_MapGen_polytopeCentroidAndArea ([[xv xv(1)]',[yv yv(1)]']);
%      polytopes.mean = [Cx, Cy];
%      polytopes.max_radius = max(sum((polytopes.vertices(1:end-1,:) - ones(length(xv),1)*polytopes.mean).^2,2).^0.5);
%      A.x = -5;
%      A.y = -5;
%      B.x = 5;
%      B.y = 5;
%      fcn_BoundedAStar_plotPolytopes(polytopes,103,'b-',2,[-6 6 -6 6],'square')
%      plot([A.x B.x],[A.y B.y],'kx','linewidth',2)
%      try
%          fcn_VGraph_polytopePointsInPolytopes(A,B,polytopes)
%      catch
%          plot([A.x B.x],[A.y B.y],'rx','linewidth',2)
%      end
