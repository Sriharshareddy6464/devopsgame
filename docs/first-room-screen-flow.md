# First room: screen flow

Status: **draft 2**. Checked against `01-game-design.md`, `02-incidents.md`,
`05-first-room-rules.md`, `06-gameplay-presentation.md` and `screens/`
(pull request 1, commit fa5932c). Those files win where they differ from this one.
All prices, rates and star rules live in `05-first-room-rules.md` and are not
repeated here. Lines marked **[guess]** are not covered by the design files.

This file turns the design into build steps for the playable. It does not choose an
engine or define simulation formulas.

## What draft 1 got wrong

| Draft 1 | Design files |
|---|---|
| Landscape, fixed camera | Portrait, one thumb, camera follows the player |
| Drag a part from a tray with a finger | Walk with a floating joystick, carry the part, stand on the spot for 0.3 s to drop it |
| A second server fixes it | Limiter is the fast fix. Load balancer **and** second server are the lasting fix. A server alone does nothing |
| Round starts at the siren | A 3-minute round. The player carries requests, then causes the overload by buying growth |
| Tap to respond to the siren | Control returns by itself after about 2.2 s |

## States

| State | Player sees | Player can do | Leaves when |
|---|---|---|---|
| Carry | Users at the counter, one server, one arrow, "Hold and drag" | Carry requests, buy the cable | Cable bought |
| Grow | Requests travel alone | Buy status lights, then the ad sign | 10 figures waiting |
| Siren | Music cuts, siren twice, red edge pulse, camera pans to the server and back, badge flips to Engineer | Nothing, for about 2.2 s at half speed | Parts shelf lights up |
| Fix | Shelf with limiter, load balancer and server; drop spots marked | Carry parts to their spots | Simulation reports calm, or reputation reaches 0 |
| Calm | Wave of calm, siren stops, badge flips back | Keep running the room | 3:00 on the round clock |
| Score | Stars, what broke, what stopped it, what prevents it, money, time to calm | Play again | Tap |
| Closed | Company closes, short reason | Restart from the siren, or a new round if the company closed before any siren | Tap |

At 3:00 the simulation finishes the round, and the screen goes to Score from whatever
state it is in. A player who never buys the ad sign may get there without a siren.

## Input rules

1. Hold anywhere in the lower half: the joystick appears under the thumb.
2. Stand on a spot for 0.3 s to pick up, drop or buy. Leaving early cancels it.
3. Wrong or incomplete fix: the part shakes and a short reason shows, such as
   "No traffic reaches it". No extra penalty beyond the users being lost.
4. One part carried at a time. **[guess]**
5. A second finger is ignored while the joystick is held. **[guess]**
6. App in the background: joystick is released, round clock and simulation pause.
   **[guess]**

## What the screen needs from the simulation

| Direction | Data |
|---|---|
| Screen to simulation | advance time, requests picked up (the returned count is the stack to draw), requests delivered, item bought, part placed, restart from siren, new round |
| Simulation to screen | state, figures waiting, server load, four status lights, money, reputation, users served and lost, placement result with a reason, stars and time to calm |

Two things the simulation must settle, because the rules do not define them:

- **What "calm" means.** The star rule and the calm animation both depend on it. In
  the simulated rounds the limiter alone never reaches calm.
- **Restart from the siren.** It needs a saved copy of the state at the siren.

The screen holds no rules.

## First build: grey boxes

`01-game-design.md` asks for plain cubes and no art before the play test, so the
sample screens are the target for layout, not for the look of this build.

Essential: every state above, joystick, stand-to-drop, siren sound, vibration, score
card, off switches for music, effects, vibration and flashing.

Later: characters, crowd art, headset and vest change, coin streams, rising pick-up
notes, name plate explanations.

## Checks on a real phone

- [ ] A new player moves without being told how
- [ ] The siren is noticed with the phone on silent
- [ ] Second server without a load balancer changes nothing and says why
- [ ] Limiter, then load balancer and server, reaches calm and shows the stars
- [ ] Doing nothing after the siren closes the company, and restart begins at the siren
- [ ] Closing before any siren restarts as a new round
- [ ] Switching apps while carrying leaves nothing stuck and time does not advance
- [ ] The frame rate stays above 30 with 30 figures on screen

## Left out

Company buying and selling, rivals, ads, leaderboard, other incidents. The in-game
"ad sign" stays: it is a purchase that brings users, not advertising.
