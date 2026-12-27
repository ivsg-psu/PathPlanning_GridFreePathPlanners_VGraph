% script_test_fcn_VGraph_clearAndBlockedPointsGlobal
% Tests: fcn_VGraph_clearAndBlockedPointsGlobal

% REVISION HISTORY:
% 
% As: ????
% 
% 2022_10_28 by S. Harnett
% - first write of script
% 
% 2025_07_08 - K. Hayes, kaeleahayes@psu.edu
% - Replaced fcn_general_calculation_euclidean_point_to_point_distance
%   % with vector sum method
% 
% 2025_08_01 - K. Hayes
% - cleaned script formatting
% - updated functions for compatibility with MapGen library
% 
% 2025_10_03 - K. Hayes
% - fixed bug causing Npoly assertion failures in DEMO cases
% - fixed bug with missing variables in DEMO case 3
% - fixed bug with missing variables in TEST case 1
% 
% 2025_10_07 by Sean Brennan, sbrennan@psu.edu
% - replaced fcn_MapGen_haltonVoronoiTiling call
%   % with fcn_MapGen_generatePolysFromSeedGeneratorNames
% - added example plotting of visibility for 2025 MECC paper
% 
% 2025_11_01 by Sean Brennan, sbrennan@psu.edu
% - staged script to move out of BoundedAStar and into Visibility Graph
% - matched script's variable names to those inside the function, for
%   % clarity
%
% As: script_test_fcn_Visibility_clearAndBlockedPointsGlobal
% 
% 2025_11_02 by Sean Brennan, sbrennan@psu.edu
% - changed fcn_BoundedAStar_polytopesGenerateAllPtsTable 
%   % to fcn_Visibility_polytopesGenerateAllPtsTable
%
% As: script_test_fcn_VGraph_clearAndBlockedPointsGlobal
% 
% 2025_11_07 by Sean Brennan, sbrennan@psu.edu
% - Renamed script_test_fcn_Visibility_clearAndBlockedPointsGlobal to script_test_fcn_VGraph_clearAndBlockedPointsGlobal
%
% 2025_11_17 by Sean Brennan, sbrennan@psu.edu
% - Updated formatting to Markdown on Rev history
% - Cleaned up variable naming in all functions
%   % vis+ibilityMatrix to vGraph
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added TEST cases from 20911 on: answers worked out by hand
% - Checks that a case's own figure has a plot, not that it is the current
%   % figure, which fails at random in hidden runs
% - Writes its animations into the temporary folder, not into the repo
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - A helper called fcn_VGraph_convertPolytopetoDedupedPoints by an old name
% - Added BUG cases 90001 and 90002: maps whose obstacles touch
% - Added BUG case 90003: a map without any obstacle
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

%% DEMO case: clear and blocked edges of single convex polytope
figNum = 10001;
titleString = sprintf('DEMO case: clear and blocked edges of single convex polytope');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% convex polytope
convex_polytope(1).vertices = [0 0; 1 1; -1 2; -2 1; -1 0; 0 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(convex_polytope);

% generate pointsWithData table
startXY = [-2.5, 1];
finishXY = startXY + [4 0];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);

% Calculate visibility graph
isConcave = [];
[vGraph, visibilityDetailsEachFromPoint] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes,pointsWithData,pointsWithData,(isConcave),(figNum));
sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(vGraph));
assert(isstruct(visibilityDetailsEachFromPoint));

% Check variable sizes
NpolyVertices = length([polytopes.xv]);
assert(size(vGraph,1)==NpolyVertices+2);
assert(size(vGraph,2)==NpolyVertices+2);
assert(size(visibilityDetailsEachFromPoint,2)==NpolyVertices+2);

% Check variable values
% Check manually

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% DEMO case: clear and blocked edges of two convex polytopes
figNum = 10002;
titleString = sprintf('DEMO case: clear and blocked edges of two convex polytopes');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% convex polytope
convex_polytope(1).vertices = [0 0; 1 1; -1 2; -2 1; -1 0; 0 0];
convex_polytope(2).vertices = [1.5 1.5; 2 0.5; 3 3; 1.5 2; 1.5 1.5];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(convex_polytope);

% generate pointsWithData table
startXY = [-2.5, 1];
finishXY = [4 1];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);

