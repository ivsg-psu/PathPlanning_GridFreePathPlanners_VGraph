% script_test_fcn_VGraph_convertPolytopetoDedupedPoints.m

% a basic test of cost graph and heuristic vector generation

% REVISION HISTORY:
% 
% As: script_test_fcn_BoundedAStar_convertPolytopetoDedupedPoints
% 
% 2025_08_06 - K. Hayes, kxh1031@psu.edu
% - first write of script
% 
% 2025_11_02 by Sean Brennan, sbrennan@psu.edu
% - changed fcn_BoundedAStar_polytopesGenerateAllPtsTable 
%   % to fcn_Visibility_polytopesGenerateAllPtsTable
%   % WARNING: inputs/outputs to this changed slightly. Function needs to 
%   % be rechecked
%
% As: script_test_fcn_Visibility_convertPolytopetoDedupedPoints
%
% As: script_test_fcn_VGraph_convertPolytopetoDedupedPoints
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed script_test_fcn_Visibility_convertPolytopetoDedupedPoints to script_test_fcn_VGraph_convertPolytopetoDedupedPoints
% - Cleared extra figure command out of Inputs section
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Cleaned up variable naming in all functions
%   % fig+_num to figNum
%   % all_+pts to pointsWithData
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added TEST case 20901: inputs of the wrong kind are rejected
% - Checks that a case's own figure exists, not that it is the current
%   % figure, which fails at random in hidden runs
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added cases:
%   % shared corners worked out by hand (TEST 20911, 20912)

% TO-DO:
% 2025_11_21 by Sean Brennan, sbrennan@psu.edu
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

%% DEMO case: generate a cost graph and heuristic vector 
figNum = 10001;
titleString = sprintf('DEMO case: plan a straight line path through a map');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% Create polytope field
polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset', [1 100],[], ([100 100]), (-1));

% Trim polytopes on edge of boundary
trim_polytopes = fcn_MapGen_polytopesDeleteByAABB( polytopes, [0.1 0.1 99.9 99.9], (-1));

% Shrink polytopes to form obstacle field
shrunk_polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes, 2.5, (-1));

% Get x and y coordinates of each polytope
xvert = [shrunk_polytopes.xv];
yvert = [shrunk_polytopes.yv];
point_tot = length(xvert);

% Create start and finish points
start_xy = [0 50];
finish_xy = [100 50];
mode = 'xy spatial only';

if 1==1
    [pointsWithData, start, finish] = fcn_VGraph_polytopesGenerateAllPtsTable(shrunk_polytopes, start_xy, finish_xy, -1);
else
    % % OLD:
    % [pointsWithData, start, finish] = fcn_BoundedAStar_polytopesGenerateAllPtsTable(shrunk_polytopes, start_xy, finish_xy, -1);
end


deduped_points_struct = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData(1:end-2,:), (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isstruct(deduped_points_struct));

% Check variable sizes
Npts = 329;
assert(isequal(Npts,length(deduped_points_struct))); 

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

% convex polytope with no gaps
convex_polytope(1).vertices = [0 0; 1 0; 1 1; 0 1; 0 0];
convex_polytope(2).vertices = convex_polytope(1).vertices + ones(5,1)*[1 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(convex_polytope);

% generate pointsWithData table
startXY = [-1, 0.5];
finishXY = [2.5 0.5];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);
deduped_points_struct = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData, (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isstruct(deduped_points_struct));

% Check variable sizes
Npts = 8;
assert(isequal(Npts,length(deduped_points_struct))); 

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
    @(badInput) fcn_VGraph_convertPolytopetoDedupedPoints(badInput), ...
    'VGraph:convertPolytopetoDedupedPoints:badPointsWithData'};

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

%% TEST case: hand-checked points of two touching squares
figNum = 20911;
fprintf(1,'Figure: %.0f: TEST case, hand-checked shared corners\n',figNum);

% Two squares with a common side, from (1,0) to (1,1), a start and a finish
clear polytopes
polytopes(1).vertices = [0 0; 1 0; 1 1; 0 1; 0 0];
polytopes(2).vertices = [1 0; 2 0; 2 1; 1 1; 1 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-1 0.5], [2.5 0.5], -1);
unique_deduped_points_struct = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData, (-1));

% By hand: 10 rows, of which two pairs are the same corner. Sorted by x,
% then by y; the start and the finish are on no obstacle (-1)
expectedXY = [-1 0.5; 0 0; 0 1; 1 0; 1 1; 2 0; 2 1; 2.5 0.5];
expectedPolys = {-1; 1; 1; [1;2]; [1;2]; 2; 2; -1};
assert(isequal([[unique_deduped_points_struct.x]' [unique_deduped_points_struct.y]'], expectedXY));
assert(isequal({unique_deduped_points_struct.polys}', expectedPolys));

%% TEST case: corners closer than the rounding count as one, and the plot shows them
figNum = 20912;
fprintf(1,'Figure: %.0f: TEST case, nearly the same corner\n',figNum);

pointsWithData = [0 0 1 1 1; 1 0 2 1 0; 0 1 3 1 2; 1+1e-7 1e-7 4 2 1; 2 0 5 2 0; 2 1 6 2 2];
unique_deduped_points_struct = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData, (figNum));
assert(isequal(length(unique_deduped_points_struct), 5));
assert(isequal(sort(cellfun(@length, {unique_deduped_points_struct.polys})), [1 1 1 1 2]));

% The figure marks the shared corner by its own symbol
thisFigure = findall(groot,'Type','figure','Number',figNum);
sharedMarks = findobj(thisFigure, 'Tag', 'sharedPoints');
assert(isequal(length(sharedMarks.XData), 1));
assert(abs(sharedMarks.XData - 1) < 1e-6);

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