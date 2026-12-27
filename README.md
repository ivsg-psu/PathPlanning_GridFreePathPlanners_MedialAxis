# PathPlanning_GridFreePathPlanners_MedialAxis

<!--
The following template is based on:
Best-README-Template
Search for this, and you will find!
-->
<!-- PROJECT LOGO -->
<br />
<p align="center">

  <h2 align="center"> PathPlanning_GridFreePathPlanners_MedialAxis
  </h2>

  <p align="center">
    Plans a path along the middle of the corridors between obstacles, and plans again when a corridor is blocked.
    <br />
    <br />
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_MedialAxis/tree/main/Documents">View Documents</a>
    ·
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_MedialAxis/issues">Report Bug</a>
    ·
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_MedialAxis/issues">Request Feature</a>
  </p>
</p>

IVSG template: README v1.1 (2026-12-12)

***

<!-- TABLE OF CONTENTS -->
<details open="open">
  <summary><h2 style="display: inline-block">Table of Contents</h2></summary>
  <ol>
    <li><a href="#about-the-project">About the Project</a></li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#installation">Installation</a></li>
        <li><a href="#directories">Top-Level Directories</a></li>
        <li><a href="#dependencies">Dependencies</a></li>
      </ul>
    </li>
    <li><a href="#functions">Functions</a></li>
    <li>
      <a href="#usage">Usage</a>
      <ul>
        <li><a href="#general-usage">General Usage</a></li>
        <li><a href="#blocked-corridors">Blocked corridors</a></li>
        <li><a href="#known-limits">Known limits</a></li>
      </ul>
    </li>
    <li><a href="#license">License</a></li>
    <li><a href="#release-notes">Release notes</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

***

<!-- ABOUT THE PROJECT -->
## About The Project

Many planners look for the shortest path, which runs along the corners of the obstacles. This one stays in the middle of the corridors between them. It cuts the free space into triangles and joins their centers. The result is the medial axis (the edges of a Voronoi diagram): a graph with one edge per corridor.

That makes two things simple:

* choosing by width: each corridor has an estimated width, so narrow ones can be ruled out, or made to cost more;
* finding another way: when a corridor is blocked, it is taken out of the graph, and the planner looks for a route through the others.

![The last panel of the first demo: a route along the middle of the corridors between four obstacles](Images/DemoExplanation_planRoute_lastPanel.png)

The planner was written by Steve Harnett in 2024. It moved here from the [BoundedAStar](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_BoundedAStar) repo in December 2026. The research scripts that use it stay there, in the folder Studies.

<a href="#pathplanning_gridfreepathplanners_medialaxis">Back to top</a>

***

<!-- GETTING STARTED -->
## Getting Started

To get a local copy up and running follow these simple steps.

### Installation

1. Make sure to run MATLAB R2025b or later. The code requires at least R2021a, because the functions use arguments blocks with Name=Value optional inputs.

2. Clone the repo

   ```sh
   git clone https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_MedialAxis
   ```

3. Run the main script in the root of the folder, script_demo_MedialAxis.m. The first run downloads the libraries into ./Utilities (about 370 MB on disk), so it needs an internet connection. Later runs use the libraries already there. To force a fresh install, delete the Utilities folder and run the script again.

4. Confirm it works! The script opens a menu of four demos in its own window. Click a demo (or type its number) to watch it. Close the menu with its cross button or q.

<a href="#pathplanning_gridfreepathplanners_medialaxis">Back to top</a>

***

### Directories

The following are the top level directories within the repository:
<ul>
 <li>/DemoScripts folder: Demo scripts, run from the demo script's menu. Each has an explanation file, Documents/Documentation_MedialAxis_DemoExplanation_&lt;topic&gt;.md.</li>
 <li>/Data folder: Empty but for README_DATA.md: the planner needs no data files.</li>
 <li>/Documents folder: The demos' explanations, and a flow chart of the planner (medial_axis_planning.pptx).</li>
 <li>/Functions folder: All functions, each with a test script named script_test_ and the function's name.</li>
 <li>/Images folder: The images this README and the documents use.</li>
 <li>/Installer folder: The installer the demo script uses: a verbatim copy of fcn_DebugTools_autoInstallRepos from DebugTools.</li>
 <li>/Utilities folder: Created by the installer on the first run. Holds the libraries, one folder each. Not part of the repo (it is in .gitignore).</li>
