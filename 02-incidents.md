# Incidents: real problems and real fixes

"What the player sees" is draft design. Fixes are standard engineering practice; linked sources cover the main ones.

| # | Siren | What the player sees | Fast fix | Lasting fix | Common mistake |
|---|---|---|---|---|---|
| 1 | Overload | Queue out of the door, app servers red | Drop or limit extra requests, add a server behind the load balancer | Autoscaling, caching, load tests | Letting every user retry at once, which adds more load |
| 2 | Database bottleneck | App servers calm, database red | Cache hot reads, stop the slow query | Indexes, read replica | Adding app servers, which sends the database even more work |
| 3 | Bad release | Errors jump right after an update | Roll back | Blue/green or canary releases, automated tests | Debugging live while users keep failing |
| 4 | Network failure | Servers healthy, nobody arrives | Send traffic over the second path or zone | Two zones, spare links, health checks | Rebooting healthy servers |
| 5 | DDoS | Huge crowd, no one buys | Filter and rate limit at the edge | CDN, web application firewall, origin hidden from the internet | Scaling up to serve the bots and paying for it |
| 6 | Breach | A stranger in the server room | Isolate the machine, revoke and rotate keys | Patching, least privilege, MFA, private subnets, tested offline backups | Wiping the machine before saving evidence |

## Three corrections to the first idea
**Traffic problem -> "build distributed services".** Not the first move. The usual ladder is: bigger server -> cache -> several copies behind a load balancer -> read replicas and queues -> only then split into services. Splitting early adds network failures and extra work. Good for the game: it gives a natural upgrade path.

**Bad update -> "build blue/green".** Blue/green has to exist *before* the release. During the incident the action is a rollback. With blue/green the old version is still running, so rollback is a traffic switch. The price is paying for two environments. In a rolling deployment, rollback means rolling out the old version again, which is slower.

**Hacker -> "secure private network".** A private network is prevention. Once someone is inside, the job is contain, remove, recover. Also, "hacker" is two different incidents: a flood from outside (5) and an intruder inside (6). The fixes are not the same.

## Facts worth using
- Verizon's 2026 breach report: exploiting unpatched vulnerabilities was the top way in, at 31% of breaches. Stolen credentials were 13%, phishing 16%. So **patching** should be a real upgrade in the game.
- Same report: ransomware was involved in 48% of breaches, and the median time to fully patch was 43 days.
- NIST's current incident guide (SP 800-61 Rev. 3, April 2025) uses **Detect -> Respond -> Recover**. That can be the three phases of a security level.
- Google's SRE book names overload as the most common cause of cascading failure: one copy dies, the others take its load, then they die too. This is a strong visual for the game.
- Google advises retries with exponential backoff plus random jitter, because naive retries amplify the load.

## Incident roles (later hires)
| Role | Job in real life | In the game (draft) |
|---|---|---|
| Incident commander | Coordinates, decides, does not debug | Slows the siren timer |
| Operations lead | The one group changing the system | Player, then a hired SRE |
| Communications lead | Keeps customers and bosses informed | Users leave more slowly |

## Sources
- Overload and cascading failures: https://sre.google/sre-book/addressing-cascading-failures/
- Retries, backoff, load shedding: https://sre.google/sre-book/service-best-practices/
- Blue/green on AWS: https://docs.aws.amazon.com/whitepapers/latest/introduction-devops-aws/deployment-strategies.html
- Rollback speed, rolling vs blue/green: https://thenewstack.io/?p=22844108
- Reducing attack surface, private subnets: https://aws.amazon.com/blogs/security/how-to-help-prepare-for-ddos-attacks-by-reducing-your-attack-surface/
- Verizon DBIR 2026: https://www.verizon.com/about/news/breach-industry-wide-dbir-finds
- DBIR details: https://www.scworld.com/news/verizon-dbir-2026-vulnerability-exploits-top-initial-access-as-patching-coverage-falls and https://www.securityweek.com/verizon-dbir-2026-vulnerability-exploitation-overtakes-credential-theft-as-top-breach-vector/
- Ransomware share: https://fortra.com/blog/defenders-fall-behind-ai-rewrites-rules-data-breach
- NIST SP 800-61r3: https://csrc.nist.gov/projects/incident-response
- Incident roles: https://sre.google/workbook/incident-response/