% Calculate visibility graph
isConcave = [];
[vGraph, visibilityDetailsEachFromPoint] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes,pointsWithData,pointsWithData,(isConcave),(figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(vGraph));
assert(isstruct(visibilityDetailsEachFromPoint));

% Check variable sizes
NpolyVertices = length([polytopes.xv]);
assert(size(vGraph,1)==NpolyVertices+2);
assert(size(vGraph,2)==NpolyVertices+2);
assert(size(visibilityDetailsEachFromPoint,2)==NpolyVertices+2);

% Check variable values
% Check this manually

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% DEMO case: clear and blocked edges of concave polytope
figNum = 10002;
titleString = sprintf('DEMO case: clear and blocked edges of concave polytope');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% nonconvex polytope
concave_polytope(1).vertices = [0 0; 1 1; 0.5, 2.5; -2, 2.5; -1 2; -2 1; -1 0; 0 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(concave_polytope,1);

% generate pointsWithData table
startXY = [-2.5, 1];
finishXY = startXY + [4 0];
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);

% calculate visibility graph
isConcave = 1;
[vGraph, visibilityDetailsEachFromPoint] = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopes,pointsWithData,pointsWithData,(isConcave),(figNum));

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(vGraph));
assert(isstruct(visibilityDetailsEachFromPoint));

% Check variable sizes
NpolyVertices = length([polytopes.xv]);
assert(size(vGraph,1)==NpolyVertices+2);
assert(size(vGraph,2)==NpolyVertices+2);
assert(size(visibilityDetailsEachFromPoint,2)==NpolyVertices+2);

% Check variable values
% Check this manually

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% DEMO case: compute a complex visibility graph
figNum = 10003;
titleString = sprintf('DEMO case: compute a complex visibility graph');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% generate map
Halton_seed = 10;
low_pt = 1+Halton_seed; high_pt = 11+Halton_seed; % range of Halton points to use to generate the tiling
trim_polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset',[low_pt,high_pt]);

% shink the polytopes so that they are no longer tiled
gap_size = 0.05; % desired average maximum radius
polytopes = fcn_MapGen_polytopesShrinkEvenly(trim_polytopes,gap_size);

% plot the map

% axes_limits = [0 1 0 1]; % x and y axes limits
% axis_style = 'square'; % plot axes style
plotFormat.Color = 'Blue'; % edge line plotting
plotFormat.LineStyle = '-';
plotFormat.LineWidth = 2; % linewidth of the edge
fillFormat = [1 0 0 1 0.4];
%fcn_MapGen_plotPolytopes(polytopes,figNum,line_spec,line_width,axes_limits,axis_style);
fcn_MapGen_plotPolytopes(polytopes,(plotFormat),(fillFormat),(figNum));
hold on
box on
axis([-0.1 1.1 -0.1 1.1]);
xlabel('x')
ylabel('y')


% generate pointsWithData table
startXY = [0 0.5];
finishXY = [1 0.5];
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);


% calculate visibility graph
isConcave = [];
[vGraph, visibilityDetailsEachFromPoint] = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes,pointsWithData,pointsWithData,(isConcave),(-1));

% Specify the output file name and animated GIF parameters
filename = fullfile(tempdir,'fcn_VGraph_clearAndBlockedPointsGlobal_vGraphAnimation.gif'); 
delayTime = 0.1; % Delay between frames in seconds
loopCount = Inf; % Loop indefinitely (0 for no loop)

% plot visibility graph edges
if 1==1

    fcn_VGraph_plotVGraph(vGraph, pointsWithData, 'g-', []);

    % Plot just one result in a different color
    priorPlot = [];
    for ith_fromIndex = 1:size(vGraph,1)
        pointsToPlot = [];
        for jth_toIndex = 1:size(vGraph,1)
            if vGraph(ith_fromIndex,jth_toIndex) == 1
                % plot([pointsWithData(i,1),pointsWithData(j,1)],[pointsWithData(i,2),pointsWithData(j,2)],'-g')
                % pause(0.01);
                pointsToPlot = [pointsToPlot; [pointsWithData(ith_fromIndex,1:2); pointsWithData(jth_toIndex,1:2); nan(1,2)]]; %#ok<AGROW>

            end
        end
        if ith_fromIndex~=1
            set(priorPlot,'Visible','off');
        end
        h_plot = plot(pointsToPlot(:,1),pointsToPlot(:,2),'r-','LineWidth',2);
        drawnow;

        if 1==1 % To save movie
            % Capture the current frame
            frame = getframe(gcf);
            im = frame2im(frame);
            [imind, cm] = rgb2ind(im, 256); % Convert to indexed image

            % Write the frame to the GIF
            if ith_fromIndex == 1
                % Create a new GIF file for the first frame
                imwrite(imind, cm, filename, 'gif', 'LoopCount', loopCount, 'DelayTime', delayTime);
            else
                % Append subsequent frames
                imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', delayTime);
            end
        end
        priorPlot = h_plot;
    end
