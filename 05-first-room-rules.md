# First room: rules (draft 2, 27 Dec 2026)

One room, one server, one siren (overload). One round = **3 minutes**.

Changed from draft 1: the player had nothing to do before the siren, and 4 minutes was longer than a typical mobile session. Now the player carries requests by hand first, and *causes* the overload by buying growth.

One figure on screen = 10 users. This keeps the crowd readable and light on cheap phones.

## Numbers
| Thing | Value |
|---|---|
| Figures arriving | 1 every 2 s at the start, 0.8 per s after the cable, then +0.1 every 4 s after the ad sign, up to 1.8 per s |
| Carrying by hand | 3 requests per trip, about 5 s per round trip |
| Network cable | $40. Requests now travel alone. One server handles 1 figure per s |
| Status lights | $60. Shows slow, busy, failing, full |
| Ad sign | $80. More users come |
| Income | $5 per served figure |
| Running cost | $1 per s per server, after the cable |
| Patience | A figure leaves after 12 s |
| Reputation | Starts at 100. Minus 5 per lost figure, plus 0.5 per served figure |
| Siren | 10 figures waiting |
| Rate limiter | Free. Keeps the line at 6, politely turns the rest away |
| Load balancer + second server | $60 + $80. The server alone does nothing |

## End of round
- Reputation reaches 0: the company closes. Restart from the siren, not from the beginning.
- Star 1: survive. Star 2: calm within 45 s of the siren. Star 3: lose 5 figures or fewer.

## Simulated rounds
| Player | Siren | Calm again | Lost | Reputation | Money | Stars |
|---|---|---|---|---|---|---|
| Does nothing | 1:37 | never | 61 | 0 | $411 | closed |
| Second server only, no load balancer | 1:37 | never | 61 | 0 | $258 | closed |
| Limiter after 8 s only | 1:37 | never | 5 | 100 | $411 | 2 |
| **Limiter after 8 s, full fix after 25 s** | 1:37 | 2:15 | 5 | 100 | $498 | **3** |
| No limiter, full fix after 25 s | 1:37 | never fully | 9 | 100 | $528 | 1 |
| Slow: limiter 25 s, full fix 50 s | 1:37 | 2:41 | 20 | 48 | $413 | 1 |

The simulation proves the rules are fair. It does not prove the game is fun.