</ul>

<a href="#pathplanning_gridfreepathplanners_medialaxis">Back to top</a>

***

### Dependencies

The libraries are listed in dependencies.json. Each brings in the libraries it needs itself.

* [MapGen](https://github.com/ivsg-psu/PathPlanning_MapTools_MapGenClassLibrary): fills in the fields of the obstacles, and adds points along their sides
* [AStar](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_AStar): finds the cheapest way through the graph
* [PlannerTools](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_PlannerTools): checks that the finish can be reached

<a href="#pathplanning_gridfreepathplanners_medialaxis">Back to top</a>

***

<!-- FUNCTION DEFINITIONS -->
## Functions

Most users need only the first two.

* **fcn_MedialAxis_plannerWrapper** plans a route: it makes the graph, prunes it, and finds the cheapest way.
* **fcn_MedialAxis_replanWrapper** plans again from the vehicle's place, with the corridor ahead of it blocked. Call fcn_MedialAxis_plannerWrapper first.

The steps they are made of:

* **fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains** makes the graph: which nodes are joined, and the chain of triangles along each corridor.
* **fcn_MedialAxis_pruneGraph** keeps only the nodes where a route has a choice. It calls **fcn_MedialAxis_removeThroughNodes** and **fcn_MedialAxis_removeDeadEnds** until nothing changes.
* **fcn_MedialAxis_addCostsToTriangleChains** adds each corridor's estimated width and its length.
* **fcn_MedialAxis_addPointToAdjacencyMatrixAndTriangleChains** joins a point, such as the start or the finish, to the graph.
* **fcn_MedialAxis_makeCostGraphAndAllPoints** makes the cost graph for the A* planner, without the corridors that are blocked or too narrow.
* **fcn_MedialAxis_processRoute** turns a list of nodes into a path of x, y points.

Also:

* **fcn_MedialAxis_generateAltRoutesFromNode** finds one route for each corridor that leaves a node.
* **fcn_MedialAxis_plotGraph** plots a graph, over the obstacles and colored by width or length if asked.
* **fcn_MedialAxis_demoPanels**, **fcn_MedialAxis_demoMenu** and **fcn_MedialAxis_demoIcon** play the demos. They come from the IVSG template.

<a href="#pathplanning_gridfreepathplanners_medialaxis">Back to top</a>

***

## Usage

### General Usage

```matlab
% Four boxes in a room: the corners of each, one row [x y] per corner
box = [0 0; 3.5 0; 3.5 3.5; 0 3.5];
obstacles = {box+[1 1], box+[5.5 1], box+[1 5.5], box+[5.5 5.5]};
room = [0 0; 10 0; 10 10; 0 10];

% Every corridor width is allowed (0), and only the length counts (1)
[route, routeLength, narrowestWidth] = fcn_MedialAxis_plannerWrapper(obstacles, [0.5 7.5], [0.5 2.5], room, 0, 1, FigNum=1);
```

Lengths and coordinates may be in any units, as long as they all agree.

FigNum is always the last option. Without it nothing is plotted. FigNum=-1 runs a function in fast mode: input checks, debugging, and plotting are skipped. Type `help` and a function's name for its inputs and outputs.

### Blocked corridors

```matlab
% On the way, at (0.5469, 5.9375), the corridor ahead is found blocked
newRoute = fcn_MedialAxis_replanWrapper([0.5469 5.9375], [0.5 2.5], 0, 1, FigNum=2);
```

The planner remembers its graph and the blocked corridors between calls, in two global variables, `medial_axis_graph` and `denylist_route_chain_ids`. A corridor reported blocked is closed for driving through it from either end; the way back out of it stays open. Every new plan with fcn_MedialAxis_plannerWrapper starts with all corridors open. Because of these variables, only one map can be used at a time.

**The finish in the blocked corridor.** When the finish lies ahead of the vehicle in the same corridor that is blocked, the vehicle cannot know whether the blockage is before the finish or beyond it. By default fcn_MedialAxis_replanWrapper then plans no new route: the route is empty, and the fourth output is `'stopped'`. The caller then decides: end there, or call again from the same place with one of two options. The second call gives the same route as if it had been the first:

* `FinishInBlockedCorridor`: `'stop'` (the default); `'go around'`, to come to the finish from the corridor's other end; or `'drive on'`, straight to the finish.
* `BlockageDistance`: how far ahead the blockage is, if known. The planner then drives on if the blockage is beyond the finish, and goes around if it is before.

```matlab
% The vehicle is at (1.5, 5), and the finish 2 ahead of it, in the same corridor
fcn_MedialAxis_plannerWrapper(obstacles, [0.5 2.5], [3.5 5], room, 0, 1);
[newRoute, newLength, narrowestWidth, outcome] = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1);
if strcmp(outcome,'stopped')
    newRoute = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1, FinishInBlockedCorridor='go around', FigNum=3);
end
```

`'go around'` is a guess that the blockage is before the finish. If it is beyond the finish, the way around meets it from the other side and does not reach the finish. When no way is left, wherever the finish is, the fourth output is `'no way around'`. A call that does not ask for the fourth output stops with an error instead when no way is left to a finish outside the blocked corridor. The demo script_demo_MedialAxis_finishBlocked shows each case.

### Known limits

* **A finish close to a junction.** A finish nearest to the junction at a corridor's end counts as being at that junction, not inside the corridor, even if it is a short way in.
* **Widths are estimates.** The width of a corridor is the smallest, along it, of each triangle's longest side. Leave some margin.

<a href="#pathplanning_gridfreepathplanners_medialaxis">Back to top</a>

***

## License

Distributed under the MIT License. See `LICENSE` for more information.

<a href="#pathplanning_gridfreepathplanners_medialaxis">Back to top</a>

***

## Release notes

### MedialAxis_2026_12_26

The first release of the medial-axis planner as its own library. It came from the BoundedAStar repo, and works without it.

What's new, compared with the planner in BoundedAStar:

* **The finish in the blocked corridor.** `fcn_MedialAxis_replanWrapper` stops by default, and says so in a new fourth output. New options: `FinishInBlockedCorridor` (`'stop'`, `'go around'`, `'drive on'`) and `BlockageDistance`.
* **No way left.** The fourth output says `'no way around'`. Calls without that output get the error as before.
* **One plot for all functions**, asked for with `FigNum`, in the new function `fcn_MedialAxis_plotGraph`. `FigNum=-1` is fast mode.
* **Four demos**, in a menu.

Fixed:

* A new plan kept the corridors blocked on the last map.
* A second replan could stop although a way exists, or drive through a corridor already reported blocked.
* A replan could take the wrong end of the corridor for the way ahead.
* A later route could drive a blocked corridor from its other end.
* Maps with one or two obstacles, and maps with two junctions side by side, stopped the planner.

What may change for code that used the planner in BoundedAStar: with the finish inside the blocked corridor, `fcn_MedialAxis_replanWrapper` now returns an empty route unless an option says otherwise. The names of the functions and their positional inputs are the same.

<a href="#pathplanning_gridfreepathplanners_medialaxis">Back to top</a>

***

<!-- CONTACT -->
## Contact

Sean Brennan - [sbrennan@psu.edu](mailto:sbrennan@psu.edu)

Project Link: [https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_MedialAxis](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_MedialAxis)

<a href="#pathplanning_gridfreepathplanners_medialaxis">Back to top</a>

***