end

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(vGraph));
assert(isstruct(visibilityDetailsEachFromPoint));

% Check variable sizes
NpolyVertices = length([polytopes.xv]);
assert(size(vGraph,1)==NpolyVertices+2);
assert(size(vGraph,2)==NpolyVertices+2);
assert(size(visibilityDetailsEachFromPoint,2)==NpolyVertices+2);

% Check variable values
% Check this manually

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

%% TEST case: zero gap between polytopes, make sure visibility is same as very small gap
figNum = 20001;
titleString = sprintf('TEST case: zero gap between polytopes, make sure visibility is same as very small gap');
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

% Calculate visibility graph
isConcave = [];
vGraphNoGaps = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave),(figNum*100));

% convex polytope with gaps
coreSquare = [0 0; 1 0; 1 1; 0 1; 0 0];
convex_polytope(1).vertices = coreSquare*0.95;
convex_polytope(2).vertices = coreSquare*0.95 + ones(5,1)*[1 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(convex_polytope);

% generate pointsWithData table
startXY = [-1, 0.5];
finishXY = [2.5 0.5];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);

% Calculate visibility graph
isConcave = [];
vGraphWithGaps = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (figNum));

sgtitle(titleString, 'Interpreter','none');

% Check equivalency
assert(~isequal(vGraphNoGaps, vGraphWithGaps))

% Make sure plot opened up
assert(~isempty(findobj(findall(groot,'Type','figure','Number',figNum),'Type','axes')));

%% TEST case: zero gap between polytopes, make sure visibility is same as very small gap
figNum = 20002;
titleString = sprintf('TEST case: zero gap between polytopes, make sure visibility is same as very small gap');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;


flag_do_plot = 1;

% test zero gap case
% generate map
Halton_seed = 10;
low_pt = 1+Halton_seed; high_pt = 11+Halton_seed; % range of Halton points to use to generate the tiling
polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset',[low_pt,high_pt]);
% shink the polytopes so that they are no longer tiled
gap_size = 0.01; % desired average maximum radius
if gap_size ~=0
    polytopesWithGap = fcn_MapGen_polytopesShrinkEvenly(polytopes,gap_size);
end

% plot the maps both with and without gaps
if flag_do_plot
    axes_limits = [0 1 0 1]; % x and y axes limits
    axis_style = 'square'; % plot axes style

    plotFormat.Color = 'Blue'; % edge line plotting
    plotFormat.LineStyle = '-';
    plotFormat.LineWidth = 2; % linewidth of the edge
    fillFormat = [];
    fcn_MapGen_plotPolytopes(polytopes,(plotFormat),(fillFormat),(figNum));

    hold on
    box on
    axis square
    axis(axes_limits);
    xlabel('x')
    ylabel('y')

    plotFormat.Color = [1 0 0]; % edge line plotting
    plotFormat.LineStyle = '-';
    plotFormat.LineWidth = 1; % linewidth of the edge
    fillFormat = [];
    fcn_MapGen_plotPolytopes(polytopesWithGap,(plotFormat),(fillFormat),(figNum));

end

% generate pointsWithData table for both cases
startXY = [-2.5, 1];
finishXY = startXY + [4 0];
pointsWithDataNoGaps   = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);
pointsWithDataWithGaps = fcn_VGraph_polytopesGenerateAllPtsTable(polytopesWithGap, startXY, finishXY,-1);

% calculate visibility graphs
vGraphNoGaps = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopes,pointsWithDataNoGaps,pointsWithDataNoGaps);
vGraphWithGaps = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopesWithGap,pointsWithDataWithGaps,pointsWithDataWithGaps);

