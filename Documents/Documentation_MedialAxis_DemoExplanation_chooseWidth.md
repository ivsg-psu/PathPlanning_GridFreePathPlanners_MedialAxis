# Demo: a short narrow way, or a longer wide one

*Script `DemoScripts/script_demo_MedialAxis_chooseWidth.m`; it calls `fcn_MedialAxis_plannerWrapper` three times. Menu option 4 of `script_demo_MedialAxis`.*

## How to run it

After `script_demo_MedialAxis` has run once (it sets the path), type:
```
script_demo_MedialAxis_chooseWidth
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_MedialAxis_chooseWidth
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: choose between short and wide | |
| 2 of 6 | The map: a gap 0.5 wide, and corridors 1.5 wide around the blocks | The gap is the direct way |
| 3 of 6 | Only the length counts: 10.8 long, as narrow as 0.5 | The planner takes the gap |
| 4 of 6 | Corridors of 1 or less are ruled out: 14.7 long, nowhere narrower than 1.5 | The limit is hard: a narrower corridor is never used |
| 5 of 6 | Nothing is ruled out, but the length counts little | The same wide route, this time by preference |
| 6 of 6 | The summary, with both routes | |

## The idea

The last two inputs of the planner are the narrowest corridor allowed, and the weight `w` of the length, from 0 to 1. The cost of a corridor is `w*length + (1-w)/width`.

```
shortest = fcn_MedialAxis_plannerWrapper(obstaclesXY, startXY, finishXY, roomXY, 0, 1);
wideOnly = fcn_MedialAxis_plannerWrapper(obstaclesXY, startXY, finishXY, roomXY, 1, 1);
prefersWide = fcn_MedialAxis_plannerWrapper(obstaclesXY, startXY, finishXY, roomXY, 0, 0.05);
```

The widths are estimates: the smallest, along the corridor, of each triangle's longest side. Leave some margin in the limit.

## The last panel

![The last panel of the demo: three blocks in a room, the short route in blue through the narrow gap between them, and the longer one in green around the bottom](../Images/DemoExplanation_chooseWidth_lastPanel.png)

## Try this

- Raise the weight in the third plan from 0.05 in small steps, and find where the route changes to the gap.

## Where it is tested

`Functions/script_test_fcn_MedialAxis_makeCostGraphAndAllPoints.m` (the weight and the smallest width).
