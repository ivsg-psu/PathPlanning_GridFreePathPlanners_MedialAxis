# Demo: plan a route along the middle of the corridors

*Script `DemoScripts/script_demo_MedialAxis_planRoute.m`; it uses `fcn_MedialAxis_plannerWrapper`, and its first two steps one by one. Menu option 1 of `script_demo_MedialAxis`.*

## How to run it

After `script_demo_MedialAxis` has run once (it sets the path), type:
```
script_demo_MedialAxis_planRoute
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_MedialAxis_planRoute
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: from the start to the finish, far from every obstacle | Nothing is said yet about the shortest way |
| 2 of 6 | The room and its 4 obstacles | The corridors are the free space between them |
| 3 of 6 | The medial axis: the middle of the free space | The small zigzags come from the triangles the line is made of |
| 4 of 6 | The junctions left after pruning | Only places where the route has a choice are kept |
| 5 of 6 | The shortest route along these lines, 17.9 long | It starts and ends with a short step to the nearest center line |
| 6 of 6 | The summary | The route gives up some length to stay clear of the obstacles |

## The idea

The free space is cut into triangles, and the centers of neighboring triangles are joined. That gives one line along the middle of each corridor, and a graph with one edge per corridor. The A* planner of the AStar library then finds the cheapest way through this graph.

```
[routeXY, routeLength, routeWidth] = fcn_MedialAxis_plannerWrapper( ...
    obstaclesXY, startXY, finishXY, roomXY, 0, 1);
```

## The last panel

![The last panel of the demo: a room with four obstacles, the middle of each corridor in orange, the junctions as black dots, and the route in blue from the start at the lower left to the finish at the upper right](../Images/DemoExplanation_planRoute_lastPanel.png)

## Try this

- Move an obstacle's corner closer to its neighbor, and see how the middle line moves.
- Give the planner a figure number, `FigNum=1`, to see its own plot.

## Where it is tested

`Functions/script_test_fcn_MedialAxis_plannerWrapper.m`.
