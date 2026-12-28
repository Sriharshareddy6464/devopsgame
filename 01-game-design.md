# Game design (draft)

## Two modes, one set of controls
**Boss mode loop:** users arrive -> they pay -> you reinvest -> capacity grows -> more users.

**Engineer mode loop:** siren -> read the signals -> fast fix -> learn and prevent -> back to boss mode.

Keep one control scheme. In boss mode the player walks, carries and drops. In engineer mode they do the same with a load balancer, a cache or a firewall. A separate wiring screen would mean building and teaching two games.

## The rule that makes it real
Every incident has two separate answers:
1. **Fast fix:** stop users being hurt now.
2. **Lasting fix:** bought in the calm afterwards, so the same siren is rarer or smaller.

This is how incident work goes in practice, and it is also a good game loop: each siren unlocks the next upgrade.

## What the player reads during a siren
Four lights, taken from the "four golden signals" in Google's SRE book:

| Light | Plain meaning | In the game |
|---|---|---|
| Latency | How slow | Users tap their feet |
| Traffic | How busy | Length of the queue |
| Errors | How often it fails | Users walk out angry |
| Saturation | How full | Server turns red |

The *pattern* of lights points to the cause. That is the skill the game teaches. Example: app servers calm, database red = adding app servers will not help.

## Scoring (based on DORA delivery metrics)
- Recovery time: how fast service came back.
- Change failure rate: how many releases broke something.
- Deployment frequency: how often you ship. Shipping never should not be a winning move.

## Build order
1. **Rules on paper.** Income per user, server capacity, costs, one alarm. One small spreadsheet.
2. **Grey-box prototype.** One room, one server, one incident (overload). Plain cubes, no art.
3. **Play test with 5 people.** Gate: do they want another round after the siren? If not, fix the siren before adding anything.
4. **Second and third incident.** Bad release, then breach.
5. **Everything else.**

## Parked until step 3 passes
- Silicon Valley map with many buildings
- Buying and selling companies
- Full departments and hierarchy
- Multiplayer, characters, story, shop, ads

## Naming and map
Use an invented valley and invented company names. Real company logos and offices bring trademark risk and add nothing to the first version.

## Sources
- Four golden signals: https://clickhouse.com/resources/engineering/golden-signals
- DORA metrics and their history: https://dora.dev/guides/dora-metrics/history/
- Incident management at Google: https://sre.google/sre-book/incident-response/
