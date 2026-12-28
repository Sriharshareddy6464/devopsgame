# First room: screen flow for one incident

Status: **draft**. Written from `README.md` only, because `02-incidents.md`,
`05-first-room-rules.md` and `06-gameplay-presentation.md` are not in the
repository yet. Where those files disagree with this one, they win.
Lines marked **[guess]** are placeholders to tune or replace.

This file covers what the player sees and touches. It does not choose an engine,
and it does not define load, failure or score formulas. Those belong to the
simulation.

## The incident

Overload: more users arrive than one server can handle. **[guess]** It is the
first cause the README lists, and its fix is one visible action: add a server.

## Screen

Landscape, one fixed camera, no scrolling. **[guess]**

- **Room:** users on the left, a load balancer in the middle, server slots on the
  right. One slot holds the starting server and one is empty.
- **Status bar:** load, users waiting, time since the siren.
- **Tray:** three components along the bottom edge: server (correct), database
  and firewall (both wrong for this incident). **[guess]**

## States

| State | Player sees | Player can do | Leaves when |
|---|---|---|---|
| Calm | Requests flow, server is green | Watch | Simulation reports a failure |
| Siren | Red pulse, siren sound, vibration, failing server shakes | Tap anywhere to respond | Tap |
| Fixing | Tray opens, empty slot is outlined, timer runs | Drag a component | Correct component is dropped in the slot |
| Recovering | Traffic splits over both servers, load falls to green | Watch | Simulation reports recovery |
| Score | Score, time taken, wrong drops, one line on why the fix worked | Replay | Tap Replay, back to Calm |

The timer starts at the siren, not at the tap, so a slow response costs time.
**[guess]**

## Drag rules

1. Touching a tray component picks it up. It is drawn above the finger so the
   finger does not hide it.
2. The slot highlights when the component is close enough to drop. The drop area
   is larger than the drawn slot.
3. Correct drop: it snaps in, with a short vibration and a click.
4. Wrong component: it returns to the tray, a one-line reason appears, and one
   wrong drop is counted. The timer keeps running.
5. Release outside the slot: it returns to the tray with no penalty.
6. Second finger: ignored while a drag is active.
7. App goes to the background or a call arrives: the drag is cancelled without
   penalty and the simulation and timer pause.

Every touch target is at least 48 dp. The siren never relies on sound or red
alone: there is also a text label and motion, and the pulse stays below three
flashes a second.

## What the screen needs from the simulation

| Direction | Data |
|---|---|
| Screen to simulation | advance time, component dropped in slot, reset |
| Simulation to screen | current state, load, users waiting, drop accepted or rejected with a reason, final score with its parts |

The screen holds no rules. It never decides if a drop is correct or what it scores.

## Checks on a real phone

- [ ] Siren is noticed with the phone on silent
- [ ] Correct drop fixes the incident and shows a score
- [ ] Wrong drop returns the component, explains why and is counted
- [ ] Release outside the slot costs nothing
- [ ] Switching apps mid-drag leaves no stuck component, and time does not advance
- [ ] Replay starts from the same clean state
- [ ] A person who has not seen the game finishes it without help

## Left out

Company buying and selling, rivals, ads, leaderboard, a second incident, saved
progress.