deduped_pts = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithDataNoGaps);


% deduped_pts = fcn_convert_polytope_struct_to_deduped_points(pointsWithDataNoGaps);
% % plot visibility graph edges
% figure(figNum)
% if flag_do_plot && gap_size ==0
%     for ith_fromIndex = 1:size(vGraph,1)
%         for jth_toIndex = 1:size(vGraph,1)
%             if vGraph(ith_fromIndex,jth_toIndex) == 1
%                 plot([deduped_pts(ith_fromIndex).x,deduped_pts(jth_toIndex).x],[deduped_pts(ith_fromIndex).y,deduped_pts(jth_toIndex).y],'--g','LineWidth',1)
%             end
%         end
%     end
% end
% if flag_do_plot && gap_size ~=0
%     for ith_fromIndex = 1:size(vGraph,1)
%         for jth_toIndex = 1:size(vGraph,1)
%             if vGraph(ith_fromIndex,jth_toIndex) == 1
%                 plot([pointsWithData(ith_fromIndex,1),pointsWithData(jth_toIndex,1)],[pointsWithData(ith_fromIndex,2),pointsWithData(jth_toIndex,2)],'--g','LineWidth',2)
%             end
%         end
%     end
% end

sgtitle(titleString, 'Interpreter','none');

% Check variable types
assert(isnumeric(vGraphWithGaps));
% assert(isstruct(visibilityDetailsEachFromPoint));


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

% convex polytope
convex_polytope(1).vertices = [0 0; 1 1; -1 2; -2 1; -1 0; 0 0];
convex_polytope(2).vertices = [1.5 1.5; 2 0.5; 3 3; 1.5 2; 1.5 1.5];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(convex_polytope);

% generate pointsWithData table
startXY = [-2.5, 1];
finishXY = [4 1];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);

% Calculate visibility graph
isConcave = [];
[vGraph, visibilityDetailsEachFromPoint] = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave),([]));

% Check variable types
assert(isnumeric(vGraph));
assert(isstruct(visibilityDetailsEachFromPoint));

% Check variable sizes
NpolyVertices = length([polytopes.xv]);
assert(size(vGraph,1)==NpolyVertices+2);
assert(size(vGraph,2)==NpolyVertices+2);
assert(size(visibilityDetailsEachFromPoint,2)==NpolyVertices+2);

% Check variable values
% Check this manually

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

% convex polytope
convex_polytope(1).vertices = [0 0; 1 1; -1 2; -2 1; -1 0; 0 0];
convex_polytope(2).vertices = [1.5 1.5; 2 0.5; 3 3; 1.5 2; 1.5 1.5];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(convex_polytope);

% generate pointsWithData table
startXY = [-2.5, 1];
finishXY = [4 1];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);

% Calculate visibility graph
isConcave = [];
[vGraph, visibilityDetailsEachFromPoint] = ...
    fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave),(-1));

% Check variable types
assert(isnumeric(vGraph));
assert(isstruct(visibilityDetailsEachFromPoint));

% Check variable sizes
NpolyVertices = length([polytopes.xv]);
assert(size(vGraph,1)==NpolyVertices+2);
assert(size(vGraph,2)==NpolyVertices+2);
assert(size(visibilityDetailsEachFromPoint,2)==NpolyVertices+2);

% Check variable values
% Check this manually

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

% convex polytope
convex_polytope(1).vertices = [0 0; 1 1; -1 2; -2 1; -1 0; 0 0];
convex_polytope(2).vertices = [1.5 1.5; 2 0.5; 3 3; 1.5 2; 1.5 1.5];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(convex_polytope);

% generate pointsWithData table
startXY = [-2.5, 1];
finishXY = [4 1];
isConcave = [];

pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);

Niterations = 10;

% Do calculation without pre-calculation
tic;
for ith_test = 1:Niterations
    % Call the function
    [vGraph, visibilityDetailsEachFromPoint] = ...
        fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave),([]));
end
slow_method = toc;

% Do calculation with pre-calculation, FAST_MODE on
tic;
for ith_test = 1:Niterations
    % Call the function
    [vGraph, visibilityDetailsEachFromPoint] = ...
        fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave),(-1));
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

