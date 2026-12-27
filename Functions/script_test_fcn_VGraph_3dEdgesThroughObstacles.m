% script_test_fcn_VGraph_3dEdgesThroughObstacles
% Tests: fcn_VGraph_3dEdgesThroughObstacles

% REVISION HISTORY:
%
% As: script_test_fcn_Visibility_3dEdgesThroughObstacles, in the BoundedAStar
% repo
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of this test, with answers worked out by hand
%
% As: script_test_fcn_VGraph_3dEdgesThroughObstacles
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from the BoundedAStar repo
% - Added the reference answers, the option MeetOnlyAt, wrong inputs, and the
%   % bugs found during the move

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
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

%% DEMO case: edges around and through a box that stands still
figNum = 10001;
titleString = sprintf('DEMO case: edges around and through a box that stands still');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); clf;

% A square box from (40,40) to (60,60), there from time 0 to 20. One row per
% corner and time: [x y t corner]
corners = [40 40; 60 40; 60 60; 40 60];
timeSpacePolytopes = struct('vertices', [corners zeros(4,1) (1:4)'; corners 20*ones(4,1) (1:4)']);

% Its four walls in x, y and time, each as two triangles
nextCorner = [2 3 4 1];
early = [corners zeros(4,1)];
late  = [corners 20*ones(4,1)];
allSurfels = [early early(nextCorner,:) late(nextCorner,:); early late(nextCorner,:) late];

% Each row is a point: x, y, time
edgeStarts = [
    0  0  0      % passes in front of the box
    0  50 0      % goes in at the left side and out at the right side
    40 40 0      % from corner to opposite corner: the diagonal
    20 20 0      % meets the corner (40,40) at time 5, and goes on inside
    20 20 0      % stops at that corner
    40 40 0];    % along a side
edgeEnds = [
    100 20 20
    100 50 20
    60  60 5
    60  60 10
    40  40 5
    60  40 7];

% Call the function
isThrough = fcn_VGraph_3dEdgesThroughObstacles(edgeStarts, edgeEnds, allSurfels, timeSpacePolytopes, FigNum=figNum);
title(titleString, 'Interpreter','none');

% Check variable types and values
assert(islogical(isThrough));
assert(isequal(isThrough,logical([0; 1; 1; 1; 0; 0])));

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

%% TEST case: a box that moves
figNum = 20001;
fprintf(1,'Figure: %.0f: TEST case, a box that moves\n',figNum);

% The box moves 20 to the right in 20 seconds
[timeSpacePolytopes, allSurfels] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60],[20 0]);
edgeStarts = [
    50 50 0       % waits at (50,50): inside at the start, until the left side passes at time 10
    65 50 0       % waits at (65,50): the box arrives at time 5
    65 50 0       % leaves before the box arrives
    40 40 0];     % rides along with a corner
edgeEnds = [
    50 50 20
    65 50 20
    65 50 4
    60 40 20];
isThrough = fcn_VGraph_3dEdgesThroughObstacles(edgeStarts, edgeEnds, allSurfels, timeSpacePolytopes);
assert(isequal(isThrough,logical([1; 1; 0; 0])));

%% TEST case: an obstacle with a notch (concave)
figNum = 20002;
fprintf(1,'Figure: %.0f: TEST case, an obstacle with a notch\n',figNum);

% A U shape, open at the top: the notch is from x = 45 to 55, above y = 45
[timeSpacePolytopes, allSurfels] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 55 60; 55 45; 45 45; 45 60; 40 60],[0 0]);
edgeStarts = [
    50 70 0       % down into the notch, and stops there
    50 70 0       % the same, but goes on through the bottom
    45 60 0       % across the opening, from corner to corner
    40 60 0       % from the outer corner to the notch's bottom corner, inside the left arm
    45 45 0];     % diagonally through the notch, from corner to corner
edgeEnds = [
    50 46 10
    50 30 10
    55 60 10
    45 45 10
    55 60 10];
isThrough = fcn_VGraph_3dEdgesThroughObstacles(edgeStarts, edgeEnds, allSurfels, timeSpacePolytopes);
assert(isequal(isThrough,logical([0; 1; 0; 1; 0])));

%% TEST case: two obstacles, no obstacle, and no edges
figNum = 20003;
fprintf(1,'Figure: %.0f: TEST case, two obstacles, no obstacle, and no edges\n',figNum);

