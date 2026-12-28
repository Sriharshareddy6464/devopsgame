# First room rules (stand-in draft)

Status: **Draft**, written from README.md because `05-first-room-rules.md` is not in the
repository. If that file arrives, it wins and this one should be deleted.

Every number below is a **guess**, chosen so the room teaches one lesson: a restart does not
add capacity, a bigger server buys time, and a second server behind a load balancer lasts.

## Guessed numbers

| Name | Guess | Meaning |
|---|---|---|
| `room_ticks` | 120 | Length of the room. One tick is one second |
| `start_users` | 100 | Users before the first tick |
| `users_per_tick` | 3 | Users added each tick |
| `peak_users` | 380 | Users stop growing here |
| `small_capacity` | 200 | Users a normal server can serve |
| `big_capacity` | 300 | Users a bigger server can serve |
| `siren_ticks` | 5 | Overloaded ticks in a row before the siren |
| `resolve_ticks` | 5 | Healthy ticks in a row before the incident closes |
| `max_health` | 100 | Health of a new or restarted server |
| `health_recovery` | 2 | Health regained per tick when not overloaded |
| `start_trust` | 100 | User trust at the start. The room is lost at 0 |
| `trust_loss_overloaded` | 1 | Trust lost per overloaded tick |
| `trust_loss_down` | 3 | Trust lost per tick with nothing serving |
| install ticks | restart 3, bigger server 5, second server 4, load balancer 4 | Time to install |

## Room

- Slots: `front`, `server_a`, `server_b`. The room starts with one normal server in `server_a`.
- A server serves if it has health left, is not being restarted or replaced, and can be reached.
  `server_a` can always be reached. `server_b` needs the load balancer installed in `front`.
- Capacity is the sum over serving servers. The room is overloaded when users exceed capacity.

## Components

| Component | Correct slot | Effect when the install finishes |
|---|---|---|
| `restart` | a slot holding a server | Health back to full. Same capacity. Server is off meanwhile |
| `bigger_server` | a slot holding a server | Capacity becomes big, health full. Server is off meanwhile |
| `second_server` | `server_b` | Adds a normal server. No downtime |
| `load_balancer` | `front` | `server_b` can be reached. No downtime |

Placing returns the first of these that applies:

1. `not_in_incident`: the siren is not active. No penalty.
2. `busy`: another install is running. No penalty.
3. `wrong_slot`: the component can never go there (`restart` and `bigger_server` accept
   `server_a` or `server_b`). **Counts as a mistake.**
4. `slot_empty`: `restart` or `bigger_server` on a slot with no server. No penalty.
5. `already_installed`: that upgrade is already there. No penalty.
6. `accepted`: the install starts.

## One tick, in this order

1. Users grow, up to the peak.
2. Work out the serving servers, capacity and overload.
3. Trust falls by the down amount if capacity is 0, otherwise by the overloaded amount if overloaded.
4. If overloaded, each serving server loses `1 + floor((load - 100) / 10)` health, where
   `load = floor(users * 100 / capacity)`. Otherwise each regains health, up to the maximum.
   At 0 health a server has crashed and needs a restart or replacement.
5. A running install advances by one tick, and takes effect if it is finished.
6. In an incident, count one incident tick and close it after enough healthy ticks in a row.
   Otherwise start the siren after enough overloaded ticks in a row.
7. Trust at 0 loses the room. Otherwise the room is won when time runs out.

All arithmetic is on whole numbers and nothing is random, so every engine gives the same result.

## Score (also guessed)

A lost room scores 0 with 0 stars. A won room scores up to 1000:

- 4 points per trust left (up to 400)
- 300 minus 5 per incident tick, never below 0
- 200 if both the second server and the load balancer are installed
- 100 minus 50 per mistake, never below 0

Three stars from 800, two from 500, otherwise one.

## Left out

Money, hiring, buying and selling companies, rivals, ads and the leaderboard.

## Test cases

`scenarios/first-room.json` lists playthroughs in a form any language can load. For each one,
advance the room tick by tick, make each placement once its `after_tick` tick has finished, and
compare the placement results, the events with their ticks, and the end state.
