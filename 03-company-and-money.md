# Company, people and money

## Growth stages (draft)
| | Garage | Small team | Startup | Scale-up | Enterprise |
|---|---|---|---|---|---|
| Servers | One server runs everything | Database on its own server, backups, monitoring | Load balancer, 2-3 app servers, cache | CDN, autoscaling, replicas, queue, blue/green | Two regions, internal platform |
| People | Founder does everything | 2 developers | First DevOps, support, sales | SRE on call, security, HR, finance | CTO, CISO, CFO, many teams |
| First siren | Server full | Database slow | Bad release | Traffic spike, DDoS | Breach, region outage |
| Money | First paying users | Monthly subscriptions | Outside investment | Bigger contracts, uptime promises | Buy, merge or sell |

## Hierarchy
CEO / founder
- **CTO:** developers, QA, DevOps and SRE, network and cloud
- **CISO:** security engineers, SOC analysts, compliance
- **Revenue head (CRO):** sales, marketing
- **COO:** customer support, HR, office and facilities
- **CFO:** finance, legal, purchasing

Small companies do not have all of these. One person holds several jobs, and the roles split as the company grows. That is the progression. Reporting lines vary; the CISO, for example, may report to the CTO, the CEO or others.

## Four team types (Team Topologies)
- **Stream-aligned:** builds and runs one product. Most teams are this.
- **Platform:** gives other teams shared tools and infrastructure. DevOps work often lives here.
- **Enabling:** coaches others in missing skills.
- **Complicated-subsystem:** deep specialists on one hard part.

## What each hire does (draft)
Each hire removes one chore, as staff do in Pizza Ready.
| Hire | Chore removed |
|---|---|
| Support agent | Calms waiting users |
| Developer | Ships features, so more users come, and more releases can fail |
| SRE on call | Handles small sirens alone |
| Security engineer | Patches on a schedule |
| Sales | Brings bigger customers who expect more uptime |

## Where the money goes (sourced)
Median share of yearly recurring revenue, private B2B SaaS companies, SaaS Capital 2026:

| Cost | Share |
|---|---|
| R&D (building the product) | 22% |
| Selling | 15% |
| General and admin | 15% |
| Customer support and success | 9% |
| Marketing | 8% |
| Hosting | 5% |
| Professional services | 5% |
| DevOps | 4% |
| Other cost of revenue | 3% |

These are separate medians, so they do not add up to a real company's total. Total median spend was 96% for bootstrapped companies and 101% for equity-backed ones.

**Lesson for the game:** servers are cheap and people are expensive. Most games of this type make hardware the main cost. Making salaries the hard choice is both more accurate and different.

## Selling and buying
- One 2026 benchmark report puts private SaaS sales at about 3.8x yearly revenue. A sell button of "about 4x yearly revenue, less for a bad uptime record" is a fair start.
- Buying a company should also bring its old, messy systems. That creates new sirens, which is realistic.
- Revenue per employee is about $130K a year in companies under $5M, from the same report. Useful for sizing the staff.

## Uptime in plain numbers (arithmetic, 30-day month)
| Promise | Allowed downtime |
|---|---|
| 99% | 7 h 12 min |
| 99.9% | 43 min 12 s |
| 99.99% | 4 min 19 s |

Use as contract tiers: better promise, better pay, less room for sirens.

## Sources
- SaaS Capital spending benchmarks 2026: https://www.saas-capital.com/blog-posts/spending-benchmarks/
- SaaS multiples and revenue per employee: https://saasrise.com/blog/saas-benchmark-report-2026
- Team types: https://www.atlassian.com/devops/frameworks/team-topologies