[firstPolytope, firstSurfels]   = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60],[0 0]);
[secondPolytope, secondSurfels] = fcn_INTERNAL_makeObstacle([0 0; 10 0; 5 10],[0 0]);
timeSpacePolytopes = [firstPolytope, secondPolytope];
allSurfels = [firstSurfels; secondSurfels];
isThrough = fcn_VGraph_3dEdgesThroughObstacles([0 0 0; 0 20 0], [5 10 5; 100 20 20], allSurfels, timeSpacePolytopes);
assert(isequal(isThrough,[false; false])); % along a side of the triangle; between both
isThrough = fcn_VGraph_3dEdgesThroughObstacles([5 -5 0], [5 10 5], allSurfels, timeSpacePolytopes);
assert(isequal(isThrough,true));           % up through the triangle
isThrough = fcn_VGraph_3dEdgesThroughObstacles(zeros(0,3), zeros(0,3), allSurfels, timeSpacePolytopes);
assert(isempty(isThrough));
isThrough = fcn_VGraph_3dEdgesThroughObstacles([5 -5 0], [5 10 5], [], []);
assert(isequal(isThrough,false));

%% TEST case: the same answers as before the move from BoundedAStar
figNum = 20004;
fprintf(1,'Figure: %.0f: TEST case, the same answers as before the move from BoundedAStar\n',figNum);

referenceData = load('DATA_fcn_VGraph_3dGraph_referenceAnswers.mat','referenceCases');
assert(isequal(length(referenceData.referenceCases),3));
for ith_case = 1:3
    thisCase = referenceData.referenceCases(ith_case);
    isThrough = fcn_VGraph_3dEdgesThroughObstacles(thisCase.edgeStarts, thisCase.edgeEnds, thisCase.allSurfels, thisCase.timeSpacePolytopes);
    assert(isequal(isThrough, thisCase.isThrough));
end

%% TEST case: with MeetOnlyAt, a surface may be met at the given points only
figNum = 20005;
fprintf(1,'Figure: %.0f: TEST case, the option MeetOnlyAt\n',figNum);

[timeSpacePolytopes, allSurfels] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60],[0 0]);
edgeStarts = [
    0 50 0        % stops at the left side, at a point that is not given
    0 45 0        % stops at the left side, at a point that is given
    0 0  0        % never meets the box
    0 50 0];      % goes through
edgeEnds = [
    40 50 5
    40 45 5
    100 20 20
    100 50 20];
isThrough = fcn_VGraph_3dEdgesThroughObstacles(edgeStarts, edgeEnds, allSurfels, timeSpacePolytopes);
assert(isequal(isThrough,logical([0; 0; 0; 1])));
isThrough = fcn_VGraph_3dEdgesThroughObstacles(edgeStarts, edgeEnds, allSurfels, timeSpacePolytopes, MeetOnlyAt=[40 45 5; 1 2 3]);
assert(isequal(isThrough,logical([1; 0; 0; 1])));

%% TEST case: many edges, which are checked in blocks
figNum = 20006;
fprintf(1,'Figure: %.0f: TEST case, more edges than one block holds\n',figNum);

% 8 triangles make blocks of 125,000 edges. Every second edge goes through
[timeSpacePolytopes, allSurfels] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60],[0 0]);
isThrough = fcn_VGraph_3dEdgesThroughObstacles(repmat([0 50 0; 0 0 0],70000,1), repmat([100 50 20; 100 20 20],70000,1), allSurfels, timeSpacePolytopes);
assert(isequal(isThrough, repmat([true; false],70000,1)));

%% TEST case: inputs of the wrong kind give this function's own error
figNum = 20901;
fprintf(1,'Figure: %.0f: TEST case, inputs of the wrong kind\n',figNum);

[box, surfels] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60],[0 0]);
extraTime = struct('vertices',[box.vertices; 40 40 10 1]);
twiceListed = struct('vertices',[box.vertices; box.vertices(1,:)]);

% Each row: bad inputs, a call that uses one of them, and the error it must give
cases = {...
    {[1 2], [1 2 nan], {1}, 'text'}, ...
    @(badInput) fcn_VGraph_3dEdgesThroughObstacles(badInput, [1 1 1], surfels, box), ...
    'VGraph:Visibility3dEdgesThroughObstacles:badEdgeStarts'; ...
    {[1 2], [1 1 1; 2 2 2], [1 2 inf], 'abc'}, ...
    @(badInput) fcn_VGraph_3dEdgesThroughObstacles([0 0 0], badInput, surfels, box), ...
    'VGraph:Visibility3dEdgesThroughObstacles:badEdgeEnds'; ...
    {ones(2,8), nan(1,9), {1}, 'text'}, ...
    @(badInput) fcn_VGraph_3dEdgesThroughObstacles([0 0 0], [1 1 1], badInput, box), ...
    'VGraph:Visibility3dEdgesThroughObstacles:badAllSurfels'; ...
    {5, 'text', struct('corners',1), struct('vertices',ones(2,3)), struct('vertices',[]), extraTime, twiceListed}, ...
    @(badInput) fcn_VGraph_3dEdgesThroughObstacles([0 0 0], [1 1 1], surfels, badInput), ...
    'VGraph:Visibility3dEdgesThroughObstacles:badTimeSpacePolytopes'; ...
    {[1 2], [1 2 nan], 'text', {1}}, ...
    @(badInput) fcn_VGraph_3dEdgesThroughObstacles([0 0 0], [1 1 1], surfels, box, MeetOnlyAt=badInput), ...
    'VGraph:Visibility3dEdgesThroughObstacles:badMeetOnlyAt'};