%% BUG case: graphs of maps with touching obstacles agree with a second method
figNum = 90001;
fprintf(1,'Figure: %.0f: BUG case, maps with touching obstacles against a second method\n',figNum);

% For automatic testing only: the same random maps every time, and the
% random numbers put back afterward
oldRandomState = rng(90001);
numDifferent = [0 0];
for ith_map = 1:6
    % A sheet of 3 x 2 four-sided obstacles without any gap. Its 4 x 3 corners
    % are moved a little, each once, so neighbors still share them
    [cornerX, cornerY] = meshgrid(0:3, 0:2);
    cornerX = cornerX + 0.25*(rand(3,4)-0.5);
    cornerY = cornerY + 0.25*(rand(3,4)-0.5);
    clear polytopes
    for ith_poly = 1:6
        column = mod(ith_poly-1,3) + 1;
        row = floor((ith_poly-1)/3) + 1;
        cornerIDs = sub2ind([3 4], [row row row+1 row+1 row], [column column+1 column+1 column column]);
        polytopes(ith_poly).vertices = [cornerX(cornerIDs)' cornerY(cornerIDs)'];
    end
    polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
    pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-1 0.9+0.2*rand], [4 0.9+0.2*rand], -1);
    expectedVGraph = fcn_INTERNAL_vGraphByCutting(polytopes, pointsWithData(:,1:2));
    for isConcave = [0 1]
        vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
        numDifferent(isConcave+1) = numDifferent(isConcave+1) + nnz(vGraph ~= expectedVGraph);
    end
end
rng(oldRandomState);
assert(isequal(numDifferent, [0 0]), 'Entries that differ, in convex and concave mode: %s', mat2str(numDifferent));

%% BUG case: graph of a gap-free map from MapGen, whose corners are rounded
figNum = 90002;
fprintf(1,'Figure: %.0f: BUG case, a gap-free map with rounded corners\n',figNum);

polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset',[11 21]);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [], [], -1);

% Without any gap, a corner sees only the corners in its own place, and those
% at the other end of an obstacle's side. Corners in one place are up to about
% 1e-6 apart here, on a map of size 1
[~, ~, placeIDs] = uniquetol(pointsWithData(:,1:2), 1e-5, 'ByRows', true);
isNextPlace = eye(max(placeIDs))==1;
for ith_poly = 1:length(polytopes)
    placesOfPoly = placeIDs(pointsWithData(:,4)==ith_poly);
    nextPlaces = placesOfPoly([2:end 1]);
    isNextPlace(sub2ind(size(isNextPlace), placesOfPoly, nextPlaces)) = true;
    isNextPlace(sub2ind(size(isNextPlace), nextPlaces, placesOfPoly)) = true;
end
expectedVGraph = double(isNextPlace(placeIDs, placeIDs));
for isConcave = [0 1]
    vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
    assert(isequal(vGraph, vGraph'));
    assert(isequal(vGraph, expectedVGraph), 'Mode %.0f: %.0f entries differ', isConcave, nnz(vGraph~=expectedVGraph));
end

%% BUG case: graph of a map without any obstacle
figNum = 90003;
fprintf(1,'Figure: %.0f: BUG case, a map without any obstacle\n',figNum);

pointsWithData = [0 0 1 -1 1; 4 4 2 -1 2];
square = struct('xv', [0 1 1 0], 'yv', [0 0 1 1]);
for noObstacles = {[], square([])}
    for isConcave = [0 1]
        vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(noObstacles{1}, pointsWithData, pointsWithData, (isConcave), (-1));
        assert(isequal(vGraph, ones(2)));
    end
end

%% TEST case: hand-checked graph of two squares between start and finish
figNum = 20911;
fprintf(1,'Figure: %.0f: TEST case, hand-checked graph of two squares\n',figNum);

%      4-----3     8-----7
%  9   |     |     |     |   10       corner 1 is at (0,0), corner 2 at (2,0)
%      1-----2     5-----6
clear polytopes
polytopes(1).vertices = [0 0; 2 0; 2 2; 0 2; 0 0];
polytopes(2).vertices = [4 0; 6 0; 6 2; 4 2; 4 0];
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-2 1], [8 1], -1);

