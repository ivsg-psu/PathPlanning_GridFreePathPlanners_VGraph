
# PathPlanning_GridFreePathPlanners_VGraph

<!--
The following template is based on:
Best-README-Template
Search for this, and you will find!
>
<!-- PROJECT LOGO -->
<br />
<p align="center">
  <!-- <a href="https://github.com/ivsg-psu/FeatureExtraction_Association_PointToPointAssociation">
    <img src="images/logo.png" alt="Logo" width="80" height="80">
  </a> -->

  <h2 align="center"> PathPlanning_GridFreePathPlanners_VGraph
  </h2>

  <pre align="center">
    <img src=".\Images\PathPlanning_GridFreePathPlanners_VGraph.jpg" alt="main VGraph picture" width="960" height="540">
    <!--figcaption>Fig.1 - The typical progression of map generation.</figcaption -->
    <font size="-2">Photo by <a href="https://unsplash.com/@choys_?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Conny Schneider</a> on <a href="https://unsplash.com/photos/a-blue-background-with-lines-and-dots-xuTJZ7uD7PI?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a>
      </font>

  </pre>

  <p align="center">
    This repo contains the MATLAB functions to calculate the visibility graph of a map defined by a set of polytope vertices. The purpose of the Visibility Graph, or VGraph, code repo is to calculate the "visibility" of one point to another given a map containing polytopes. A "to" point is visible "from" another point if the line connecting the points does not pass through a polytope. The visibility graph is a core input for grid-free path planning.
    <br />
    <!-- a href="https://github.com/ivsg-psu/FeatureExtraction_Association_PointToPointAssociation"><strong>Explore the docs »</strong></a>
    <br />
    <br />
    <a href="#demos">View Demos</a>
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph/issues">Report Bug</a>
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph/issues">Request Feature</a>
  </p>
</p>

***

<!-- TABLE OF CONTENTS -->
<details open="open">
  <summary><h2 style="display: inline-block">Table of Contents</h2></summary>
  <ol>
    <li>
      <a href="#about-the-project">About the Project</a>
    </li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#installation">Installation</a></li>
      </ul>
    </li>
    <li><a href="#directories">Repo Structure</a>
      <ul>
        <li><a href="#directories">Top-Level Directories</li>
        <li><a href="#dependencies">Dependencies</li>
      </ul>
    </li>
    <li><a href="#functions">Functions</li>
      <ul>
        <li><a href="#basic-support-functions">Basic Support Functions</li>
        <ul>
          <li><a href="#fcn_vgraph_plotvgraph">fcn_VGraph_plotVGraph - Plotting utility for showing visibilty graph</li>
          <li><a href="#fcn_vgraph_polytopesgenerateallptstable">fcn_VGraph_polytopesGenerateAllPtsTable - turn polytope verticies, as well as user-defined startXY and finishXY, into an Nx5 table of pointsWithData of the form used by visibility calculations and path planners.</li>
          <li><a href="#fcn_vgraph_calculatepointsonlines">fcn_VGraph_calculatePointsOnLines - Checks if points are on polytope boundary lines, within a tolerance</li>
          <li><a href="#fcn_vgraph_convertpolytopetodedupedpoints">fcn_VGraph_convertPolytopetoDedupedPoints - associated duplicated points shared between polytopes to their respective polytopes</li>
          <li><a href="#fcn_vgraph_classifysharededges">fcn_VGraph_classifySharedEdges - Finds the graph's edges along sides that touching obstacles share, and takes out those that are not traversable</li>
          <li><a href="#fcn_vgraph_findedgeweights">fcn_VGraph_findEdgeWeights - Calculates the cost of each straight move, around the obstacles and through them </li>
          <li><a href="#fcn_vgraph_selfblockedpoints">fcn_VGraph_selfBlockedPoints - determines the points blocked by the obstacle containing testPointData </li>
          <li><a href="#fcn_vgraph_polytopepointsinpolytopes">fcn_VGraph_polytopePointsInPolytopes - checks if start or finish point(s) are within polytopes </li>
        </ul>
        <li><a href="#core-functions">Core Functions</li>
        <ul>
          <li><a href="#fcn_vgraph_clearandblockedpoints">fcn_VGraph_clearAndBlockedPoints - Calculates visibility from one point to many other points in a polytope map</li>
          <li><a href="#fcn_vgraph_clearandblockedpointsglobal">fcn_VGraph_clearAndBlockedPointsGlobal - Given a list of all start/end points within a map, calculates visibility matrix by calling fcn_VGraph_clearAndBlockedPoints repeatedly</li>
          <li><a href="#fcn_vgraph_addobstacle">fcn_VGraph_addObstacle - Calculates visibility graph update if an obstacle is added</li>
          <li><a href="#fcn_vgraph_removeobstacle">fcn_VGraph_removeObstacle  - Calculates visibility graph update if an obstacle is removed</li>
          <li><a href="#fcn_vgraph_generatedilationrobustnessmatrix">fcn_VGraph_generateDilationRobustnessMatrix  - Estimates edge clearances around each edge in a visibility matrix</li>
        </ul>
        <li><a href="#moving-obstacles">Moving Obstacles</li>
        <ul>
          <li><a href="#fcn_vgraph_3dgraphglobal">fcn_VGraph_3dGraphGlobal - Calculates the visibility graph of a map with moving obstacles, with time as the third dimension</li>
          <li><a href="#fcn_vgraph_3dgraphaddpoints">fcn_VGraph_3dGraphAddPoints - Adds points to such a graph without starting over</li>
          <li><a href="#fcn_vgraph_3dedgesthroughobstacles">fcn_VGraph_3dEdgesThroughObstacles - Finds the edges that go through an obstacle</li>
        </ul>
        <li><a href="#cost-functions">Cost Functions</li>
        <ul>
          <li><a href="#fcn_vgraph_costcalculate">fcn_VGraph_costCalculate - Calculates cost graph given the visibility graph, the point data, and optional user-specified cost criteria.
        </ul>
        <li><a href="#helper-functions">Helper Functions</li>
        <ul>
          <li><a href="#fcn_vgraph_helperfillpolytopesfrompointdata">fcn_VGraph_helperFillPolytopesFromPointData - helper function that fills in 2D polytpes given point data including XY position, polytope membership, etc..
        </ul>
      </ul>
    <li><a href="#usage">Usage</a></li>
     <ul>
     <li><a href="#general-usage">General Usage</li>
     <li><a href="#demos">Demos</li>
     <li><a href="#examples">Examples</li>
     </ul>
    <li><a href="#license">License</a></li>
    <li><a href="#major-release-versions">Release Notes</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

***

<!-- ABOUT THE PROJECT -->
## About The Project