fcn_INTERNAL_checkErrors(cases);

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

%% FAST mode: an empty FigNum and a FigNum of -1 give the same, and no figure
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty FigNum, and FigNum=-1\n',figNum);

[timeSpacePolytopes, allSurfels] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60],[0 0]);
numFiguresBefore = length(findall(groot,'Type','figure'));
isThroughEmpty = fcn_VGraph_3dEdgesThroughObstacles([0 50 0; 0 0 0], [100 50 20; 100 20 20], allSurfels, timeSpacePolytopes, FigNum=[]);
isThroughFast  = fcn_VGraph_3dEdgesThroughObstacles([0 50 0; 0 0 0], [100 50 20; 100 20 20], allSurfels, timeSpacePolytopes, FigNum=-1);
assert(isequal(isThroughEmpty,[true; false]));
assert(isequal(isThroughFast,isThroughEmpty));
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

close all;

%% BUG case: the answer does not depend on the unit of length (B003)
figNum = 90001;
fprintf(1,'Figure: %.0f: BUG case, a map in smaller and larger units\n',figNum);

% Before, surfaces were missed on maps with small numbers. The long first edge
% was then called free, since its middle is outside the box
[timeSpacePolytopes, allSurfels] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60],[20 0]);
edgeStarts = [0 50 0; 0 0 0; 65 50 0; 65 50 0];
edgeEnds   = [300 50 20; 100 20 20; 65 50 20; 65 50 4];
expected = logical([1; 0; 1; 0]);
assert(isequal(fcn_VGraph_3dEdgesThroughObstacles(edgeStarts, edgeEnds, allSurfels, timeSpacePolytopes), expected));
for unitFactor = [1000 0.1 0.01 1e-3 1e-4 1e-6 1e-9]
    smallPolytopes.vertices = timeSpacePolytopes.vertices.*[unitFactor*[1 1 1] 1];
    isThrough = fcn_VGraph_3dEdgesThroughObstacles(unitFactor*edgeStarts, unitFactor*edgeEnds, unitFactor*allSurfels, smallPolytopes);
    assert(isequal(isThrough, expected));
end

%% BUG case: edges that leave through the ceiling, with walls only (B005)
figNum = 90002;
fprintf(1,'Figure: %.0f: BUG case, edges that leave through the ceiling\n',figNum);

% The box is there until time 20. Without a ceiling among the triangles, these
% edges meet no surface, and their middles are after or before the box
[timeSpacePolytopes, allSurfels] = fcn_INTERNAL_makeObstacle([40 40; 60 40; 60 60; 40 60],[0 0]);
edgeStarts = [
    50 50 15      % inside, and stays until long after the box is gone
    50 50 -40     % there from long before the box, until it is inside
    50 50 20      % starts just when the box is gone
    50 50 -40];   % leaves just when the box comes
edgeEnds = [
    50 50 60
    50 50 5
    50 50 60
    50 50 0];
isThrough = fcn_VGraph_3dEdgesThroughObstacles(edgeStarts, edgeEnds, allSurfels, timeSpacePolytopes);
assert(isequal(isThrough,logical([1; 1; 0; 0])));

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

%% fcn_INTERNAL_makeObstacle
function [timeSpacePolytope, surfels] = fcn_INTERNAL_makeObstacle(corners, movement)
% One obstacle from time 0 to 20, which moves by [dx dy] in that time. Only its
% walls are made: no floor and no ceiling
finalTime = 20;
Ncorners = size(corners,1);
ids = (1:Ncorners)';
later = corners + movement;
timeSpacePolytope.vertices = [corners, zeros(Ncorners,1), ids; later, finalTime*ones(Ncorners,1), ids];
next = [2:Ncorners 1]';
first  = [corners, zeros(Ncorners,1)];
last   = [later, finalTime*ones(Ncorners,1)];
surfels = [first, first(next,:), last(next,:); first, last(next,:), last]; % two triangles per wall
end % Ends fcn_INTERNAL_makeObstacle

%% fcn_INTERNAL_checkErrors
function fcn_INTERNAL_checkErrors(cases)
% Each bad input must give the error of its row, with the input checks on. The
% settings are put back afterward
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
        errorIDs{end+1} = thisID; %#ok<AGROW>
        expectedIDs{end+1} = cases{ith_case,3}; %#ok<AGROW>
    end
end
setenv('MATLABFLAG_VGRAPH_FLAG_CHECK_INPUTS',oldCheckFlag);
setenv('MATLABFLAG_VGRAPH_FLAG_DO_DEBUG',oldDebugFlag);
assert(isequal(errorIDs, expectedIDs));
end % Ends fcn_INTERNAL_checkErrors
