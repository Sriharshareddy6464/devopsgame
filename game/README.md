# Game project (Godot 4.8, GDScript)

- `simulation/first_room.gd`: the rules of the first room. No graphics or scenes.
- `tests/run_tests.gd`: automated tests, no add-on needed.

Run the tests from the repository root. The exit code is 0 when everything passes:

```
godot --headless --path game --script res://tests/run_tests.gd
```

## Using the simulation

Call `tick()` ten times per game second, pass on what the player does, then draw the state.

| The player | Call |
|---|---|
| Carries requests by hand | `pick_up()`, `deliver()` |
| Buys the cable, lights or ad sign | `buy("cable")`, `buy("lights")`, `buy("ad_sign")` |
| Drops a part | `place("rate_limiter", "entrance")`, `place("load_balancer", "junction")`, `place("second_server", "server_spot")` |
| Tries again after closing | `restart_from_siren()` |

`buy` and `place` return `ok` and a `reason`. An accepted part can also have a reason, such as
`no_traffic_reaches_it`. To pause, stop calling `tick()`. For half speed, call it half as often.

## Guesses to confirm

`05-first-room-rules.md` does not settle these. They are marked `GUESS` in the code.

| Question | Guess |
|---|---|
| What counts as calm? | One figure or none waiting, after the siren |
| When does the ad sign's first +0.1 arrive? | At once, then every 4 s |
| When does the second server start costing $1 per s? | When bought, even with no traffic |
| Can money go below zero? | No |
| What must be bought first? | The cable. The rest is in any order |
| Can the player fix things before the siren? | Yes, and preventing the siren earns star 2 |
| When do the status lights change? | Slow: waited 4 s, 8 s. Busy: 5, 10 waiting. Failing: 1, 3 lost in 10 s. Full: 80%, over 100% of capacity |
