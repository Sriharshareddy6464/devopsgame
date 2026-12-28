# How the game is presented (research wave 2, 27 Dec 2026)

**Fact** = has a source below. **Choice** = our design decision, to test.

## 1. Screen and controls
- **Choice:** portrait, one thumb. **Fact:** joystick movement, a slightly tilted top view and simple low-poly characters are the genre's standard.
- **Choice:** floating joystick. Hold and drag anywhere in the lower half of the screen; it appears under the thumb.
- **Choice:** no action button. Stand on a spot for 0.3 s and the player picks up or drops.
- **Choice:** the camera follows the player and never rotates. It pans only to show something new. **Fact:** My Mini Mart pans to each new point; its analyst says this suits small maps.
- **Fact:** Google recommends touch targets of at least 48 x 48 dp with 8 dp between them.
- **Fact:** in the first cycle, walking between points should take about 2 s; runs over 5 s are a common mistake.

## 2. What the player carries
| Item | Looks like | Real meaning |
|---|---|---|
| Request card | Small envelope | A user's request to the server |
| Response box | Envelope with a tick | The server's answer |
| Network cable | Glowing cable reel | The connection that replaces hand-carrying |
| Rate limiter | Turnstile gate | Limits how many requests enter |
| Load balancer | Traffic officer's stand with arrows | Shares requests between servers |
| Server | Tall box with one big light | Does the work |

**Choice:** each part must look like its job, so it teaches without text. **Fact:** George Fan (Plants vs. Zombies) advises the same: looks should signal function.

## 3. Teaching
- **Fact:** Fan's rules: act, don't read; one successful try is often enough; at most 8 words on screen; show tips only to players doing the wrong thing; spread lessons out.
- **Choice:** the first 16 seconds use one arrow and no text except "Hold and drag".
- **Choice:** one new idea per purchase: cable, lights, ad sign, limiter, load balancer.
- **Choice:** a hint appears only after 6 s of no progress in a siren.
- **Choice:** tech words appear on the part's name plate. Tap it for one plain sentence. Never forced.

## 4. The siren, moment by moment
| Time | What happens |
|---|---|
| Before | Server turns amber, users tap their feet, hum speeds up. A careful player can act early |
| 0.0 s | Music cuts |
| 0.2 s | Siren sounds twice. Red edge pulses once a second |
| 0.4 s | Camera pans to the red server, holds, returns (1.8 s in all). Game runs at half speed meanwhile |
| 2.2 s | Badge flips from Boss to Engineer. Character puts on a headset and hi-vis vest |
| 2.5 s | Parts shelf lights up. Player has control |
| Fix | Wave of calm runs down the line, siren stops, relief chord |
| After | Badge flips back. Score card |

**Choice:** never take control away for more than about 2 s. Second time the same siren plays, skip the camera pan.

## 5. Feedback for every action
| Event | See | Hear | Feel |
|---|---|---|---|
| Pick up | Card hops onto the stack | Pop, higher with each item | Light tick |
| User served | Smile, +$5 flies to the wallet | Coin | Nothing |
| Buy | Coins stream in, object lands with a bounce | Solid build sound | One firm click |
| Pressure rising | Amber server, tapping feet | Faster hum | Nothing |
| Siren | Red edge, camera pan | Music cuts, siren twice | One strong pulse |
| Right fix | Wave of calm | Relief chord | Double click |
| Wrong fix | Part shakes, short reason | Dull thud | Nothing |
| User lost | Grey puff | Soft sigh, at most one a second | Nothing |

- **Fact:** a 2024 study with Purdue, Oxford and KIT authors warns that overloaded feedback can hide what caused what. So: big effects only for big moments.
- **Fact:** Android's guidance: less is more with vibration, and no vibration is better than a buzzy one. Offer an off switch.

## 6. Failure and learning
- **Fact:** a serious-games study (Westera) advises avoiding penalties for mistakes, rewarding their correction and explaining failures.
- **Choice:** wrong fix = short reason on the spot ("No traffic reaches it"), and reputation can be earned back.
- **Choice:** losing restarts at the siren, not at the beginning.
- **Choice:** the score card has three lines: what broke, what stopped it, what prevents it next time. This is a tiny version of a real blameless postmortem.

## 7. Safe and readable for everyone
- Status lights use icon + shape + colour. **Fact:** no key information by colour alone is a basic accessibility rule.
- **Fact:** keep flashes to about 3 per second at most, and be careful with saturated red. **Choice:** 1 pulse a second, edges only, with a switch to turn it off.
- **Fact:** text contrast at least 4.5:1.
- Separate switches: music, effects, vibration, flashing. The game must be fully playable with sound off.

## 8. Session length and ads
- **Fact:** median mobile session is about 3.1 to 3.5 minutes (2026 benchmarks). So: round = 3 minutes, save after every purchase.
- **Fact:** median day-7 retention is about 4% in 2026. Most players leave any game. Don't read low numbers as personal failure; compare with this.
- **Fact:** heavy ads are the loudest complaint in Pizza Ready reviews.
- **Fact:** Google Play bans surprise full-screen ads during play or at the start of a level. Ads the player chooses are allowed.
- **Choice:** first version has no ads. Later: only ads the player chooses, never during a siren.

## 9. Phone performance
- **Fact:** Google Play marks a session slow when more than 25% of frames take longer than 50 ms (20 FPS), and says it will steer users away from games that cannot reach 20 FPS.
- **Choice:** aim for 60 FPS, never below 30, on one cheap phone we test every week.
- **Choice, starting budget:** under 100,000 triangles and 100 draw calls on screen, at most 30 figures, no real-time shadows, one shared material.
- **Fact:** drawing many identical objects together (GPU instancing) is a standard way to cut this cost. Our crowd and cards suit it.

## 10. What to test with the five players
1. Do they move without being told how?
2. Do they buy the cable within 30 seconds?
3. At the siren, do they look at the red server within 3 seconds?
4. Can they say afterwards why the second server alone did nothing?
5. Do they press "Play again" without being asked?

Number 5 decides whether we continue.

## Sources
- Genre camera, controls, characters: https://gameanalytics.com/?p=16121
- My Mini Mart teardown: https://www.pocketgamer.biz/feature/81292/under-the-hood-deconstructing-the-top-hypercasual-games/
- George Fan's tutorial tips: https://gamedeveloper.com/design/gdc-2012-10-tutorial-tips-from-i-plants-vs-zombies-i-creator-george-fan
- Touch targets: https://support.google.com/accessibility/android/answer/7101858
- Vibration: https://developer.android.com/develop/ui/views/haptics/haptics-principles
- Feedback study: https://publikationen.bibliothek.kit.edu/1000171104/152952099
- Failure in serious games: https://research.ou.nl/en/publications/examining-the-productiveness-of-failure-in-serious-gaming/
- Accessibility: https://gameaccessibilityguidelines.com/basic/ and https://unity.com/blog/video-game-accessibility-basics
- Session length: https://gamegrowthadvisor.com/blog/2026-03-17-mobile-game-kpis-benchmarks-2026/
- Retention: https://gameindustrylibrary.com/documents/gameanalytics-mobile-retention-benchmarks-2026
- Pizza Ready ads: https://free.minesters.com/games-review/pizza-ready/
- Ad policy: https://support.google.com/googleplay/android-developer/answer/9857753
- Frame rate: https://developer.android.com/games/optimize/vitals/slow-session
- Instancing: https://unity.com/how-to/mobile-game-optimization-tips-part-2