% By hand: the sides of each square; the four lines across the gap; and the
% two near corners from the start and from the finish. Every other line runs
% through a square, or through a corner on its way.
expectedEdges = [...
    1 2; 2 3; 3 4; 4 1; ...
    5 6; 6 7; 7 8; 8 5; ...
    2 5; 3 8; 2 8; 3 5; ...
    9 1; 9 4; ...
    10 6; 10 7];
expectedVGraph = eye(10); % Every point sees itself
expectedVGraph(sub2ind([10 10], expectedEdges(:,1), expectedEdges(:,2))) = 1;
expectedVGraph(sub2ind([10 10], expectedEdges(:,2), expectedEdges(:,1))) = 1;

% Call the function. For convex obstacles, both modes give the same graph
isConcave = 0;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
assert(isequal(vGraph, expectedVGraph));
isConcave = 1;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
assert(isequal(vGraph, expectedVGraph));

%% TEST case: hand-checked graph of a U shape, in convex and in concave mode
figNum = 20912;
fprintf(1,'Figure: %.0f: TEST case, hand-checked graph of a U shape\n',figNum);

%          10
%   8---7      4---3
%   |   |  9   |   |       corner 1 is at (0,0), corner 2 at (6,0)
%   |   6------5   |       the notch goes from x = 2 to 4, down to y = 2
%   1--------------2
clear polytopes
polytopes(1).vertices = [0 0; 6 0; 6 4; 4 4; 4 2; 2 2; 2 4; 0 4; 0 0];
flagIsNonConvex = 1;
polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes, (flagIsNonConvex));
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [3 3], [3 6], -1);

% By hand: the 8 sides; the start (9) sees the corners of the notch and the
% finish; the finish (10) sees the top and the notch
convexEdges = [...
    1 2; 2 3; 3 4; 4 5; 5 6; 6 7; 7 8; 8 1; ...
    9 4; 9 5; 9 6; 9 7; 9 10; ...
    10 3; 10 4; 10 5; 10 6; 10 7; 10 8];
% Concave mode adds the three lines across the notch, and no line inside the U
concaveEdges = [convexEdges; 4 7; 4 6; 5 7];

isConcave = 0;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
[toIndices, fromIndices] = find(triu(vGraph,1)');
assert(isequal([fromIndices toIndices], sortrows(sort(convexEdges,2))));
assert(isequal(vGraph, vGraph'));

isConcave = 1;
vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (isConcave), (-1));
[toIndices, fromIndices] = find(triu(vGraph,1)');
assert(isequal([fromIndices toIndices], sortrows(sort(concaveEdges,2))));
assert(isequal(vGraph, vGraph'));

%% TEST case: graphs of random maps agree with a second method
figNum = 20913;
fprintf(1,'Figure: %.0f: TEST case, random maps against a second method\n',figNum);

% For automatic testing only: the same random maps every time, and the
% random numbers put back afterward
oldRandomState = rng(20913);
numDifferent = 0;
for ith_map = 1:8
    % Six convex obstacles, each inside its own circle, so none overlap
    clear polytopes
    for ith_poly = 1:6
        numCorners = randi([3 6]);
        cornerAngles = 2*pi*((0:numCorners-1)' + 0.6*rand(numCorners,1))/numCorners;
        centerXY = [mod(ith_poly-1,3) floor((ith_poly-1)/3)] + 0.1*rand(1,2);
        cornersXY = centerXY + 0.44*[cos(cornerAngles) sin(cornerAngles)];
        polytopes(ith_poly).vertices = [cornersXY; cornersXY(1,:)];
    end
    polytopes = fcn_MapGen_polytopesFillFieldsFromVertices(polytopes);
    pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-1 rand], [3 rand], -1);
    vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, ([]), (-1));

    % The second method cuts each line with each obstacle, and measures the
    % part of the line that is inside
    expectedVGraph = fcn_INTERNAL_vGraphByCutting(polytopes, pointsWithData(:,1:2));
    numDifferent = numDifferent + nnz(vGraph ~= expectedVGraph);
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
pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, [-2 1], [8 1], -1);

% A figNum given one position too early, with nothing after it, is the
% mistake that this error is for
calls = {...
    @(value) fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (value)), ...
    @(value) fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (value), ([])), ...
    @(value) fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, pointsWithData, pointsWithData, (value), (-1))};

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
assert(all(strcmp(errorIDs, 'VGraph:clearAndBlockedPointsGlobal:badIsConcave')));

