# Demo: plan again when a corridor is blocked

*Script `DemoScripts/script_demo_MedialAxis_replanRoute.m`; it uses `fcn_MedialAxis_plannerWrapper` once and `fcn_MedialAxis_replanWrapper` twice. Menu option 2 of `script_demo_MedialAxis`.*

## How to run it

After `script_demo_MedialAxis` has run once (it sets the path), type:
```
script_demo_MedialAxis_replanRoute
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_MedialAxis_replanRoute
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 7 | The goal, and a map of four equal boxes | Every corridor is 1 wide |
| 2 of 7 | The first route, 5.7 long | It is the shortest: straight down the left side |
| 3 of 7 | The corridor ahead is blocked (red cross) | The vehicle reports it from where it is |
| 4 of 7 | The second route, 19.9 long | It goes back first: the way out stays open |
| 5 of 7 | The middle corridor is blocked too | The first blocked corridor is still remembered |
| 6 of 7 | The third route, 22.6 long | It avoids both blocked corridors |
| 7 of 7 | The summary | A new plan forgets all blocked corridors |

## The idea

The planner keeps its graph after the first plan. Each call to `fcn_MedialAxis_replanWrapper` gives the vehicle's place, blocks the corridor ahead of it in the direction it was driving, and plans through what is left.

```
route1 = fcn_MedialAxis_plannerWrapper(obstaclesXY, startXY, finishXY, roomXY, 0, 1);
route2 = fcn_MedialAxis_replanWrapper([0.5469 5.9375], finishXY, 0, 1);
route3 = fcn_MedialAxis_replanWrapper([5 7.6875], finishXY, 0, 1);
```

## The last panel

![The last panel of the demo: four boxes in a room, two red crosses where corridors are blocked, the way driven so far in gray, and the third route in blue, over the top, down the right side and back through the middle](../Images/DemoExplanation_replanRoute_lastPanel.png)

## Try this

- Block a third corridor: call `fcn_MedialAxis_replanWrapper` again from a point on the third route.
- Put the finish inside the blocked corridor. The next demo, `script_demo_MedialAxis_finishBlocked`, shows what can be done then.

## Where it is tested

`Functions/script_test_fcn_MedialAxis_replanWrapper.m`.
