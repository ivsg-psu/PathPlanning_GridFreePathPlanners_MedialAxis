# Demo: the finish is in the blocked corridor

*Script `DemoScripts/script_demo_MedialAxis_finishBlocked.m`; it uses `fcn_MedialAxis_plannerWrapper` and `fcn_MedialAxis_replanWrapper`. Menu option 3 of `script_demo_MedialAxis`.*

## How to run it

After `script_demo_MedialAxis` has run once (it sets the path), type:
```
script_demo_MedialAxis_finishBlocked
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_MedialAxis_finishBlocked
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 8 | The vehicle finds the way ahead blocked, 2 before the finish | Vehicle and finish are in one corridor |
| 2 of 8 | Two places where the blockage can be | The vehicle does not know which |
| 3 of 8 | No option given: no new route | The function answers `'stopped'`; it is not an error |
| 4 of 8 | `'go around'`, 16.2 long | Right if the blockage is before the finish |
| 5 of 8 | The same route, with the blockage beyond the finish | It meets the blockage from the other side |
| 6 of 8 | `'drive on'`, 2.0 long | Right only if the blockage is beyond the finish |
| 7 of 8 | The blockage is known to be 1 ahead | Before the finish, so the route goes around |
| 8 of 8 | The blockage is known to be 3 ahead | Beyond the finish, so the route goes straight on |

## The idea

Only the distance to the blockage tells whether the finish can be reached. If it is known, give it, and the planner decides. If not, the caller chooses what to assume, or stops.

```
[route, routeLength, narrowest, outcome] = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1);
if strcmp(outcome,'stopped')
    route = fcn_MedialAxis_replanWrapper([1.5 5], [3.5 5], 0, 1, FinishInBlockedCorridor='go around');
end
```
After a stop, the function can be called again from the same place. After a new route, the vehicle is taken to follow that route: a new report then means the way ahead on it.

## The last panel

![The last panel of the demo: four boxes in a room, the vehicle in the corridor between the left two, the finish 2 ahead of it with a straight blue route to it, and a red cross 1 beyond the finish](../Images/DemoExplanation_finishBlocked_lastPanel.png)

## Try this

- Change `finishXY` to `[5 5]`, the junction at the corridor's far end. The finish is then not inside the corridor, any blockage is before it, and the planner goes around without being asked.

## Where it is tested

`Functions/script_test_fcn_MedialAxis_replanWrapper.m`.