%% Fail conditions
if 1==0


    % broken test for 0 gap size special case that is not implemented
    % generate map
    polytopes = fcn_MapGen_generatePolysFromSeedGeneratorNames('haltonset',[low_pt,high_pt]);
    % shink the polytopes so that they are no longer tiled
    gap_size = 0; % desired average maximum radius
    if gap_size ~=0
        polytopes = fcn_MapGen_polytopesShrinkFromEdges(polytopes,gap_size);
    end

    % plot the map
    if flag_do_plot
        fig = 299; % figure to plot on
        line_spec = 'b-'; % edge line plotting
        line_width = 2; % linewidth of the edge
        axes_limits = [0 1 0 1]; % x and y axes limits
        axis_style = 'square'; % plot axes style
        fcn_MapGen_plotPolytopes(polytopes,fig,line_spec,line_width,axes_limits,axis_style);
        hold on
        box on
        xlabel('x')
        ylabel('y')
    end

    % generate pointsWithData table
    pointsWithData = fcn_VGraph_polytopesGenerateAllPtsTable(polytopes, startXY, finishXY,-1);

    % calculate vibility graph
    tic;
    vGraph = fcn_VGraph_clearAndBlockedPointsGlobal(polytopes,pointsWithData,pointsWithData);
    toc;
    deduped_pts = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData);
    % plot visibility graph edges
    if flag_do_plot && gap_size ==0
        for ith_fromIndex = 1:size(vGraph,1)
            for jth_toIndex = 1:size(vGraph,1)
                if vGraph(ith_fromIndex,jth_toIndex) == 1
                    plot([deduped_pts(ith_fromIndex).x,deduped_pts(jth_toIndex).x],[deduped_pts(ith_fromIndex).y,deduped_pts(jth_toIndex).y],'--g','LineWidth',1)
                end
            end
        end
    end
    if flag_do_plot && gap_size ~=0
        for ith_fromIndex = 1:size(vGraph,1)
            for jth_toIndex = 1:size(vGraph,1)
                if vGraph(ith_fromIndex,jth_toIndex) == 1
                    plot([pointsWithData(ith_fromIndex,1),pointsWithData(jth_toIndex,1)],[pointsWithData(ith_fromIndex,2),pointsWithData(jth_toIndex,2)],'--g','LineWidth',2)
                end
            end
        end
    end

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

%% fcn_INTERNAL_vGraphByCutting
function vGraph = fcn_INTERNAL_vGraphByCutting(polytopes, pointsXY)
% A second way to find the visibility graph, for convex obstacles only. It
% shares no code with the library. Each obstacle is the overlap of the half
% planes to the left of its sides (its corners go counter-clockwise). Going
% along a line from fraction 0 to 1, each half plane cuts off one end; what is
% left is the part inside the obstacle. The line is blocked if any is left.
numPoints = size(pointsXY,1);
tolerance = 1e-9;
vGraph = ones(numPoints);
for ith_from = 1:numPoints
    for jth_to = 1:numPoints
        lineVector = pointsXY(jth_to,:) - pointsXY(ith_from,:);
        for ith_poly = 1:length(polytopes)
            corners = polytopes(ith_poly).vertices(1:end-1,:);
            sides = diff(polytopes(ith_poly).vertices);
            sides = sides./vecnorm(sides,2,2);
            toStart = pointsXY(ith_from,:) - corners;
            % Distance inside each half plane, at the line's start, and how it
            % changes along the line
            depthAtStart = sides(:,1).*toStart(:,2) - sides(:,2).*toStart(:,1);
            depthChange  = sides(:,1)*lineVector(2) - sides(:,2)*lineVector(1);
            isParallel = abs(depthChange) < tolerance;
            if any(isParallel & depthAtStart < tolerance)
                continue % The line runs outside or along one of the sides
            end
            crossings = -depthAtStart./depthChange;
            enters = max([0; crossings(~isParallel & depthChange>0)]);
            leaves = min([1; crossings(~isParallel & depthChange<0)]);
            if leaves - enters > tolerance
                vGraph(ith_from,jth_to) = 0;
            end
        end
    end
end
end % Ends fcn_INTERNAL_vGraphByCutting