<!--[![Product Name Screen Shot][product-screenshot]](https://example.com)-->

The purpose of the Visibility Graph repo is to calculate the visbility of one point to another and host functions that support this calculation.

* Inputs:
  * a map given by an array of polytopes that may be convex or non-convex
  * the start, end, and optional excursion points can also be specified
* Outputs
  * the visibility graph matrix, which represents the from (rows) and to (columns) with a value of 0 meaning not visible, 1 being visible

Units: the functions do geometry only, so a map may use any one unit of length (meters or kilometers, for example), as long as every point uses the same one. Costs and distances come out in that unit.

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

<!-- GETTING STARTED -->
## Getting Started

To get a local copy up and running follow these simple steps.

### Installation

1. Use MATLAB R2025b, the release this code is tested on. Other releases have not been tested. No MATLAB toolbox is needed by the functions of this library.

2. Clone the repo. The easiest way to do this is to use the GitHub desktop application. The direct git command is:

   ```sh
   git clone https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph
   ```

3. Run the main code in the root of the folder (script_demo_VGraph.m). It downloads the libraries listed in dependencies.json into a Utilities folder (.\Utilities), and updates the MATLAB path to include them. Each time it runs, it looks for newer releases of these libraries and installs them, so it needs an internet connection. Note: to force a fresh install, there is a "flag" section in the script that uses a 1==0 or 1==1 to deactivate or activate it.
4. Confirm it works! When the install is done, script_demo_VGraph opens a menu of <a href="#demos">demos</a>. If the code works, each demo plays without errors.

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

<!-- STRUCTURE OF THE REPO -->
### Directories

The following are the top level directories within the repository:
<ul>
 <li>/Documents folder: Descriptions of the functionality and usage of the various MATLAB functions and scripts in the repository.</li>
 <li>/Functions folder: All functions of this library, each with its test script. The subfolder TriangleRayIntersection holds a function by another author, with its own license.</li>
 <li>/DemoScripts folder: The demos that the menu of script_demo_VGraph opens, one script each.</li>
 <li>/Data folder: This is the location where example data is stored.</li>
 <li>/Images folder: The images of this README and of the files in /Documents.</li>
 <li>/Installer folder: The DebugTools function that installs the other libraries. It updates itself.</li>
 <li>/Utilities folder: Dependencies that are utilized but not implemented in this repository are placed here by script_demo_VGraph. Git ignores this folder.</li>
</ul>

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

### Dependencies

The list that the installer reads is in dependencies.json, at the root of this repo.

* [Errata_Tutorials_DebugTools](https://github.com/ivsg-psu/Errata_Tutorials_DebugTools) - The DebugTools repo is used for the automated installation of the other libraries, and by script_test_all_functions. The functions of this library do not call it. The repo can be found at: <https://github.com/ivsg-psu/Errata_Tutorials_DebugTools>

* [PathPlanning_MapTools_MapGenClassLibrary](https://github.com/ivsg-psu/PathPlanning_MapTools_MapGenClassLibrary) - The MapGenClass repo is used to create polytope-defined maps representing open space and keep-out areas. The repo can be found at: <https://github.com/ivsg-psu/PathPlanning_MapTools_MapGenClassLibrary>

* [FieldDataCollection_VisualizingFieldData_PlotRoad](https://github.com/ivsg-psu/FieldDataCollection_VisualizingFieldData_PlotRoad) - the PlotRoad library contains advanced plotting tools such as color layering. The repo can be found at: <https://github.com/ivsg-psu/FieldDataCollection_VisualizingFieldData_PlotRoad>

* [PathPlanning_GeomTools_GeomClassLibrary](https://github.com/ivsg-psu/PathPlanning_GeomTools_GeomClassLibrary) - the GeomClassLibrary is used by fcn_VGraph_generateDilationRobustnessMatrix. The repo can be found at: <https://github.com/ivsg-psu/PathPlanning_GeomTools_GeomClassLibrary>

Note that the main demo script uses an Installer function that automatically updates the codes for each dependency above to their respective latest versions. It also installs libraries that these need, such as PathClass for MapGenClass, and GPSClass for PlotRoad.

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

<!-- FUNCTION DEFINITIONS -->
## Functions

### Basic Support Functions

#### fcn_VGraph_plotVGraph

The function fcn_VGraph_plotVGraph plots a visibility graph given a generated vgraph and list of all points.
It allows user to specify the plot styleString and optional from/to indices
of the vertices to plot. It also includes an animation option to show the VGraph being generated.

 **FORMAT:**

```Matlab
% FORMAT:
%
% fcn_VGraph_plotVGraph(vGraph, pointsWithData,  styleString, (selectedFromToIndices), (saveFile), (figNum))
%
% INPUTS:
%
%    vGraph: the visibility graph as an nxn matrix where n is the number of points (nodes) in the map.
%    A 1 is in position i,j if point j is visible from point i.  0 otherwise.
%
%    pointsWithData: the nx5 list of all points in the space to be searched, with
%    the exception of the start and finish, with columns containing the
%    following information
%       x-coordinate
%       y-coordinate
%       point id number
%       obstacle id number (-1 if none)
%       is beginning/end of obstacle (1 if beginning, 2 if end, 0 if neither)
%    Usually, the last 2 points are the start and end points respectively,
%    and they have an obstacle ID number of -1. Start has an is-beginning
%    value of 1, the end has a value of 2.
%
%    styleString: string of format '-g' indicating the line style to be
%    used when plotting the visibility graph
%
% (OPTIONAL INPUTS)
%
%    selectedFromToIndices: default is [] (empty) which plots all to/from
%    combinations. If user enters a 1x1 integer, the integer is taken to be
%    the index number to plot the "from" index range. If entered as a 1x2
%    vector, the first value is the "from" index, the second value is the
%    "to" index.
%
%    saveFile: a string specifying the file where an animated GIF is saved.
%
%    figNum: a figure number to plot results. If set to -1, skips any
%    input checking or debugging, uses current figure for plotting, and
%    sets up code to maximize speed.
%
% OUTPUTS:
%
%    h_plot: a handle to the plot handle
  ```

<pre align="center">
  <img src=".\Images\fcn_VGraph_plotVGraph.png" alt="fcn_VGraph_plotVGraph picture" width="400" height="300">
  <img src=".\Images\fcn_VGraph_plotVGraph_selectedFrom.png" alt="fcn_VGraph_plotVGraph_selectedFrom picture" width="400" height="300">
  <img src=".\Images\fcn_VGraph_plotVGraph_selectedFromTo.png" alt="fcn_VGraph_plotVGraph_selectedFromTo picture" width="400" height="300">
  <img src=".\Images\fcn_VGraph_plotVGraph.gif" alt="fcn_VGraph_plotVGraph animation" width="400" height="300">
  <figcaption>Fig.1 - The function fcn_VGraph_plotVGraph plots the visibility graph (top), selected "from" portions of the visibility graph (second from top), selected to/from portions of the graph (second from bottom), or creation of animated gifs (bottom).</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_polytopesGenerateAllPtsTable

A short function to turn polytope verticies, as well as user-defined
start and finish vertices, into an Nx5 table of pointsWithData of the
form used by visibility calculations and path planners.

The intent in creating this pointsWithData list is to avoid repeatedly
looping through polytopes to check collisions. Note that visibility
calculations must distinguish between points that are on the same
polytope versus those that are not - for example, two points on the same
obstacle may be visible to each other if adjacent, but not if their
connectivity passes "through" the obstacle. This list of points, for each
point, includes also the the obstacle ID number (or number of the
polytope). As well, some calculations for polytopes must consider if the
point starts or ends a looping around the perimeter of the polytope. Such
points that start or end a "loop" must also be tagged accordingly. In
summary, the following information is needed: the point location (XY),
the unique numbering of the point (e.g. "point 8"), the numbering
associated with the polytope/obstacle to which the point belongs (e.g.
"obstacle 3", or in the case of "pure" points that have no associated
obstacle (start and end for example), "obstacle -1". And finally, each
point must be tagged whether the point starts (1) or ends (2) the
perimeter of the obstacle (or is a start or end point, respectively).

The function allows start/end points to be added or omitted. If the
user only gives polytopes, then the vertices of the polytopes are
returned in matrix form. If the user gives the start and/or finish
points, these points are appended to the polytope vertex list with index
N+1 and N+2 respectively (for start and finish) where N is the number of
vertices inside the polytope field.

 **FORMAT:**

```Matlab
% FORMAT:
% [pointsWithData, startPointData, finishPointData] = ...
%     fcn_VGraph_polytopesGenerateAllPtsTable( ...
%     polytopes, ....
%     (startXY), (finishXY), (figNum))
%
% INPUTS:
%
%     polytopes: the polytope struct array
%
%     (optional inputs)
%
%     startXY: the start point vector (x,y)
%
%     finishXY: the finish point vector (x,y)
%
%     figNum: a figure number to plot results. If set to -1, skips any
%     input checking or debugging, no figures will be generated, and sets
%     up code to maximize speed. As well, if given, this forces the
%     variable types to be displayed as output and as well makes the input
%     check process verbose
%
% OUTPUTS:
%
%     pointsWithData: p-by-5 matrix of all the possible origination points for
%     visibility calculations including the vertex points on each obstacle,
%     and if the user specifies, the start and/or end points. If the
%     start/end points are omitted, the value of p is the same as the
%     number of points within the polytope field, numPolytopeVertices.
%     Otherwise, p is 1 or 2 larger depending on whether start/end is
%     given.
%
%    The information in the 5 columns is as follows:
%         x-coordinate
%         y-coordinate
%         point id number
%         obstacle id number (-1 for start/end points)
%         beginning/ending indication (1 if the point is a beginning or
%         start point, 2 if ending point or finish point, and 0 otherwise)
%         Ex: [x y point_id obs_id beg_end]
%
%     startPointData: the start point vector as a 1x5 array with the same
%     information as pointsWithData. Returns empty if user does not
%     specify.
%
%     finishPointData: the finish point vector  as a 1x5 array with the same
%     information as pointsWithData. Returns empty if user does not
%     specify.
  ```

<pre align="center">
  <img src=".\Images\fcn_VGraph_polytopesGenerateAllPtsTable.png" alt="fcn_VGraph_polytopesGenerateAllPtsTable picture" width="400" height="300">
  <figcaption>Fig.1 - The function fcn_VGraph_polytopesGenerateAllPtsTable associates each vertex point with a unique numbered index, with an associated polytope, and with either a start or finish location on or off a polytope.</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_calculatePointsOnLines

fcn_VGraph_calculatePointsOnLines is a vectorized (fast) method to
determine whether the points are on lines between point set 1 and point
set 2. This is NOT an exact calculation (see the Path library for this)
but is useful because of its speed. The function allows a tolerance band
around the line, aligned with the axes, that determine if a point is on
or not on a given line segment.

 **FORMAT:**

```Matlab
% FORMAT:
%
%  flagIsOnLine = fcn_VGraph_calculatePointsOnLines(X1,Y1,X2,Y2,XI,YI,ACC)
%
% INPUTS:
%
% x1: x values for the polytope
%
% y1: y values for the polytope
%
% x2: x values from X1 with the first value moved to the end
%
% y2: y values from Y1 with the first value moved to the end
%
% xi: the x values for the points of interest
%
% yi: the y values for the points of interest
%
% tolerance: variable for determining how close to the line the point of
% interest must be to be considered "on" the line (tolerance accounts for
% calculation rounding)
%
% (optional inputs)
%
% figNum: a figure number to plot results. If set to -1, skips any
% input checking or debugging, no figures will be generated, and sets
% up code to maximize speed. As well, if given, this forces the
% variable types to be displayed as output and as well makes the input
% check process verbose
%
% OUTPUTS:
%
% flagIsOnLine: n-by-m vector of True(1) or False(0) values determining
% whether the nth point is on the mth line between the corresponding points
% in [X1 Y1] and [X2 Y2]
  ```

<pre align="center">
  <img src=".\Images\fcn_VGraph_calculatePointsOnLines.png" alt="fcn_VGraph_calculatePointsOnLines picture" width="400" height="300">
  <figcaption>The function fcn_VGraph_calculatePointsOnLines is an inexact but fast method to check if points are on a line, within a user-given tolerance.</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_convertPolytopetoDedupedPoints

this function takes in the table of all points, which in a fully tiled
field contains repeated points when a vertex belongs to multiple
polytopes, and returns a points data structure without duplicates, where
each point has an associated list of polytopes to which it belongs

 **FORMAT:**

```Matlab
% FORMAT:
%
% unique_deduped_points_struct = fcn_VGraph_convertPolytopetoDedupedPoints(pointsWithData, (figNum))
%
% INPUTS:
% pointsWithData: a-by-5 matrix of all map points, where a = number of map
% points. Note that a>=L.
% the columns in pointsWithData are as follows:
%
%   [x y point_id obs_id beg_end]
%
% see fcn_BoundedAStar_AStarBoundedSetupForTiledPolytopes for more
%
% OUTPUTS:
%
% unique_deduped_points_struct: an L-dimensional struct where L is the
% number of unique points in
%   the field with fields .x and .y for the x and y coordintes of the
%   point, respectively and .polys containing a list of all the polytope
%   ids this point is a vertex of
  ```

<pre align="center">
  <img src=".\Images\fcn_VGraph_convertPolytopetoDedupedPoints.png" alt="fcn_VGraph_convertPolytopetoDedupedPoints picture" width="400" height="300">
  <figcaption>The function fcn_VGraph_convertPolytopetoDedupedPoints finds the corners that touching obstacles share, and which obstacles they belong to.</figcaption>
</pre>

See the demo script_demo_VGraph_sharedCorners. Path planners can use the shared corners to decide whether to count such "joints" as passable or not passable.

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_classifySharedEdges

Where two obstacles touch along a side, the visibility graph has an edge along that shared side, between the obstacles. This function finds these edges, and classifies them as traversable or not: an edge that is not traversable is taken out of the graph. One answer can be given for the whole map, or one for each pair of obstacles.

Obstacles that meet at a corner only have no shared side: a path can still go from one side of that corner to the other. See the demo script_demo_VGraph_sharedCorners.

 **FORMAT:**

```Matlab
% FORMAT:
%
% [newVGraph, isSharedEdge] = fcn_VGraph_classifySharedEdges(...
%     vGraph, pointsWithData, polytopes, (isTraversable), (figNum))
%
% INPUTS:
%
%     vGraph: the visibility graph as an nxn matrix, where n is the number of
%       rows of pointsWithData
%
%     pointsWithData: the nx5 table of all points, as made by
%       fcn_VGraph_polytopesGenerateAllPtsTable
%
%     polytopes: the structure array of obstacles, with the fields xv and yv.
%       Obstacles may touch, but must not overlap
%
%     (optional inputs)
%
%     isTraversable: which shared edges can be used. Either 0: none (the
%       default); 1: all; or a pxp matrix, where p is the number of
%       obstacles: a 1 in position i,j and in position j,i lets the edges
%       between obstacles i and j be used, a 0 does not
%
%     figNum: a figure number to plot results. If set to -1, skips any input
%       checking or debugging, no figures will be generated, and sets up code
%       to maximize speed.
%
% OUTPUTS:
%
%     newVGraph: the visibility graph, with 0 for the shared edges that are
%       not traversable
%
%     isSharedEdge: an nxn matrix, true for each edge of vGraph that runs
%       along a shared side, or along a part of one, traversable or not
  ```

<pre align="center">
  <img src=".\Images\fcn_VGraph_classifySharedEdges.png" alt="fcn_VGraph_classifySharedEdges picture" width="400" height="300">
  <figcaption>The function fcn_VGraph_classifySharedEdges, with a path allowed between obstacles 1 and 2 (green), and not between obstacles 1 and 3 (red).</figcaption>
</pre>

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_findEdgeWeights

Finds the cost of every straight move between two points of the map, both around the obstacles and through them, so that a path planner can cut through an obstacle, from corner to corner, where that costs less than going around.

* A line in free space, or along the side of an obstacle, costs its length.
* A line through one obstacle, from corner to corner, costs (1 + cost) times its length, where cost is the obstacle's own field.
* Any other line has no edge: its cost is Inf.

See the demo script_demo_VGraph_throughOrAround. If no obstacle may be entered, use fcn_VGraph_costCalculate instead.

 **FORMAT:**

```Matlab
% FORMAT:
% [cGraph, vGraph] = fcn_VGraph_findEdgeWeights...
% (polytopes, pointsWithData, gapSize, (figNum))
%
% INPUTS:
%
%   polytopes: a structure array of obstacles, with the fields vertices, xv,
%       yv and cost, as made by the MapGen library. Obstacles may have
%       notches
%
%   pointsWithData: the table of all points that can be in the route, with or
%       without the start and the finish, as made by
%       fcn_VGraph_polytopesGenerateAllPtsTable
%
%   gapSize: size of gaps between polytopes. It does not change the result.
%       It is kept so that older calls still work
%
%   (optional inputs)
%
%   figNum: a figure number to plot results. If set to -1, skips any
%   input checking or debugging, no figures will be generated, and sets
%   up code to maximize speed.
%
% OUTPUTS:
%
%    cGraph: the cost graph, an nxn matrix, where n is the number of rows of
%      pointsWithData. The value of element i-j is the cost of moving in a
%      straight line from i to j, and Inf if there is no such move
%
%    vGraph: the visibility graph of the same points. A line through an
%      obstacle is 0 here, and has a cost in cGraph
  ```

<pre align="center">
<img src=".\Images\fcn_VGraph_findEdgeWeights.png" alt="fcn_VGraph_findEdgeWeights picture" width="400" height="300">
<figcaption>The function fcn_VGraph_findEdgeWeights gives free lines (green) their length as cost, and lines through an obstacle (orange) a higher cost, written on the line.</figcaption>
</pre>

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_selfBlockedPoints

determines the points blocked by the obstacle containing testPointData

 **FORMAT:**

```Matlab
% FORMAT:
%
% [currentObstacleID, selfBlockedCost, pointsWithDataBlockedBySelf] = ...
% fcn_VGraph_selfBlockedPoints(polytopes, testPointData, pointsWithData, (isConcave), (figNum))
%
% INPUTS:
%
%   polytopes: a 1-by-n seven field structure of shrunken polytopes,
%       where n <= number of polytopes with fields:
%           vertices: a m+1-by-2 matrix of xy points with row1 = rowm+1, where m is
%           the number of the individual polytope vertices
%           xv: a 1-by-m vector of vertice x-coordinates
%           yv: a 1-by-m vector of vertice y-coordinates
%           distances: a 1-by-m vector of perimeter distances from one point to the
%           next point, distances(i) = distance from vertices(i) to vertices(i+1)
%           mean: centroid xy coordinate of the polytope
%           area: area of the polytope
%   
%   testPointData: the 1x5 array representing the current point, expected to be a vertex of a polytope
% 
%   pointsWithData: p-by-5 matrix of all the points except start and finish
%
%   (optional inputs)
%
%   isConcave: set a 1 for an obstacle with a notch: corners seen across the
%       notch are then not blocked. To give it, give figNum after it too. A
%       call with figNum right after the required inputs still works.
%       Any value but 0, 1 or empty stops with an error, also when
%       figNum is -1: it is probably a figNum given one position too early
%
%   figNum: a figure number to plot results. If set to -1, skips any
%       input checking or debugging, no figures will be generated, and sets
%       up code to maximize speed. As well, if given, this forces the
%       variable types to be displayed as output and as well makes the input
%       check process verbose
%
% OUTPUTS:
%
%   currentObstacleID: obstacle ID of the polytope that testPointData is a vertex of
%
%   selfBlockedCost: polytope traversal scaling of the polytope the testPointData is a vertex of
% 
%   pointsWithDataBlockedBySelf: the other vertices on the polytope that testPointData is a vertex of
%       that cannot be seen from testPointData (i.e. neither neighboring vertex which would be visible
%       by looking down the side of a convex polytope)
  ```

<pre align="center">
<img src=".\Images\fcn_VGraph_selfBlockedPoints.png" alt="fcn_VGraph_selfBlockedPoints picture" width="400" height="300">
<figcaption>The function fcn_VGraph_selfBlockedPoints identifies points on a polytope containing a test vertex that are not visible from that vertex.</figcaption>
<!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_polytopePointsInPolytopes

checks if start or finish point(s) are within polytopes

 **FORMAT:**

```Matlab
% FORMAT:
%   
%   [flagsAtLeastOnePointIsInPoly, startPolys, finishPolys] = ...
%   fcn_VGraph_polytopePointsInPolytopes(...
%      startXY, finishXY, polytopes, ...
%      (flagThrowError), (flagEdgeCheck), (figNum))
%   
% INPUTS:
%   
%   startXY: [Nx2] vector of x and y coordinates of starting points 
%   
%   finishXY: [Nx2] vector of x and y coordinates of ending points
%   
%   polytopes: a 1-by-n seven field structure of combined polytopes, where 
%     p = number of polytopes, with fields:
%         vertices: a m+1-by-2 matrix of xy points with row1 = rowm+1, where m is
%         the number of the individual polytope vertices
%         xv: a 1-by-m vector of vertice x-coordinates
%         yv: a 1-by-m vector of vertice y-coordinates
%         distances: a 1-by-m vector of perimeter distances from one point to the
%         next point, distances(i) = distance from vertices(i) to vertices(i+1)
%         mean: average xy coordinate of the polytope
%         area: area of the polytope
%         max_radius: distance from the mean to the furthest vertex
%
% (OPTIONAL INPUTS)
%   
%   flagThrowError: flag determining whether an error should be thrown (1) for
%   points inside any polytope or no error and value assigned to ERR (0) 
%   
%   flagEdgeCheck: a flag that determines whether the polytope edges should be
%   checked for points. If set to 1, a point on the edge is considered
%   inside the polytope. Otherwise, a point on the edge is outside the
%   polytope.
%   
%   figNum: a figure number to plot results. If set to -1, skips any
%   input checking or debugging, no figures will be generated, and sets
%   up code to maximize speed. As well, if given, this forces the
%   variable types to be displayed as output and as well makes the input
%   check process verbose
%
% OUTPUTS:
%   
%   flagsAtLeastOnePointIsInPoly: [Nx1] logical vector containing, for each
%   ith start/end pair, a value of 0 if neither startXY or finishXY is in/on
%   any polytopes, 1 otherwise 
%
%   startPolys: [Nx1] vector of indicies of first polytope startXY is on.
%   Returns NaN if none.
%   
%   finishPolys: [Nx1] vector of indicies of first polytope finishXY is on.
%   Returns NaN if none.
%
%   flagsStartIsInPoly: [Nx1] vector of true if startXY is in a polytope
%
%   flagsFinishIsInPoly: [Nx1] vector of true if finishXY is in a polytope
  ```

<pre align="center">
<img src=".\Images\fcn_VGraph_polytopePointsInPolytopes.png" alt="fcn_VGraph_polytopePointsInPolytopes picture" width="400" height="300">
<figcaption>The function fcn_VGraph_polytopePointsInPolytopes identifies whether start/finish points are within polytopes.</figcaption>
<!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

### Core Functions

#### fcn_VGraph_clearAndBlockedPoints

The function fcn_VGraph_clearAndBlockedPoints is the core function for this repo finds the visbility from one point to many other points in a polytope map.

<pre align="center">
  <img src=".\Images\fcn_VGraph_clearAndBlockedPoints.png" alt="fcn_VGraph_clearAndBlockedPoints picture" width="400" height="300">
  <figcaption>Fig.4 - The function fcn_VGraph_clearAndBlockedPoints is the core function in the repo, and finds visibility from one point to many other points.</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

 **FORMAT:**

```Matlab
% FORMAT: 
% [clear_pts,blocked_pts,D,di,dj,num_int,xiP,yiP,xiQ,yiQ,xjP,yjP,xjQ,yjQ] = ...
% fcn_VGraph_clearAndBlockedPoints(polytopes, start, finish, (isConcave), (figNum))
%
% INPUTS:
%
%   polytopes: a 1-by-p seven field structure of polytopes, where
%   p = number of polytopes, with fields:
%       vertices: a v+1-by-2 matrix of xy points with row1 = rowv+1, where v is
%           the number of the individual polytope vertices
%       xv: a 1-by-v vector of vertice x-coordinates
%       yv: a 1-by-v vector of vertice y-coordinates
%       distances: a 1-by-v vector of perimeter distances from one point to the
%           next point, distances(i) = distance from vertices(i) to vertices(i+1)
%       mean: average xy coordinate of the polytope
%       area: area of the polytope
%       max_radius: distance from the mean to the furthest vertex
%
%   start: a 1-by-5 vector of starting point information, including:
%       x-coordinate
%       y-coordinate
%       point id number
%       obstacle id number
%       beginning/ending indication (1 if the point is a beginning or ending
%           point and 0 otherwise)
%       Ex: [x y point_id obs_id beg_end]
%
%   finish:  a m-by-5 vector of ending points information, including the
%   same information as START
%
%   (optional inputs)
%
%   isConcave: set a 1 to allow for concave (i.e. non-convex) obstacles. If
%       this is left blank or set to 0, the function defaults to the
%       convex behavior which is more conservative (i.e. setting the flag
%       wrong incorrectly may result in suboptimal paths but not
%       collisions). For what this flag does, see the demo
%       script_demo_VGraph_concaveObstacle
%       Any value but 0, 1 or empty stops with an error, also when
%       figNum is -1: it is probably a figNum given one position too early
%
%   figNum: a figure number to plot results. If set to -1, skips any
%       input checking or debugging, no figures will be generated, and sets
%       up code to maximize speed. As well, if given, this forces the
%       variable types to be displayed as output and as well makes the input
%       check process verbose
%
% OUTPUTS:
%   
%   clear_pts: finish points that are not blocked by any obstacle with the
%   same information as FINISH
%
%   blocked_pts: finish points that are not blocked by any obstacle with the
%   same information as FINISH
%
%   D: m-by-n intersection array, where m = number of finish points
%       and n = number of polytope edges, where 1 indicates that an
%       intersection occures between the START and FINISH point on the
%       corresponding polytope edge and 0 indicates no intersection
%
%   di: m-by-n intersection array, where each value gives the percentage of
%   how far along the path from START to FINISH the intersection occurs
%
%   dj: m-by-n intersection array, where each value gives the percentage of
%   how far along the polytope edge the intersection occurs
%
%   num_int: m-by-1 vector of the number of intersections between the START
%   and each point in FINISH
%
%   xiP: m-by-1 vector of the x-coordinates of the starting point of
%   potential paths
%
%   yiP: m-by-1 vector of the y-coordinates of the starting point of
%   potential paths
%
%   xiQ: m-by-1 vector of the x-coordinates of the finishing points of
%   potential paths
%
%   yiQ: m-by-1 vector of the y-coordinates of the finishing points of
%   potential paths
%
%   xjP: 1-by-n vector of the x-coordinates of the starting point of the
%   polytope edge
%
%   yjP: 1-by-n vector of the y-coordinates of the starting point of the
%   polytope edge
%
%   xjQ: 1-by-n vector of the x-coordinates of the finishing point of the
%   polytope edge
%
%   yjQ:  1-by-n vector of the y-coordinates of the finishing point of the
%   polytope edge
```

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_clearAndBlockedPointsGlobal

The function fcn_VGraph_clearAndBlockedPointsGlobal calls, over all points (global), the function
fcn_VGraph_clearAndBlockedPoints. That subfunction returns an
intersection matrix for a single start point, showing what was
intersected between that start point and numerous possible end points.
This "global" function wraps that function to call it on every possible
start and end combination to provide global visibility truth tables
rather than local intersection truth tables.

<pre align="center">
  <img src=".\Images\fcn_VGraph_clearAndBlockedPointsGlobal.png" alt="fcn_VGraph_clearAndBlockedPointsGlobal picture" width="400" height="300">
  <figcaption>Fig.4 - The function fcn_VGraph_clearAndBlockedPointsGlobal finds the visibility matrix of a map.</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

<pre align="center">
  <img src=".\Images\fcn_VGraph_clearAndBlockedPointsGlobal_vGraphAnimation.gif" alt="fcn_VGraph_clearAndBlockedPointsGlobal animation" width="400" height="300">
  <figcaption>Fig.4 - The function fcn_VGraph_clearAndBlockedPointsGlobal, animated.</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

 **FORMAT:**

```Matlab
% FORMAT:
% [visibilityMatrix, visibilityDetailsEachFromPoint] = ...
% fcn_VGraph_clearAndBlockedPointsGlobal(polytopes, starts, finishes, (isConcave), (figNum))
%
% INPUTS:
%
%     polytopes: a 1-by-p seven field structure of polytopes, where
%       p = number of polytopes, with fields:
%       vertices: a v+1-by-2 matrix of xy points with row1 = rowv+1, where v is
%           the number of the individual polytope vertices
%       xv: a 1-by-v vector of vertice x-coordinates
%       yv: a 1-by-v vector of vertice y-coordinates
%       distances: a 1-by-v vector of perimeter distances from one point to the
%           next point, distances(i) = distance from vertices(i) to vertices(i+1)
%       mean: average xy coordinate of the polytope
%       area: area of the polytope
%       max_radius: distance from the mean to the furthest vertex
%
%     starts: p-by-5 matrix of all the possible start points
%       the information in the 5 columns is as follows:
%         x-coordinate
%         y-coordinate
%         point id numberf
%         obstacle id number
%         beginning/ending indication (1 if the point is a beginning or ending
%         point and 0 otherwise)
%         Ex: [x y point_id obs_id beg_end]
%
%      finishes: p-by-5 matrix of all the possible finish points
%       the information in the 5 columns is as follows:
%         x-coordinate
%         y-coordinate
%         point id numberf
%         obstacle id number
%         beginning/ending indication (1 if the point is a beginning or ending
%         point and 0 otherwise)
%         Ex: [x y point_id obs_id beg_end]
%
%     (optional inputs)
%
%      isConcave: set a 1 to allow for concave (i.e. non-convex) obstacles.  If this is left
%         blank or set to 0, the function defaults to the convex behavior
%         which is more conservative (i.e. setting the flag wrong incorrectly may result in
%         suboptimal paths but not collisions). For what this flag does, see the demo
%         script_demo_VGraph_concaveObstacle
%         Any value but 0, 1 or empty stops with an error, also when
%         figNum is -1: it is probably a figNum given one position too early
%
%      figNum: a figure number to plot results. If set to -1, skips any
%         input checking or debugging, no figures will be generated, and sets
%         up code to maximize speed. As well, if given, this forces the
%         variable types to be displayed as output and as well makes the input
%         check process verbose
%
% OUTPUTS:
%
%     visibilityMatrix: nxn matrix, where n is the number of points in all_pts
%       a 1 in column i and row j indicates that all_pts(i,:) is visible from
%       all_pts(j,:).  This matrix is therefore symmetric
%
%     visibilityDetailsEachFromPoint: an array of structures containing
%     visibilty information for each "from" point. The structure passes out
%     all output arguments for the function
%     fcn_VGraph_clearAndBlockedPoints per each "from" point call.
```

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_addObstacle

Recalculates the visibility graph after adding a polytope without
recalculating the entire visibility graph.  Only the lines that the new
obstacle could block, and the lines to and from its corners, are checked.
This function also recalculates the
pointsWithData, startPointData, finishPointData, and polytopes data
structures as these are also affected by the addition of an obstacle.
See the demo script_demo_VGraph_addObstacle for what changes in the graph.

<pre align="center">
  <img src=".\Images\fcn_VGraph_addObstacle.png" alt="fcn_VGraph_addObstacle picture" width="400" height="300">
  <figcaption>Fig.4 - The function fcn_VGraph_addObstacle finds the visibility matrix after an obstacle has been added.</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

 **FORMAT:**

```Matlab
% FORMAT:
%     [newVisibilityMatrix, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
%     fcn_VGraph_addObstacle(...
%     visibilityMatrix, pointsWithData, startPointData, finishPointData, polytopes, polytopeToAdd, (isConcave), (figNum))
%
% INPUTS:
%
%     visibilityMatrix - nxn matrix, where n is the number of points in pointsWithData
%       a 1 in column i and row j indicates that pointsWithData(i,:) is visible from
%       pointsWithData(j,:).  This matrix is therefore symmetric
%
%     pointsWithData: p-by-5 matrix of all the possible start points
%       the information in the 5 columns is as follows:
%         x-coordinate
%         y-coordinate
%         point id number
%         obstacle id number
%         beginning/ending indication (1 if the point is a beginning or ending
%         point and 0 otherwise)
%         Ex: [x y point_id obs_id beg_end]
%
%     startPointData: 1-by-5 vector with the same info as route for the starting point
%     
%     finishPointData: same as startPointData for the finish point
%     
%     polytopes - the polytope struct array prior to modification EXCLUDING the polytope for additionk
%     
%     polytopeToAdd - struct of the polytope to add
%
%     (optional inputs)
%
%     isConcave: set a 1 if the graph was made with isConcave = 1, for
%         obstacles with a notch. To give it, give figNum after it too. A
%         call with figNum right after the required inputs still works.
%         Any value but 0, 1 or empty stops with an error, also when
%         figNum is -1: it is probably a figNum given one position too early
%
%     figNum: a figure number to plot results. If set to -1, skips any
%         input checking or debugging, no figures will be generated, and sets
%         up code to maximize speed. As well, if given, this forces the
%         variable types to be displayed as output and as well makes the input
%         check process verbose
%
% OUTPUTS:
%
%     newVisibilityMatrix: same as the visiblity_matrix input but modified so that the added
%         polytope now affects the visibility.  Note this may have more points than
%         the input matrix as points on the added polytope are now considered as nodes.
%
%     newPointsWithData: same as the pointsWithData input but with points on the added polytope.
%         May be reindexed.
%     
%     newStartPointData: same as startPointData input but reindexed to account for added points
%     
%     newFinishPointData: same as finishPointData input but reindexed to account for added points
%     
%     newPolytopes:  the polytope struct array after modification now including
%         the polytope for addition
```

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_removeObstacle

  Recalculates the visibility graph after deleting a polytope without
  recalculating the entire visibility graph.  Only the lines that the removed
  obstacle could have blocked are checked. This function also recalculates the
  pointsWithData, startPointData, finishPointData, and polytopes data
  structures as these are also affected by the removal of an obstacle.

  See the demo script_demo_VGraph_removeObstacle for what changes in the graph.

<pre align="center">
  <img src=".\Images\fcn_VGraph_removeObstacle.png" alt="fcn_VGraph_removeObstacle picture" width="400" height="300">
  <figcaption>Fig.4 - The function fcn_VGraph_removeObstacle finds the visibility matrix after an obstacle has been removed.</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

 **FORMAT:**

```Matlab
% FORMAT:
%
% [newVisibilityMatrix, newPointsWithData, newStartPointData, newFinishPointData, newPolytopes] = ...
%     fcn_VGraph_removeObstacle(...
%     visibilityMatrix, pointsWithData, startPointData, finishPointData, polytopes, indexOfPolytopeForRemoval, (isConcave), (figNum))
%
% INPUTS:
%
%     visibilityMatrix: nxn matrix, where n is the number of points in pointsWithData
%       a 1 in column i and row j indicates that pointsWithData(i,:) is visible from
%       pointsWithData(j,:).  This matrix is therefore symmetric
%     
%     pointsWithData: p-by-5 matrix of all the polytope points
%       the information in the 5 columns is as follows:
%         x-coordinate
%         y-coordinate
%         point id number
%         obstacle id number
%         beginning/ending indication (1 if the point is a beginning or ending
%         point and 0 otherwise)
%         Ex: [x y point_id obs_id beg_end]
%     
%     startPointData: 1-by-5 vector with the same info as route for the starting point
%     
%     finishPointData: same as startPointData for the finishPointData point
%
%     polytopes: the polytope struct array prior to modification INCLUDING the polytope for removal
%     
%     indexOfPolytopeForRemoval: the index of the polytope to be removed in the polytopes struct array
%
%     (optional inputs)
%
%     isConcave: set a 1 if the graph was made with isConcave = 1, for
%         obstacles with a notch. To give it, give figNum after it too. A
%         call with figNum right after the required inputs still works.
%         Any value but 0, 1 or empty stops with an error, also when
%         figNum is -1: it is probably a figNum given one position too early
%
%     figNum: a figure number to plot results. If set to -1, skips any
%         input checking or debugging, no figures will be generated, and sets
%         up code to maximize speed. As well, if given, this forces the
%         variable types to be displayed as output and as well makes the input
%         check process verbose
%
% OUTPUTS:
%     newVisibilityMatrix: same as the visiblity_matrix input but modified so that the removed
%         removed polytope no longer affects the visibility.  Note this may have fewer points than
%         the input matrix as points on the removed polytope are deleted.
%
%     newPointsWithData: same as the pointsWithData input but with points on the removed polytope deleted.
%         May be reindexed
%
%     newStartPointData: same as startPointData input but reindexed to account for removed points
%     
%     newFinishPointData: same as finishPointData input but reindexed to account for removed points
%     
%     newPolytopes:  the polytope struct array after modification no longer including
%         the polytope for removal
```

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_generateDilationRobustnessMatrix

This function operates on a visibility graph formed from a polytope map
to estimate the distance, for each vgraph edge, that the polytopes would
have to be dilated to block that edge. This is similar to corridor width
except (1) it is only an estimate, the actual corridor around the vgraph
edge is not measured/calculated and (2) the distance is measured to each
side independently meaning it is more accurate to think of it as the
lateral distance from the vgraph edge to the nearest polytope, rather
than thinking of it as the width of the corridors between polytopes.  For
a better approximate of corridor width please see the medial axis graph
structure. See the demo script_demo_VGraph_roomToGrow for what the numbers mean.

<pre align="center">
  <img src=".\Images\fcn_VGraph_generateDilationRobustnessMatrix.png" alt="fcn_VGraph_generateDilationRobustnessMatrix picture" width="400" height="300">
  <figcaption>The function fcn_VGraph_generateDilationRobustnessMatrix estimates edge clearances around each edge in a visibility matrix.</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

 **FORMAT:**

```Matlab
% FORMAT:
%
%      dilation_robustness_matrix = ...
%      fcn_VGraph_generateDilationRobustnessMatrix(...
%      all_pts, start, finish, vgraph, mode, polytopes,...
%      (plottingOptions), (figNum))
%
% INPUTS:
%
%     start: the start point vector
%         Format:
%         2D: (x,y,point_id, -1, 1)
%         3D: (x,y,z,point_id, -1, 1)
%
%     finish: the finish point matrix of all valid finishes where each row is a single finish point
%       vector.
%         Format:
%         2D: (x,y,point_id, -1, 1)
%         3D: (x,y,z,point_id, -1, 1)
%
%     all_pts: the point matrix of all point that can be in the route, except the start and finish where
%         each row is a single point vector.
%         Format:
%         2D: (x,y,point_id, poly_id, 1 if point is start/end on poly, 0 otherwise)
%         3D: (x,y,z,point_id, poly_id, 1 if point is start/end on poly, 0 otherwise)
%
%     vgraph: the visibility graph as an nxn matrix where n is the number of points (nodes) in the map.
%         A 1 is in position i,j if point j is visible from point i.  0 otherwise.
%
%     mode: a string for what dimension the inputs are in. The mode argument must be a string with
%       one of the following values:
%         - "3D" - this implies xyz or xyt space
%         - "2D" - this implies xy spatial only dimensions only
%
%     polytopes: polytope struct array
%        polytopes: an array of structures containing polytope information.
%
%      (OPTIONAL INPUTS)
%
%      plottingOptions: allows user to set plotting options particular to
%      this function. These include:
%          plottingOptions.axis
%          plottingOptions.selectedFromToToPlot: the [from to] edge to plot
%          plottingOptions.maxScalingValue: the normalization value
%
%      figNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      dilation_robustness_matrix - nxnx2 matrix where n is the number of
%      points (nodes) in the map. The value of element i,j,k is the
%      estimated coridor width surrounding the line segment from point i to
%      point j.  The third index, k, is 1 if the free space is measured to
%      the left hand side when facing the j from i, or k = 2 if measured to
%      the right hand side .
```

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

### Moving Obstacles

These functions make a visibility graph for a map whose obstacles move. Time is the third dimension: a moving obstacle is then a solid that stands still, and a trip at a steady speed is a straight line. See the demo script_demo_VGraph_movingObstacle. It also shows how one search of the graph finds the best time to arrive, with a virtual goal point.

They do not use the points table or the polytopes of the functions above. Each point is a row [x y t]. The obstacles are given twice: as the triangles of their walls (allSurfels), and by their corners over time (timeSpacePolytopes).

#### fcn_VGraph_3dGraphGlobal

Makes the visibility graph of all points. One point is visible from another if the straight line between them goes through no obstacle, does not go back in time, and is slower than the speed limit. Without a speed limit, the third dimension can be anything, such as height.

<pre align="center">
  <img src=".\Images\fcn_VGraph_3dGraphGlobal.png" alt="fcn_VGraph_3dGraphGlobal picture" width="400" height="300">
  <figcaption>The function fcn_VGraph_3dGraphGlobal finds the visibility graph around a box that moves. Time goes upward.</figcaption>
</pre>

 **FORMAT:**

```Matlab
% FORMAT:
%
%    vGraph = fcn_VGraph_3dGraphGlobal(...
%        verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, ...
%        (FigNum=figNum))
%
% INPUTS:
%
%    verts: Vx3 matrix, the corners of all obstacles (x,y,t), at each time that
%       a path may use them. Empty if there is no obstacle
%
%    start: the start points (x,y,t), one per row, often only one. Can be empty
%
%    finish: the finish points (x,y,t), one per row. A finish that can be
%       reached at several times has one row for each. Can be empty
%
%    allSurfels: Mx9 matrix, the triangles ("surfels") of all obstacle
%       surfaces, one per row: x1 y1 t1 x2 y2 t2 x3 y3 t3. Give every wall.
%       Floors and ceilings may be left out. Empty if there is no obstacle
%
%    speedLimit: the speed limit, in the units of the map: distance in x and y
%       divided by t. A line that needs this speed or more is not in the graph.
%       Inf means any speed, but only forward in time. Empty ([]) means no
%       limit at all, also not on the direction
%
%    timeSpacePolytopes: a structure array of the obstacles, with the field
%       vertices, one row per corner and time: x, y, t, corner number. The
%       corners are numbered in order around the obstacle, and each corner is
%       listed once at every time of its obstacle. Cannot be empty if
%       allSurfels has obstacles
%
%    (optional inputs, Name=Value)
%
%    FigNum: a figure number to plot the obstacles and the graph. If empty
%       (default), no figure. If -1, no figure and no input checks, for speed
%
% OUTPUTS:
%
%    vGraph: the visibility graph, an NxN matrix, where N is the number of all
%       points: first verts, then start, then finish. A 1 is in position i,j if
%       point j is visible from point i, 0 otherwise
```

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_3dGraphAddPoints

Adds points to a graph made by fcn_VGraph_3dGraphGlobal. Only the edges to and from the new points are checked. The result is the same as starting over with all points.

<pre align="center">
  <img src=".\Images\fcn_VGraph_3dGraphAddPoints.png" alt="fcn_VGraph_3dGraphAddPoints picture" width="400" height="300">
  <figcaption>The function fcn_VGraph_3dGraphAddPoints adds two points to the graph (black), with their edges (orange).</figcaption>
</pre>

 **FORMAT:**

```Matlab
% FORMAT:
%
%    newVGraph = fcn_VGraph_3dGraphAddPoints(...
%        verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes, ...
%        newPoints, oldVGraph, (FigNum=figNum))
%
% INPUTS:
%
%    verts, start, finish, allSurfels, speedLimit, timeSpacePolytopes: the six
%       inputs that fcn_VGraph_3dGraphGlobal made the graph from, in the same
%       order
%
%    newPoints: the points to add (x,y,t), one per row
%
%    oldVGraph: the visibility graph so far, an NxN matrix, where N is the
%       number of points in verts, start and finish together
%
%    (optional inputs, Name=Value)
%
%    FigNum: a figure number to plot the graph before and after. If empty
%       (default), no figure. If -1, no figure and no input checks, for speed
%
% OUTPUTS:
%
%    newVGraph: the visibility graph with the new points, whose rows and
%       columns come last, in the order of newPoints
```

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

#### fcn_VGraph_3dEdgesThroughObstacles

Finds the edges that have a part inside an obstacle. The two functions above use it. Touching an obstacle at a corner, or along a wall, is allowed.

<pre align="center">
  <img src=".\Images\fcn_VGraph_3dEdgesThroughObstacles.png" alt="fcn_VGraph_3dEdgesThroughObstacles picture" width="400" height="300">
  <figcaption>The function fcn_VGraph_3dEdgesThroughObstacles tells free edges (green) from those that go through an obstacle (red).</figcaption>
</pre>

 **FORMAT:**

```Matlab
% FORMAT:
%
%    isThrough = fcn_VGraph_3dEdgesThroughObstacles(...
%        edgeStarts, edgeEnds, allSurfels, timeSpacePolytopes, ...
%        (MeetOnlyAt=allowedPoints), (FigNum=figNum))
%
% INPUTS:
%
%    edgeStarts: Nx3 matrix, the start (x,y,t) of each edge
%
%    edgeEnds: Nx3 matrix, the end (x,y,t) of each edge
%
%    allSurfels, timeSpacePolytopes: the obstacles, as for
%       fcn_VGraph_3dGraphGlobal
%
%    (optional inputs, Name=Value)
%
%    MeetOnlyAt: Px3 matrix of points (x,y,t). If given, an edge that meets a
%       surface anywhere but at one of these points counts as through as well
%
%    FigNum: a figure number to plot the edges: green is free, red goes
%       through. If empty (default), no figure. If -1, no figure and no input
%       checks, for speed
%
% OUTPUTS:
%
%    isThrough: Nx1 logical, true for each edge with a part inside an obstacle
```

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

### Cost Functions

#### fcn_VGraph_costCalculate

The function fcn_VGraph_costCalculate calculates a cost graph given the visibility graph, the point data, and optional user-specified cost criteria. See the demos script_demo_VGraph_edgeCosts and script_demo_VGraph_lookAhead.

<pre align="center">
  <img src=".\Images\fcn_VGraph_costCalculate.png" alt="fcn_VGraph_costCalculate picture" width="400" height="300">
  <figcaption>The function fcn_VGraph_costCalculate calculates a cost graph.</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

 **FORMAT:**

```Matlab
% FORMAT:
%
%     cGraph = ...
%         fcn_VGraph_costCalculate(...
%         vGraph, pointsWithData, ...
%         (modeString), (figNum));
%
% INPUTS:
%
%     vGraph: the visibility graph as an nxn matrix where n is the number of
%     points (nodes) in the map. A 1 is in position i,j if point j is
%     visible from point i.  0 otherwise. The vGraph indicates which points
%     are visible from (rows) to (columns) each other.
%
%     pointsWithData: n-by-5 matrix of all the possible to/from points for
%     visibility calculations including the vertex points on each obstacle,
%     and if the user specifies, the start and/or end points. If the
%     start/end points are omitted, the value of p is the same as the
%     number of points within the polytope field, numPolytopeVertices.
%     Otherwise, p is 1 or 2 larger depending on whether start/end is
%     given. The information in the 5 columns is as follows:
%         x-coordinate
%         y-coordinate
%         point id number
%         obstacle id number (-1 for start/end points)
%         beginning/ending indication (1 if the point is a beginning or
%         start point, 2 if ending point or finish point, and 0 otherwise)
%         Ex: [x y point_id obs_id beg_end]
%
%      (OPTIONAL INPUTS)
%
%      modeString: a string allowing user to specify the cost criterion.
%      Allowable values include:
%
%          'distance from finish' (the default): the straight-line distance
%          from the "to" point of the edge to the finish. This is typically
%          the heuristic cost for A-star, greedy, and similar planners.
%
%          'movement distance': the distance between the from and to point
%          on each edge is the cost of the edge. This is the cost according
%          to classic path planners.
%
%          'movement plus distance from finish': the sum of the two above.
%          It is a lower bound on the length of the whole way to the finish by
%          this edge: obstacles can make the way longer, never shorter.
%
%          'movement plus route to finish': the length of the edge, plus the
%          length of the shortest route along the graph from its "to" point
%          to the finish. A greedy planner that uses it finds the shortest
%          path, as Dijkstra's algorithm does. Inf if no route leads from
%          the "to" point to the finish.
%
%          The finish is the last row of pointsWithData.
% 
%      figNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      cGraph: the cost graph. This is the same size as the visibility
%      graph, but instead of 1 values indicating visibility, a cost value
%      is given for each element. For static maps, the visibility graph
%      will not change, but costs may change depending on user-defined
%      cost criteria.
```

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

### Helper Functions

#### fcn_VGraph_helperFillPolytopesFromPointData

The function fcn_VGraph_helperFillPolytopesFromPointData is a 
helper function that fills in 2D polytpes given point data including XY
position, polytope membership, etc.

<pre align="center">
  <img src=".\Images\fcn_VGraph_helperFillPolytopesFromPointData.png" alt="fcn_VGraph_helperFillPolytopesFromPointData picture" width="400" height="300">
  <figcaption>The function fcn_VGraph_helperFillPolytopesFromPointData fills in polytopes structure array given point data.</figcaption>
  <!--font size="-2">Photo by <a href="https://unsplash.com/ko/@samuelchenard?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Samuel Chenard</a> on <a href="https://unsplash.com/photos/Bdc8uzY9EPw?utm_source=unsplash&utm_medium=referral&utm_content=creditCopyText">Unsplash</a></font -->
</pre>

 **FORMAT:**

```Matlab
% FORMAT:
%
%     polytopes = fcn_VGraph_helperFillPolytopesFromPointData(pointsWithData, varargin)
%
% INPUTS:
%
%     pointsWithData: n-by-5 matrix of all the possible to/from points for
%     visibility calculations including the vertex points on each obstacle,
%     and if the user specifies, the start and/or end points. If the
%     start/end points are omitted, the value of p is the same as the
%     number of points within the polytope field, numPolytopeVertices.
%     Otherwise, p is 1 or 2 larger depending on whether start/end is
%     given. The information in the 5 columns is as follows:
%         x-coordinate
%         y-coordinate
%         point id number
%         obstacle id number (-1 for start/end points)
%         beginning/ending indication (1 if the point is a beginning or
%         start point, 2 if ending point or finish point, and 0 otherwise)
%         Ex: [x y point_id obs_id beg_end]
%
%      (OPTIONAL INPUTS)
% 
%      figNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      polytopes: an individual structure or structure array of 'polytopes'
%      type that stores the polytopes to be filled. See
%      fcn_MapGen_polytopeFillEmptyPoly for structure details.
```

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

<!-- USAGE EXAMPLES -->
## Usage
<!-- Use this space to show useful examples of how a project can be used.
Additional screenshots, code examples and demos work well in this space. You may
also link to more resources. -->

### General Usage

Each of the functions has an associated test script, using the convention

```sh
script_test_fcn_VGraph_fcnname
```

where fcnname is the last part of the function name as listed above.

As well, each of the functions includes a well-documented header that explains inputs and outputs. These are supported by MATLAB's help style so that one can type:

```sh
help fcn_VGraph_fcnname
```

for any function to view function details.

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

### Demos

Running script_demo_VGraph opens a menu of thirteen demos. Each plays as a few panels in one figure: the arrow keys step through them, and q ends the demo. Click a demo in the menu, type its number, or press Enter for the next one not yet shown.

| # | Demo | Script | Explained in |
|---|---|---|---|
| 1 | See which points are visible from one point | script_demo_VGraph_seeFromPoint | [seeFromPoint](Documents/Documentation_VGraph_DemoExplanation_seeFromPoint.md) |
| 2 | Build the visibility graph of a map, point by point | script_demo_VGraph_buildGraph | [buildGraph](Documents/Documentation_VGraph_DemoExplanation_buildGraph.md) |
| 3 | Use concave mode for an obstacle with a notch | script_demo_VGraph_concaveObstacle | [concaveObstacle](Documents/Documentation_VGraph_DemoExplanation_concaveObstacle.md) |
| 4 | Read the points table that every function uses | script_demo_VGraph_pointsTable | [pointsTable](Documents/Documentation_VGraph_DemoExplanation_pointsTable.md) |
| 5 | Add an obstacle, and update the graph | script_demo_VGraph_addObstacle | [addObstacle](Documents/Documentation_VGraph_DemoExplanation_addObstacle.md) |
| 6 | Remove an obstacle, and update the graph | script_demo_VGraph_removeObstacle | [removeObstacle](Documents/Documentation_VGraph_DemoExplanation_removeObstacle.md) |
| 7 | Turn the graph into costs for a path planner | script_demo_VGraph_edgeCosts | [edgeCosts](Documents/Documentation_VGraph_DemoExplanation_edgeCosts.md) |
| 8 | Find how far obstacles can grow before an edge is blocked | script_demo_VGraph_roomToGrow | [roomToGrow](Documents/Documentation_VGraph_DemoExplanation_roomToGrow.md) |
| 9 | Check points inside, on and outside an obstacle | script_demo_VGraph_pointsInObstacles | [pointsInObstacles](Documents/Documentation_VGraph_DemoExplanation_pointsInObstacles.md) |
| 10 | Decide between going through an obstacle and around it | script_demo_VGraph_throughOrAround | [throughOrAround](Documents/Documentation_VGraph_DemoExplanation_throughOrAround.md) |
| 11 | Find the corners and sides that touching obstacles share | script_demo_VGraph_sharedCorners | [sharedCorners](Documents/Documentation_VGraph_DemoExplanation_sharedCorners.md) |
| 12 | Judge each move by what is left to go | script_demo_VGraph_lookAhead | [lookAhead](Documents/Documentation_VGraph_DemoExplanation_lookAhead.md) |
| 13 | Find what can be reached when an obstacle moves, and when to arrive | script_demo_VGraph_movingObstacle | [movingObstacle](Documents/Documentation_VGraph_DemoExplanation_movingObstacle.md) |

Once script_demo_VGraph has run, each demo can also be started by its name.

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

### Examples

1. Run the main script to set up the workspace and open the menu of demos:

   ```sh
   script_demo_VGraph
   ```

    This demonstrates the main functionalities of this repo

2. After running the main script to define the included directories for utility functions, one can then navigate to the Functions directory and run any of the functions or scripts there as well. All functions for this library are found in the Functions sub-folder, and each has an associated test script. Run any of the various test scripts - each should run as stand-alone scripts.

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>


<!-- LICENSE -->
## License

Distributed under the MIT License. See `LICENSE` for more information.

One function is by another author and has its own license (BSD): TriangleRayIntersection, by Jaroslaw Tuszynski, in `Functions/TriangleRayIntersection`. Its `license.txt` must stay with it.

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

## Major release versions

This code is still in development (alpha testing)

What changed in each release: [Documentation_VGraph_ReleaseNotes.md](Documents/Documentation_VGraph_ReleaseNotes.md)

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

<!-- CONTACT -->
## Contact

Sean Brennan - sbrennan@psu.edu

Project Link: [https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph)

<a href="#pathplanning_gridfreepathplanners_vgraph">Back to top</a>

***

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->
