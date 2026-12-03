# People & Organization

Who's who at B-Stock: the org structure, cross-system identities, domain experts, service gatekeepers, and recurring meetings. Use this to answer questions like "who should I ask about X", "which team is Y on", "who gates access to Z", and to seed cross-platform catch-ups ("summarize my recent collaboration with Mary" → grab her IDs here, then sweep Slack/Jira/GitLab with them).

> **Access pattern**: this file is ~15k tokens. If you are a primary/orchestrating agent, don't read it whole — send an explorer sub-agent (or a targeted grep) to pull just the relevant slice. If you ARE that sub-agent: return only what was asked for, and if anything here contradicts what you observe live in Slack/Jira/GitLab, report the discrepancy so the file gets corrected (see SKILL.md's standing order).

**This is a living document.** Amend it freely: when you learn a new stable ID, a person's role, who owns a service, or who the expert on a domain is — add it here. When reality contradicts this file, verify against the source system and correct the file. Two kinds of content coexist, treat them differently:

- **Stable caches** (Slack/GitLab/Jira IDs, emails, DM channel IDs): safe to rely on; verify only on visible failure.
- **Snapshots** (titles, team membership, current projects, "recent interaction" notes): dated where possible; presume drift after a few months. Refresh via live lookup when a decision hinges on one.

Verification recipes: `slack_search_users` (returns title + email + timezone), `GITLAB_HOST=gitlab.bstock.io glab api "users?search=<term>"`, `jira-api GET '/rest/api/3/user/search?query=<name-or-email>'`. **Email is the reliable join key across systems.** For "recent interactions with person X", use the sync-since-cursor recipe in `slack-workflow.md` (`with:<@UID>` scoped to `im,mpim`, plus `from:<@UID>`), Jira JQL on their accountId, and `glab` MR activity on their GitLab username.

Bulk research for this file was done 2026-07-24 (Slack + Jira + Confluence sweeps); undated claims below are as of then.

**Org-chart snapshot & refresh directive:** formal reporting lines and official titles below come from a Pingboard (now "Workleap Pingboard") org-chart PDF **exported 2026-07-24**. There is no live API access, so this data rots as people join/leave/get promoted. **If that snapshot is more than ~a quarter old, ask Mike to re-export** (`b-stock.pingboard.com/org_chart` → Download & Print → PDF with reporting chains) and reconcile this file against it. A quarterly repeating reminder also lives in Mike's Things (B-Stock area).

## Quick routing — who to ask / who gates what

| Service / decision | Go to | Notes |
|---|---|---|
| Google Analytics (admin, access) | **Mary Gutierrez** | granted Mike GA admin 2026-07-24; previous owner Ryan Jenkins (departed) |
| Google Tag Manager | **Mike himself** (admin) | inherited from Ryan Jenkins; no Confluence-documented process |
| Google Search Console | **Mike (Owner)** + **Mary Gutierrez (Owner)** — granted 2026-07-29 by **Steve Solter of the DOM agency** (= directom.com, who held the access after Ryan Jenkins left) | resolved in `#campfire-dom` C0APT7X1R1Q thread p1785263050975809; GA/GTM admin does NOT carry over — every Google product has its own per-property ACL; GSC roles are Owner/Full/Restricted, only OWNERS can add users. Full user roster (UI screenshot 2026-07-29): Owners = cansu@/dana@/domteam@directom.com, Mary, Mike; Restricted = James Han + Louies Tam (internal — quietly had access all along, never surfaced in Slack) + jonathan@directom.com + **Nate Patel** (added 2026-07-29, closing Helen's request; ~~Nate~~ **departed 2026-09-30** — access-cleanup candidate); Full = seo@eyefulmedia.com (**Eyeful Media — a second external agency, plausibly the legacy SEO agency Ryan managed; relationship status unknown, cleanup candidate**). Campfire (Tim Foster) has NO access; Jon Paul/IT disclaimed it (not Workspace-managed). ⚠️ B-Stock owners are likely delegated, not verified — site VERIFICATION presumably rests with a directom.com account; if DOM's engagement ends and verification lapses, delegated access unravels; durable fix: DNS TXT in Cloudflare via DevOps, or Mike's GTM-publish-rights verification path |
| LaunchDarkly — flag flips (buyer product) | **Jeremy Walton** (PM) | gives the product go-ahead ("you've got my okay") |
| LaunchDarkly — flag hygiene/retirement | **Mary Gutierrez**; buyer-pod flag process owned by Alexandra Ash | questions → `#feature-flags-launchdarkly` |
| LaunchDarkly — access | `#feature-flags-launchdarkly` channel | no formal ticket process documented; Evizi QA credentials went through Justin James |
| Cloudflare (WAF, bot challenges, Turnstile) | **Parvinder Bhasin** | offers day-or-night phone escalation |
| GitLab accounts & tier/licensing decisions | accounts: manager emails `devops@bstock.com` · spend: **Parvinder Bhasin** | |
| GitLab CI changes (`common/ci`, `ci-tools`, `ci-catalog`) | authored mostly by **Orest Stetsiak** → FE-side approval from **Mike** or **Anthony Lombardo** | ~~Joe Spandrusyszyn~~ (**departed 2026-11-30**) was the other approver. Live rules 2026-12-03: `ci-tools` (821) and `ci-catalog` (1040) each need 1 of `ci-team` (Anthony, Mike; Joe still listed but blocked) + 1 of devops (Orest, Parvinder, David Chan); `common/ci` (685) is any-member (2). **On an MR Mike authors in `ci-tools`/`ci-catalog`, Anthony is the only person who can clear `ci-team`** (unless author approval is enabled there — unverified, the approvals-settings API is 403 for Mike) |
| Datadog | auto-granted via `dev@bstock.com` list; escalation **Parvinder/Orest** | |
| Releases, patches, deployment manifests | ~~Susan Oakes~~ (**RIF 2026-08-25**) → **owner TBD**; colleagues expect Sohil Sethi to absorb it (unconfirmed) | Until confirmed, route manifest/patch-release questions to Sohil + Justin James |
| QA cycle start, hotfix/patch scheduling | **Sohil Sethi** | wants Jira IDs + service/version pairs |
| QA priority / release-blocking bug calls | **Sohil Sethi**, **James Han**, ~~Susan Oakes~~ (**RIF 2026-08-25**) | James makes the "does this block the release" call |
| QA automation (repos, confidence dashboard) | **Anthony Lombardo** | owns `qa/quality-live-portal`, `automation.bstock-qa.com/confidence` |
| AI Code Reviewer bot | **Patrick Spracklen** (owner), **Anthony Lombardo** (first-line debug) | |
| AI subscriptions / token budgets (Claude, OpenAI) | **Ken Shum**, with Mary Gutierrez + Patrick Spracklen | Ken administers OpenAI org billing |
| Jira permissions, app-level roles, prod service accounts | **David Chan** | per Justin James: "See David Chan for a production service account" |
| Data model / service boundaries / schema changes | ~~Damien Jones~~ (**RIF 2026-08-25**; role eliminated) → **tech leads, specifically Al Veitas + Alvaro** (Ken Shum in `#3mp_product_eng`, 2026-08-25: they "had volunteered in the past to solve our Architect decisions bottleneck") | Damien's canonical positions still stand until overruled: `listing_id`, not `auction_id` |
| Contracts service | ~~Waldemar "Waldek" Dziubek~~ (**departed 2026-09-18**) → **owner TBD**; route to **Al Veitas** (his manager) | Waldek left a KT doc: "3MP Listings, Contracts, MAO Knowledge Transfer" — [`3MP-Listings-Contracts-and-MAO.html`](https://bstocksolutions.slack.com/files/U065SDTU138/F0C2QSRCUUC/3mp-listings-contracts-and-mao.html) (Slack file `F0C2QSRCUUC`, posted by Al in `#team-seller-pod` 2026-09-17); no successor named as of 2026-10-07 |
| FE architecture / DX direction | **Mike + Paul Robertson** (the senior-most FE engineers; per Mike 2026-12-03) | previously ~~Joe Spandrusyszyn~~ (Principal SWE, **resigned, last day 2026-11-30**). Wider discussion still goes through `#fe-guild` |
| Tech-debt backlog (Optimization Cabal; Hopper `GLO-596`, was Jira GLOB-1987) | **Paul Robertson + Mike** (curators; Mike per his own correction 2026-12-03) | co-curator ~~Joe Spandrusyszyn~~ **departed 2026-11-30** |
| agent-skills repo / ai-guild meeting | **Paul Robertson** (Mike is backup host) | |
| Product copy sign-off, shipping-vendor decisions | **Sarah Xu** (PM) | e.g. passed on Shippo 2026-07-23 |
| UX / design-system sign-off | **Fred Leung** (design), impl. **Helen Foutch** | |
| Figma access | **Vajira Nissanka** | |
| NetSuite user/role admin (logins, roles, SB1 sandbox seats) | **Long Phan** (Finance); sponsor via Alvaro. DevOps (DEVOPS-1752) and IT/PS (PS-2624) explicitly do NOT administer NetSuite | verified 2026-10-06; engineering NetSuite SMEs: Alvaro, Justin James (RESTlet deploys), Alex Garcia (`#erp-restlet-monitor`), Joe Ellis |
| IT: hardware, Cylance, SaaS provisioning, Zoom accounts | **Francky Jabson** (IT Administrator) via [IT service desk portal 15](https://bstock.atlassian.net/servicedesk/customer/portal/15); escalation **Parvinder Bhasin**. ~~Jon Paul Hutchins~~ (**RIF 2026-10-06**) | app dependencies are NOT IT — those go to `#tech-general` (Jon Paul's scope limit; presume it carries over). Francky's Jira service-desk agent assignment is unverified (servicedesk API 401 for Mike's token, 2026-10-07) |
| Confluence **EN (Engineering) space admins** (page ownership transfers, space permissions) | Ken Shum, David Chan, Alex Cadalso, ~~**Jon Paul Hutchins**~~ (**RIF 2026-10-06**), James Han, Parvinder Bhasin, Mary Gutierrez, **Mike** (+ `TechOps Integration` and `managedsercicesttn` service accounts) | snapshot 2026-07-24 from Space details; **Mike was granted Confluence admin 2026-07-28 by Jon Paul** and can now self-serve page-owner changes (did so for both guild pages). Whether Francky Jabson (Jon Paul's IT successor) is an EN space admin is unverified (2026-10-07) |
| Slack workspace admin (channel settings, external access, user deactivation) | **Francky Jabson** / **Parvinder Bhasin** / **David Chan** / **Ken Shum** (admins); owners Howard Rosenberg, Jon DeMeo, Parvinder | verified 2026-10-07 via Slack users.list; Francky drove the 2026-09-17 external-access change (on hold — see his dossier) |
| Prod SSH (Teleport), CAS, DSK | `techsupport@bstock.com` or `devops@bstock.com` | |
| Error tracking / exception telemetry | **Datadog** (see Datadog row) | B-Stock does **not** use Sentry — Datadog covers it; any Sentry references (stale 2018/2021 Confluence pages) are historical |
| GA4 offline events / Campfire program | **Aziz Vahora** (internal program owner), **Tim Foster** (Campfire, external) | |
| Escalation on anything DevOps | Escalation Matrix: [TO space](https://bstock.atlassian.net/wiki/spaces/TO/pages/2729246813) | Parvinder (mgmt), David Chan + Orest (3MP/SRE), Anmol Anand/Nihit Jain (India hours) |

## Official org chart (Pingboard snapshot 2026-07-24)

Company-wide: **239 people**, everything stems from **Marcus Shen — CEO**. His 10 direct reports: Eric Moriarty (VP Account Expansion), Ryan Norton (Director Account Expansion), Kate Francis (Mgr Sales), Robert Iaria (VP Client Solutions & Logistics), Sean Cleland (VP Mobile), Kenny Fung (VP Strategy & Biz Ops), John Dokoza (VP Finance), **Kenneth "Ken" Shum (VP Engineering)**, Michelle Vazquez (VP Client Operations), ~~Kylee Hall~~ (VP Marketing & CS — **departed 2026-08-21**, voluntary-style exit with handoff; Customer Service sat under her via Gary Fewkes). Full company transcription available on request (Mike keeps the PDF at `~/Downloads/org-chart.pdf`).

**Engineering department (62 people) — Ken Shum's 13 direct reports and their subtrees:**

- **Parvinder Bhasin — Director, DevOps** → David Chan (Senior Site Reliability Engineer), ~~Jon Hutchins (Solutions Engineer)~~ (**RIF 2026-10-06**), Orest Stetsiak (Senior DevOps Engineer); **Francky Jabson** (IT Administrator — joined ~Sep 2026, after this export; reporting line to Parvinder unconfirmed)
- ~~**Damien Jones — Enterprise Architect**~~ (**RIF 2026-08-25** — role eliminated; architecture decisions now go to tech leads / Al + Alvaro)
- **Algirdas "Al" Veitas — Senior Director, Engineering** (Seller Pod) → ~~Waldemar Dziubek (Senior React Engineer)~~ (**departed 2026-09-18**), Mike Ruth (Backend Engineering Lead, "3MP - Inventory Engineering"), ~~Joseph Spandrusyszyn (Principal Software Engineer)~~ (**departed 2026-11-30**), Connor Finley (Software Engineering Lead)
- **Yang Luan — Senior Group Product Manager** (heads ALL of Product & UX Design) → Sarah Xu (Senior PM), Fred Leung (Senior UX Designer), Alyssa Shum (Associate Product Designer), Anushka Jain (Senior Product Designer), Amara Mir (UX Researcher), **Austin Jones (Senior Product Manager, Payments)**
- **Jeremy Walton — Director, Product Buyer Experience & Growth** → Geethika Kilaru (Senior PM — a PM, not an engineer)
- **Azizahmed "Aziz" Vahora — Senior Director, Data Engineering** → Justin Spracklen† (Senior Data Engineer), ~~**Jeroen "Jay" Hormes (Director, Analytics)**~~ (**RIF 2026-08-25**; his 6 analysts presumably roll up to Aziz — unconfirmed) → Kyle Magner, Stanley Ho, Sriram Sridhar (Senior Data Analysts), Arran Wass-Little, Swara Gandhi, Malachy McGovern (Data Analysts)
- **Data Analytics group reporting straight to Ken**: Louies Tam (Data Scientist II), Gavin Lang (Jr SWE Data), Mark Ma (Staff Data Engineer), Harish Deepak Verlekar (Senior Data Scientist II)
- **Mary Gutierrez — Director, Engineering** → Alexandra Ash (Senior SWE, "3MP - Shipments Engineering"), Cole Allan, Michael Feldman (Senior SWE), Yury Herlovich (Senior SWE), Helen Foutch, Eric Chu (Senior SWE React), ~~Bryan Lopez (Senior SWE React)~~ (**RIF 2026-08-25**; hired ~Apr 2026)
- **Alvaro Ferreira — Director, Engineering** → Joseph "Joe" Ellis (Senior SWE), Javier Garcia Godinez† (Software Engineering Lead — almost certainly "Alex Garcia"), **James Han (Senior Engineering Manager)** → Timothy Tate (Backend Engineering Lead), Jorge Castillo (Senior SWE React), Patrick Fisher (Senior SWE React); ~~Cy Kong (React Engineer)~~ (**departed 2026-08-25**, see dossier), **Michael "Mike" Greiling (Staff Software Engineer)**, **Sohil Sethi (Manager, QA Engineering)** → Olga Chmikhun, ~~Gavin Grooms~~ (**RIF 2026-08-25**), Sviatlana "Lana" Kukharchyk (QA Engineers), Daria Kazhybay (SWE, QA)
- **Justin James — Senior Director, Engineering** → Acker Apple (SWE, "3MP - Payments Engineering"), Kai DiRamio (SWE), **Homer "Paul" Robertson (Staff Software Engineer)**, one unnamed card† ("3MP - Orders Engineering", SWE Node.js Microservices), Ary Baldioceda (SWE), ~~**Susan Oakes (Technical Project Manager)**~~ (**RIF 2026-08-25**)

† = see "chart anomalies" below.

**Reporting lines vs. pods are cross-cutting — don't conflate them.** Examples: Joe Spandrusyszyn (departed 2026-11-30) and Waldek (departed 2026-09-18) reported to Al and were **Seller pod, NOT Foundations** (Mike confirmed 2026-07-24 — they never attended Foundations meetings), even though Joe S operated as the org-wide FE authority and Waldek was the contracts-service SME whom Foundations folks consulted; James Han reports to Alvaro (Foundations) but he and his reports (Jorge, Patrick Fisher) do Buyer-pod work; QA (Sohil's team) reports through Alvaro but serves all pods; all PMs and designers report through Yang or Jeremy, not through the pod EMs. Use the chart for "who is someone's manager"; use the pod table below for "who works on what".

**Aliases — printed/legal name vs. colloquial** (note new ones here whenever spotted):

| Goes by | Printed in Pingboard | Notes |
|---|---|---|
| Paul Robertson | **Homer Robertson** | news to Mike (2026-07-24); per the card-vs-bio pattern below, Homer is presumably his legal first name — never call him Homer |
| Al Veitas | Algirdas Veitas | |
| Ken Shum | Kenneth Shum | |
| Aziz Vahora | Azizahmed Vahora | |
| Joe Ellis / Joe Spandrusyszyn | Joseph … | |
| Jay Hormes | Jeroen Hormes | Slack `jay@bstock.com`, title "Analytics" — was Director, Analytics under Aziz. **Departed in the 2026-08-25 RIF** |
| Lana Kukharchyk | Sviatlana Kukharchyk | goes by Lana/Svetlana; bio panel says "Lana" |
| Alex Garcia | Javier Garcia Godinez | **confirmed by Mike 2026-07-24** |
| Patrick Spracklen | **Justin Spracklen** | **confirmed same person** (Mike 2026-07-24): the card prints "Justin" but his profile bio says Patrick |
| Tim Tate | Timothy Tate | |
| Mike Talimonchuk | Mykhailo Talimonchuk | contractor; NOT in Pingboard |

Pattern (verified on Patrick and Lana, 2026-07-24): **Pingboard org-chart cards print the legal name; clicking through to the profile bio shows the preferred/go-by name.** When a chart name looks unfamiliar, assume legal-vs-preferred before assuming a different person.

**Chart anomalies / people missing from Pingboard:** the export appears to cover **employees only — contractors and vendor staff are absent**. Missing despite being active in Slack/GitLab: Anthony Lombardo (QA automation contractor), Volodymyr Kelembet, Igor Shkulipa, Michael Ilchuk, Mykhailo Talimonchuk, Andrii Prasolov, Josh Mozley, Umesh Balasubramaniam, ~~Shivam Bandral~~ (departed 2026-09-01), Ashish Tulsankar, Amit Negi, Sachin Jagtap, Calvin La, Nihit Jain, Anmol Anand, all Evizi QA (below). The Jun-2025 Confluence roster explicitly tags several of these "Contractor" (Talimonchuk, Ilchuk, Andrii, Josh Mozley, Umesh, ~~Shivam~~, Nihit, Anmol). Daehee Kim (Director Data Engineering on the 2025 roster) is also absent from the chart — possibly departed, with Aziz now holding that org (unconfirmed).

## Org structure — pods (working teams)

**VP of Engineering: Ken Shum.** With **Yang Luan**, drives the AI-automation-workflow and velocity push of recent quarters. Velocity = closed story points over time; there are quarterly team and individual targets, and (per Mike's read — hedged, not official policy) it is likely the high-level metric many engineers are judged on.

Product work is divided into three **pods** (the Jira `GLOB` Pod field has exactly these three values) that cut across the reporting lines above:

| Pod (Jira Pod value) | Eng leadership | PM | Domain boundaries (per Buyer Pod Tech Support Procedures, Confluence) |
|---|---|---|---|
| **Buyer** | **Mary Gutierrez** (Director); **James Han** (Sr. EM / team lead) | **Jeremy Walton** | accounts incl. registration, auction/bidding, documents, locations, notifications, search + saved search, some permissions |
| **Seller** | **Al Veitas** (Senior Director) | **Yang Luan** | Client Ops Portal (COPS), Seller Portal, Listings, Ingestion |
| **Payment and Foundations** (Mike's pod) | **Justin James** (Sr Director) + **Alvaro Ferreira** (Director — Mike's manager) | **Austin Jones** for Payments; **Sarah Xu** for Foundations-adjacent parcel and migration work | shipment, payment, orders, disputes, bridge, CS Portal, contracts |

**Since 2026-12-01 work is tracked in Hopper, where pod is the per-item `pod_key` (`foundations`, `buyer`, `seller`, `data`, `devops`, `xltr`) and the old Jira projects were imported as `fp`, `bp`, `sp`, `glob`, `bugs`, `devops`, `qa` and others; see `hopper-workflow.md`, *Old to new*. The Jira mapping that follows is historical.** **Jira project prefixes map to pods**: `FP` = Payment and Foundations stories/tasks/bugs · `BP` = Buyer pod · `SP` = Seller pod · `GLOB` = epics for all pods (Pod custom field distinguishes) · `SPR` = legacy Team Sprinters (historical). Non-pod projects: `BUGS` (cross-pod bug intake), `PS` (Platform Support), `DEVOPS`, `QA`, `DET` (Data Engineering), `UXD` (design), `XLTR` (CrossListr). A person's recent FP/BP/SP assignment history is the fastest way to place them in a pod.


## Engineering headcount (snapshot 2026-10-08)

Back-pocket numbers for "how big is engineering?". Method: Pingboard employee export (2026-07-24, 62 in Ken Shum's org) adjusted for departures/joins verified via Slack `deleted` flags, plus contractors/vendors counted from GitLab MR authorship in the trailing 90 days (they are absent from Pingboard). Company-wide Pingboard was **239 employees** on 2026-07-24; ~25 employee deactivations since (two RIFs + attrition) and few known hires put it at roughly **215** now (±5; hires outside engineering are not tracked here).

| Bucket | End of May 2026 | Now (2026-10-08) | Who changed |
|---|---|---|---|
| Engineering managers/directors (manage people who write code: Ken, Al, Mary, Alvaro, Justin, James Han, Sohil) | 7 | 7 | — |
| Other org leaders in Ken's tree (Parvinder, Aziz, Jay Hormes, Yang, Jeremy) | 5 | 4 | −Jay Hormes (RIF 08-25) |
| Software engineers, employees (product code) | 23 | 20 | −Cy Kong, −Bryan Lopez (RIF 08-25), −Waldek (resigned 09-18) |
| Software engineers, contractors (active MR authors) | 16 | 14 | −Shivam Bandral (09-01), −Nate Patel (09-30); roster: Volodymyr Kelembet, Igor Shkulipa, Michael Ilchuk, Mykhailo Talimonchuk, Andrii Prasolov, Josh Mozley, Umesh Balasubramaniam, Ashish Tulsankar, Calvin La, Kyryl Oliinyk (since 2026-02), Serhii Ovcharenko (2026-02), Danylo Dzheniuk (2026-03), Kateryna Konovalova (2026-05), Oleksandr Skibinskyi (2026-05) |
| Enterprise Architect | 1 | 0 | −Damien Jones (RIF 08-25) |
| QA employees (under Sohil) | 4 | 3 | −Gavin Grooms (RIF 08-25) |
| QA contractors/vendor with GitLab activity (Anthony Lombardo + Evizi: Vinh Tran, Lam Nguyen Tung, Thanh Nguyen) | 4 | 4 | — (Evizi may field more testers without GitLab activity) |
| DevOps/SRE/IT employees (David Chan, Orest, Jon Paul → Francky) | 3 | 3 | −Jon Paul Hutchins (RIF 10-06), +Francky Jabson (~09-17) |
| DevOps contractors (Nihit Jain, Anmol Anand — India hours; little GitLab activity in 2026) | 2 | 2 | — |
| Data engineering/science (write code: Mark Ma, Gavin Lang, Louies Tam, Harish Verlekar, Patrick Spracklen) | 5 | 5 | — |
| Data analysts (Kyle Magner, Stanley Ho, Sriram Sridhar, Arran Wass-Little, Swara Gandhi, Malachy McGovern) | 6 | 6 | — |
| Product/UX ICs (Sarah Xu, Fred Leung, Alyssa Shum, Anushka Jain, Amara Mir, Geethika Kilaru, + Austin Jones) | 6 | 7 | +Austin Jones (Sr PM Payments, ~2026-07-02) |
| Technical PM / release manager | 1 | 0 | −Susan Oakes (RIF 08-25) |
| **Employees in Ken's org** | **61** | **55** | 8 out, 2 in |
| **Contractors/vendors in Ken's org** | **22** | **20** | 2 out |
| **Total engineering org** | **83** | **75** | **net −8 (−10%)** |

Hand-wavy answers: "about 75 people in engineering, 55 employees plus about 20 contractors"; "about 35 engineers actually writing product code (20 employees + 14 contractors), plus 5 data folks who code"; "7 engineering managers". Already gone before May 25 (so not in the deltas): Ryan Jenkins, Daehee Kim, Terry Zhang, Santosh Chaudhari, Elias Amador. Amit Negi's GitLab is deactivated (last event 2026-02) and Sachin Jagtap has no GitLab account — neither counted as active engineering contractors even though their Slack accounts live on. Jacob Ziegler (`jziegler`) is Campfire Analytics, external — not counted. **Since this snapshot:** −Joe Spandrusyszyn (employee software engineer, 2026-11-30), which makes it 19 employee software engineers / 54 employees / 74 total if nothing else has changed (not re-verified).

## 2026-08-25 reduction in workforce (RIF)

Ken Shum announced a "reduction in workforce" in a meeting on 2026-08-25, framed around AI adoption. **No Slack announcement was ever posted**; the roster below was verified by Slack `deleted` flags (all deactivated 11:35–12:36 CDT) and GitLab `blocked` states. 6 of ~62 engineering-org employees (~10%); no contractors/vendor accounts were cut.

| Person | Was | Reported to | Tenure | Coverage after |
|---|---|---|---|---|
| Damien Jones | Enterprise Architect | Ken (direct) | ≥3 yrs | role eliminated → tech leads, Al + Alvaro (Ken, on record) |
| Cy Kong | React Engineer, Foundations | Alvaro | ≥3 yrs | in-flight work → Mike Greiling |
| Bryan Lopez | Senior SWE React, Buyer pod (home-portal dashboard/payments) | Mary | ~4.5 months (first Slack msg 2026-04-10) | TBD; orphaned home-portal !2551 (GLOB-5146) |
| Gavin Grooms | QA Engineer (Seller-pod QA, e2e automation) | Sohil → Alvaro | ~2 yrs | Daria Kazhybay presumably |
| Susan Oakes | Technical PM / release manager, SoS chair | Justin James | ≥3 yrs | TBD; expect Sohil to absorb (unconfirmed) |
| Jay Hormes | Director, Analytics (6 analysts) | Aziz | ≥3 yrs | analysts presumably roll to Aziz (unconfirmed) |

Untouched orgs: Al Veitas (Seller pod), Parvinder (DevOps), Yang (Product/UX), Jeremy, Ken's direct Data Analytics group (Gavin Lang is fine — do not confuse with Grooms). Separate, unrelated-looking exits the same week: Kylee Hall (VP Marketing & CS, last day 2026-08-21, announced with a handoff that named Jay Hormes as a successor) and Anthony Anachuna (sales/BDR, deactivated 2026-08-24, ~3 weeks tenure).

Rules of thumb after this: treat any Jira assignee / GitLab reviewer / Slack @-mention of the six as an orphan needing a new owner; for release-manifest questions go to Sohil + Justin; for data-model decisions go to Al + Alvaro; Damien's `listing_id`-canonical position stands until a tech lead says otherwise.

## 2026-10-06 reduction in workforce (RIF)

A second reduction in workforce hit on 2026-10-06. **No Slack announcement was posted anywhere** (same pattern as 08-25); the roster below was verified 2026-10-07 from Slack users.list `deleted`+`updated` flags (all deactivated 11:33–13:09 CDT) plus Jira `active=false`. 8 known cuts company-wide, **1 in the engineering org** (IT) — vs. 6 engineering cuts on 08-25.

| Person | Was | Reported to | Coverage after |
|---|---|---|---|
| Jon Paul Hutchins | Solutions Engineer \| Resident IT Admin (DevOps; IT service desk, endpoint compliance, Zoom/Google Workspace provisioning, Confluence EN admin) | Parvinder | **Francky Jabson** (IT Administrator, in Slack since 2026-09-17 — apparently a planned replacement rather than a role elimination; unconfirmed); escalation Parvinder |
| Jay (John IV) O'Neill | Account Manager | — | non-engineering |
| Khushi Khetwani | Client Operations Specialist | — | non-engineering |
| Bethany Sommerson | Marketing Program | — | non-engineering |
| Benny (Benito III) Menchaca | title unknown | — | non-engineering |
| Courtney Heroux | Head of Seller Demand Generation | — | non-engineering |
| Colton Bankhead | Operations Specialist | — | non-engineering |
| Briana Heinonen | Account Manager – Mobile | — | non-engineering |

Untouched (as far as observed): no other engineering-org Slack deactivations observed on 2026-10-06 — Ken Shum's dev orgs, QA, and Data all appear intact (verified by the users.list sweep; not a certainty about the whole company).

Rules of thumb after this: IT tickets still go through [service desk portal 15](https://bstock.atlassian.net/servicedesk/customer/portal/15), but expect **Francky** to pick them up (his agent assignment is unverified); don't @-mention or assign Jon Paul; **Parvinder** is the escalation; Francky's GitLab account (`francky.jabson`, 738) is still `blocked_pending_approval` as of 2026-10-07, so he can't be tagged on MRs yet. Jon Paul's escalation-matrix phone number is no longer valid.

### Other departures Aug 26 – Oct 6 2026 (not RIF)

Individual exits, not part of either RIF as far as known (dates = Slack deactivation, CDT):

- **Waldemar "Waldek" Dziubek** — 2026-09-18 17:05. Senior React Engineer, Seller pod (under Al), contracts-service SME. **Resigned — gave his own two weeks' notice (per Mike, 2026-10-08); not laid off.** Handoff: Al posted Waldek's "3MP Listings, Contracts, MAO Knowledge Transfer" doc in `#team-seller-pod` 2026-09-17 (see Departed dossier). Contracts-service owner TBD → Al. GitLab `waldemar` (450) still `active` as of 2026-10-07.
- **Nate Patel** — 2026-09-30 16:55. FE engineer, Buyer pod (wp-react with Helen Foutch), Asia/Kolkata. ~6.5-year tenure (GitLab account since 2020-04-22, originally the corp `wordpress-www` developer; Slack as `natepatelofc@gmail.com` through 2024-07, then `nate.patel@bstock.com` from 2024-07/08 — contractor-style identity, absent from Pingboard). Cause unknown: no Slack chatter, no farewell, no PTO notice; last activity 2026-09-23 (cms-portal !114 merged, BP-2986), then a week of silence before deactivation. Jira account inactive; BP-2987 reassigned to Helen, BP-1975/BP-1697/BP-1585 still assigned to him (orphans). GitLab `nate.patel` (97) still `active`.
- **Shivam Bandral** — 2026-09-01 16:22. FE contractor (Seller pod), Asia/Kolkata. GitLab `shivam.bandral` (472) still `active`.
- Non-engineering September exits: Arvind Chahal (09-04), Savanah Chavez (Senior Recruiter, 09-04), Brandi Lee (Account Manager, 09-08), Victor Tran (Buyer Account Manager, 09-18).

### Departures after Oct 6 2026

- **Joe Spandrusyszyn** — 2026-11-30 (a Monday; per Mike 2026-12-03). Principal Software Engineer, Seller pod (under Al), the org-wide FE architecture / DX authority. **Resigned with months of notice (last day agreed with Ken Shum); not laid off.** GitLab `joseph.spandrusyszyn` (332) `blocked` by 2026-12-03. FE architecture / DX direction → Mike + Paul Robertson; see the Departed dossier.

### Legacy teams → pods (the pre-pod org)

Old team names still appear in Slack history, Confluence, and muscle memory. Full rosters from the Confluence Engineering page (snapshot Jun 30 2025; roles as listed then):

- **Sprinters** (lead **Alvaro Ferreira**) → **Foundation pod** (confirmed: `#team-sprinters` topic says "Relocated to #foundation-pod"). Members: James Han (Sr. EM), Alex Garcia (Sr SWE BE), Cy Kong (SWE FE), Joe Ellis (Sr SWE BE), Volodymyr Kelembet (Sr SWE BE), Mike Greiling (Staff SWE FE), Connor Finley (Lead Integration Engineer). SME: bridge, data migration, DSK, FusionAuth/SSO, Magento, shipment/logistics, ENT microservices, finance, registration, search/Algolia. **James Han's sub-team within Sprinters**: Connor Finley, Tim Tate (BE Lead), Mike Talimonchuk (contractor) — SME: ENT integrations, Sunrise, ENT Magento, 3MP contracts. The "Sprinters standup" name survives for Alvaro's directs' Tuesday standup.
- **Mula** (aka "Moolah", lead **Justin James**) → **Foundation pod** (confirmed: `#team-mulax` topic redirect). Members: Josh Mozley (contractor), ~~Elias Amador~~ (departed before 2026-05), Acker Apple, Paul Robertson (Staff SWE), Patrick Fisher, Kai DiRamio, Ary Baldioceda. SME: Accounts Portal, disputes, GitLab pipelines, Datadog, feature flags, payments-*, pdfgen, shared `@bstock/*` libs.
- **Zero** (lead **Mary Gutierrez**) → **Buyer pod** (confirmed 2026-07-24: last-90d `BP` assignees are almost exactly the ex-Zero roster — Cole, Ilchuk, Feldman, Andrii, Alexandra, Helen — plus James Han's crew). Members: Alexandra Ash, Andrii Prasolov (FE contractor), Cole Allan, Helen Foutch, Michael Ilchuk (BE contractor), Mike Feldman, Eric Chu, **Ryan Jenkins (Principal SWE FE — departed)**, Yury Herlovich. SME: Account Portal, auth/logging libs, buyer migration, docserv, freight-forwarding UI, notification, onboarding, search, Strapi, shipment, tax exemption, TMS.
- **TBD** (lead **Al Veitas**) → **Seller pod** (confirmed 2026-07-24: last-90d `SP` assignees are the ex-TBD roster — Calvin La, Umesh, Connor, Mike Ruth, ~~Shivam~~, Joe S). Members: Mike Ruth (BE Lead), ~~Santosh Chaudhari (Sr FE contractor)~~ (departed before 2026-05; Slack deactivated), Umesh Balasubramaniam (BE contractor), ~~Waldek Dziubek~~ (departed 2026-09-18), ~~Joe Spandrusyszyn (Sr Staff SWE FE)~~ (departed 2026-11-30), ~~Shivam~~ (FE contractor; departed 2026-09-01), Calvin La. SME: ingestion, inventory-lotting, listings, orders, seller migration.
- Non-pod teams unchanged through the transition: **Architecture** (Damien), **Data Engineering** (then Daehee Kim), **DevOps** (Parvinder), **PjM** (Susan).

Timeline markers: pod channels `#foundation-pod` created 2025-09-17 (by Yang Luan); Sprinters dissolved early Oct 2025; an org-wide channel-renaming wave hit 2026-06-03 (Orest archived all `#team-*-prod-errors` channels in one hour). Note `#team-buyer-pod`/`#team-seller-pod` date to 2022 and have near-org-wide membership — channel membership is NOT a reliable pod roster; use the tables above.

### Platform / non-pod functions

- **DevOps** — Parvinder Bhasin; David Chan, Orest Stetsiak, ~~Terry Zhang (Solutions Eng, Platform Support)~~ (departed before 2026-05; Slack deactivated), ~~Jon Paul Hutchins~~ (IT; **RIF 2026-10-06**), **Francky Jabson** (IT Administrator since ~2026-09-17), contractors Nihit Jain + Anmol Anand (India hours). PoC for GitLab/Datadog/GCP/MongoDB/Cloudflare/prod support.
- **Data Engineering & Analytics** — Aziz Vahora (Sr Director) with Patrick Spracklen and the Analytics org formerly under Jay (Jeroen) Hormes (****RIF 2026-08-25****; analysts' new reporting line unconfirmed): Kyle Magner (the data-export person Yang pulls in), Stanley Ho, Sriram Sridhar, Arran Wass-Little, Swara Gandhi, Malachy McGovern. Plus Ken's direct Data Analytics group: Mark Ma, Louies Tam, Gavin Lang, Harish Verlekar.
- **Architecture** — ~~Damien Jones, Enterprise Architect~~ (**RIF 2026-08-25**); role eliminated → architecture/data-model decisions go to tech leads **Al Veitas + Alvaro**.
- **Release/Program Management** — ~~Susan Oakes, Technical Project Manager (official) / "Senior Release Manager & PM" (Slack)~~ (**RIF 2026-08-25**) → **owner TBD**; route to **Sohil Sethi + Justin James** (Sohil expected to absorb, unconfirmed).
- **QA** — see next section.

### QA org & timezones (async by default)

QA reports through **Sohil Sethi (Manager, QA Engineering — Asia/Kolkata, IST)** under Alvaro, and splits into internal staff + an external Vietnam-based vendor, **Evizi**. Expect asynchronous turnaround and plan handoffs accordingly:

| Person | Slack ID | Timezone | Notes |
|---|---|---|---|
| Sohil Sethi | `U01M2C9DRS4` | Asia/Kolkata (IST) | QA manager; coordinates Evizi; relays their Vietnamese-holiday leave schedules |
| Anthony Lombardo | `U05QBEQGE0N` | America/New_York | QA automation contractor (not in Pingboard) |
| Lana (Sviatlana) Kukharchyk | `U080N3NKSFJ` | America/New_York (NY) | internal QA; loudest P0/P1 escalation voice in `#foundation-pod`; relays to Evizi; ran the FP-3505 staging verification (2026-10-01). DM `D08PH7RRRQU`. Started 2024-11-12; birthday Dec 18 |
| Olga Chmikhun | `U03LQFXEVGQ` | (unset/US-hours observed) | internal QA |
| ~~Gavin Grooms~~ | `U071R39MFV4` | — | QA Engineer under Sohil — **departed in the 2026-08-25 RIF** (GitLab `gavin.grooms` id 449, blocked) |
| Daria Kazhybay | — (resolve on demand) | — | SWE, QA (per Pingboard) |
| Anh Nguyen | `U01CAR3T074` | Asia/Bangkok (UTC+7) | **Evizi** vendor QA |
| Vinh Tran (Cong) | `U01DM5L1S69` | Asia/Bangkok | **Evizi** — "QA PM from Evizi" |
| Lam Nguyen (Tung) | `U01DY74KLNA` | Asia/Bangkok | **Evizi** vendor QA; runs the AI retests on FP tickets (comments as "AI Tested (UI&API Testing Agent)"). DM `D06B0STLB0U` (opened 2026-10-15) |
| Thanh Nguyen | `U01H5RNNKT5` | Asia/Bangkok | **Evizi** vendor QA (named "Evizi" by Justin re: LD creds) |

Evizi (Vietnam) runs much of the hands-on regression/story QA; internal QA (Lana, Olga, Anthony/automation) coordinates *with* them. Vietnamese national holidays (Hung Kings Day, Reunification Day, Labor Day, Tet…) take the whole vendor offline — Sohil announces these.

**Other notable non-US timezones** (for async expectations): Parvinder — Asia/Kolkata; ~~Shivam Bandral~~ (departed 2026-09-01), Ashish Tulsankar — Asia/Kolkata (contractor); Amit Negi (GitLab deactivated, last activity 2026-02) and Sachin Jagtap (no GitLab) — Asia/Kolkata, Slack still active but not engineering-active as of 2026-10-08; ~~Nate Patel~~ (**departed 2026-09-30**; `U07AC1M1WUX`, nate.patel@bstock.com) — Asia/Kolkata (FE engineer, Buyer-pod/wp-react work alongside Helen Foutch — auction cards, search-results pages; not in the 2026-07 Pingboard export, likely contractor; observed 2026-07-28); Volodymyr Kelembet (`U01P9BBHKBN`), Michael Ilchuk (`U010CB1S533`) — Europe/Helsinki; Igor Shkulipa (`U01MQ6BVA7L`), Mykhailo Talimonchuk (`URFLQKZ6V`), Andrii Prasolov (`U01DWA7ES3W`) — Asia/Jerusalem (Israel-based, despite Slavic names); Yury Herlovich (`U01EMLYNK5Z`) — America/Denver (US-based despite the name); Helen Holyk, Joe Dube — Europe/Amsterdam.

### CrossListr team (vendor-style, no Slack channel)

Observed 2026-10-07. Works the `crosslister` FE portal (GitLab 888) and `crosslisting` service (887); tickets in Jira `XLTR` (project lead Ken Shum, every ticket reported by Serhii). **No dedicated Slack channel exists that Mike can see** (`#startupsoft`, "BStock UKR", is a dead 2022 vendor channel), and the devs never post in public channels; reach them by DM. De-facto lead: **Serhii Ovcharenko** (`U0AG7E08G72`, serhii.ovcharenko@bstock.com, Europe/Warsaw; GitLab `serhii.ovcharenko`, developer on both repos, approves outside MRs — approved Mike's crosslister !230/!249; needs a maintainer to merge in `cloud/bfile`). Devs: **Kyryl Oliinyk** (`U0AG7RL8J5D`, Asia/Jerusalem), **Danylo Dzheniuk** (`U0AMPE7L17G`, Asia/Jerusalem), **Oleksandr Skibinskyi** (`U0B3ZDVM2SF`, Europe/Athens). QA: **Kateryna Konovalova** (`U0B302TJXPV`, Asia/Jerusalem; e2e MRs). B-Stock-side contacts: **Alex Cadalso** (product, speaks for them in `#tech-general`), ~~Joe Spandrusyszyn~~ (**departed 2026-11-30**; was maintainer on both repos), Orest/David Chan/Parvinder (owners). Remaining B-Stock-side maintainers (2026-12-03): **Mary Gutierrez** on both, **Paul Robertson** on `crosslister` only; Mike is not a maintainer on either. Consumes `cloud/bfile` (Magento image service — Mary flagged it as critical; see #team-buyer-pod thread 2026-08-31).

## Meetings & rituals

- **Weekly Deck Shuffle + Optimization Cabal** (**discontinued**, per Mike 2026-12-01; kept for history) — Tuesdays 1:30–2:00pm CT. Informal tech-leads huddle: Al Veitas (de-facto chair), Alvaro, Justin James, Mary, James Han, Mike (seat inherited from Ryan Jenkins, who departed early 2026), Yang Luan sometimes. Channel: `#3mp-tactical-planning` (`C0873VC4FU2`). Content: goings-on across teams, migration timelines (AT&T AOMP, mobile), infra flare-ups, Jira workflow friction, upgrade coordination — plus nominally fielding Optimization Cabal tech-debt/perf/DX tickets to teams with bandwidth. Cancelled ~40–50% of the time (conflicts or empty agenda). Note: the **Optimization Cabal itself is a Jira board, not the meeting** — GLOB-1987, the tech-debt backlog, curated day-to-day by Paul Robertson and Mike (with Joe Spandrusyszyn until his 2026-11-30 departure); Mike also pulls from it when between priority assignments.
- **Scrum of Scrums (SoS)** — weekly Fridays, headed by ~~Susan Oakes~~ (**RIF 2026-08-25** — new SoS owner TBD, likely Sohil) with **Sohil Sethi**. Cross-team blockers and release coordination; Joe S (departed 2026-11-30) used it as the escalation lever ("so I could bring it up in Scrum of Scrums if I need to poke anybody"). Slack channel `#3mp-scrum_of_scrums` (release-timeline updates, Evizi leave notices). To surface something there: tag Sohil (and Justin James until a new release owner is named).
- **Sprinters standup** — Tuesdays; the former-Sprinters crew (Alvaro's direct reports: Mike, Joe Ellis, Alex Garcia, et al.; Cy Kong until his 2026-08-25 departure). Survives the team's Oct-2025 dissolution into Foundations.
- **FE+BE Guild meeting** — bi-weekly Tuesdays **3pm CT** from 2026-11-10 (was 11am CT); see `references/fe-guild-meeting.md` (agenda automation, Confluence notes). Channel `#fe-guild`.
- **ai-guild meeting** — co-run by Paul Robertson; Mike is the fallback host (hosted 2026-06-26). Channels `#ai-engineering`, `#mr-ai-agent-tiger-team`.
- **3MP Weekly Defect Triage** — rotating owner among the leads (Al usually), run out of `#3mp-tactical-planning`.
- **Monday cadence**: "Maker Day" + Mini-Pods on Mondays (introduced ~Jun 2026, the reason Deck Shuffle moved off Mondays); leadership `#monday-am-huddle` where Ken assigns work to directors.
- **Buyer-pod flag standup** — weekly Tuesdays, reviews/closes LaunchDarkly experiments (buyer pod process).

## Identity map — core collaborators

Stable cross-system IDs. GitLab = `gitlab.bstock.io` usernames. "—" = verified not found / n/a; `?` = not yet cached — resolve and fill in when needed. Official (Pingboard) titles where they differ from Slack are in the dossiers.

| Person | Role (snapshot) | Slack ID | Email | TZ | GitLab (id) | Jira accountId |
|---|---|---|---|---|---|---|
| Mike Greiling | Staff Software Engineer (FE), Foundations | `U065SDTU138` | mike.greiling@bstock.com | America/Chicago | `mike.greiling` (421) | `712020:102e13ca-76c4-4a0c-89e1-c9fc45369c5d` |
| Alvaro Ferreira | Director, Engineering — Mike's manager | `UPMJC0VFH` | alvaro@bstock.com | America/Los_Angeles | `alvarobstock` (15) | `5acbb67101a2012a6c31de20` |
| Justin James | Sr Director of Engineering, Foundations | `U026ZL0E858` | justinjames@bstock.com (Slack) / justin.james@bstock.com (Jira) — same inbox: Google ignores dots | America/Los_Angeles | `justinjames` (185) | `60df961fee648800689e976e` |
| Al Veitas (Algirdas) | Senior Director, Engineering — Seller pod | `U026WKB3KCM` | al@bstock.com | America/New_York | `al` (184) | `60df961f70941d006928808c` |
| Mary Gutierrez (she/her) | Director of Engineering, Buyer pod | `U0K2Y8D89` | mary@bstock.com | America/Chicago | `mary` (11) | `5acbf7ff780b8e2b9bc0a04b` |
| James Han | Sr. EM (reports to Alvaro; leads Buyer-pod work) | `U06REB92S` | james@bstock.com | America/Los_Angeles | `james` (19) | `5ade1691bda65b2df516f220` |
| Ken Shum (Kenneth) | VP of Engineering | `U02AHHMLYBH` | ken.shum@bstock.com | America/Los_Angeles | `ken.shum` (205) | `611473c4eb7aef0069620dbc` |
| Yang Luan | Senior Group Product Manager (Seller-pod PM) | `UFX01LDS4` | yang@bstock.com | America/Los_Angeles | `yang` (70) | `5c48dbed98c1ac41b4326ec7` |
| Jeremy Walton | Director, Product Buyer Experience & Growth | `U0477MYGY` | jeremy@bstock.com | America/Los_Angeles | `jeremy` (253) | `5b47d1a41f33802cd1c7f518` |
| Sarah Xu | Senior PM — 3MP parcel, seller/migrations | `U04QHRG8Q8G` | sarah@bstock.com | America/Los_Angeles | `sarah` (361) | `63ed4f0f07df05aa82766c7e` |
| Joe Spandrusyszyn — **DEPARTED 2026-11-30** | (was) Principal Software Engineer (FE), Seller pod — org-wide FE architecture / DX authority | `U049J4ALL69` | joseph.spandrusyszyn@bstock.com | America/New_York | `joseph.spandrusyszyn` (332, blocked) | `63659c17b7b39379d722512a` |
| Paul Robertson ("Homer") | Staff Software Engineer (FE), AI tooling lead | `U065LP1M6UX` | paul@bstock.com | America/Chicago | `paul` (419) | `712020:b9d94b10-920e-4d35-915b-9994724c9934` |
| Joe Ellis (Joseph) | Senior Software Engineer (BE), Foundations | `UDQ1PD1H6` | joe.ellis@bstock.com | America/New_York | `joe.ellis` (43) | `70121:46cb1856-1239-4833-b2b8-599729de54e8` |
| Acker Apple | SWE (BE, Payments) — payments-methods SME approver, Foundations (ex-Mula) | `U01DMD45AKV` | acker@bstock.com | America/New_York | `acker` (124) |  `5f9af59c8c4efd006f0f4e10` |
| Ary Baldioceda | SWE (BE) — payments-methods SME approver, Foundations (ex-Mula) | `U01LY77JWAZ` | ary@bstock.com | | `ary` (154) | |
| Igor Shkulipa | SWE (BE, contractor) — payments-methods SME approver; order-process NestJS 11/config work (GLOB-5083) | `U01MQ6BVA7L` | igor@bstock.com | | `igor` (156) | |
| Cy Kong (Cyrus) — **DEPARTED 2026-08-25** | (was) React Engineer / epic lead, Foundations | `UJBMM6K4N` | cyrus@bstock.com | America/Chicago | `Cy-Kong` (48) | `5cb8e545b01aec0e591d6c55` |
| Alex Garcia (Pingboard: Javier Garcia Godinez) | Software Engineering Lead, Logistics & Finance | `U013Y1Y4G5C` | alex.garcia@bstock.com | America/Chicago | `alex.garcia` (100) | `5ec7f4036c50620c1cb0fc61` |
| Helen Foutch | Software Engineer (FE/full-stack), Buyer pod | `U99JLJBDZ` | helen@bstock.com | America/Chicago | `helen` (16) | `5afb0999d1d9445cd3a60343` |
| Waldemar "Waldek" Dziubek — **DEPARTED 2026-09-18** | (was) Senior React Engineer, Seller pod — contracts-service expert | `U075L0TF7PS` | waldemar.dziubek@bstock.com | ? | `waldemar` (450) | `712020:c2e981c1-00fe-4b5d-ad4e-4c21d516c090` |
| Patrick Spracklen (legal "Justin") | Senior Data Engineer — AI Code Reviewer owner | `U06LH6G34DS` | patrick.spracklen@bstock.com | America/Los_Angeles (WA) | `patrick.spracklen` (435) | `712020:781c68d8-e1cb-4a50-a257-0c23935ca765` |
| Aziz Vahora (Azizahmed) | Senior Director, Data Engineering (Campfire GA4 program) | `U0B6WG6BK9A` | aziz.vahora@bstock.com | ? | `aziz.vahora` (679) | `712020:71e7cfdb-3368-4b88-9536-6e32d70576a8` |
| Damien Jones (he/him) — **DEPARTED 2026-08-25 (RIF)** | (was) Enterprise Architect | `U017YNCAP5G` | damien@bstock.com | America/New_York | `damien` (118) | `5f21dc81c9c094001c65cbd5` |
| Parvinder Bhasin | Director, DevOps (& Cybersecurity per Slack) | `U02PYTURXEH` | parvinder@bstock.com | Asia/Kolkata | `parvinder` (248) | `61b13eeed2e64c0071d5f478` |
| Orest Stetsiak | Senior DevOps Engineer | `U01DR3HGCF5` | orest@bstock.com | America/Los_Angeles | `orest` (123) | `5f9c7417c9b15a0078c56736` |
| David Chan | Senior Site Reliability Engineer (access grants) | `U016YQB317Y` | david.chan@bstock.com | America/Los_Angeles | `david.chan` (117) | `5f0f485d9d9a120029526368` |
| Susan Oakes — **DEPARTED 2026-08-25 (RIF)** | (was) Technical Project Manager (releases) | `UHBPZ9SUB` | susan@bstock.com | America/Los_Angeles | `skoakes` (55, blocked) | `5ca524d1bb353819f2b5ebac` |
| Sohil Sethi | Manager, QA Engineering | `U01M2C9DRS4` | sohil@bstock.com | Asia/Kolkata | `sohil` (152) | `60144967e3a14d0071f45c3b` |
| Anthony Lombardo | QA automation engineer | `U05QBEQGE0N` | anthony.lombardo@bstock.com | America/New_York | `anthony.lombardo` (402) | `712020:aa4eb023-2612-4f9b-bfd5-37675c2f7dbf` |
| Jon Paul Hutchins — **DEPARTED 2026-10-06 (RIF)** | (was) Solutions Engineer \| Resident IT Admin | `U01SWFMS1JA` | jonpaul@bstock.com | America/Los_Angeles | — (no GitLab) | `606600c2aee24000688b510c` (now `active=false`) |
| Francky Jabson | IT Administrator (Jon Paul's successor); Slack workspace admin | `U0BT0LV0CBV` | francky.jabson@bstock.com | America/Los_Angeles | `francky.jabson` (738, blocked_pending_approval) | `712020:dc608664-acfa-4a62-905c-7310fa54dd7e` |
| Fred Leung | Senior UX Designer (design system, parcel) | `U0A0Y5MRHSL` | frederick.leung@bstock.com | America/Los_Angeles | `frederick.leung` (626) | `712020:0accc665-be14-4f4c-9914-796fffa4d0ca` |
| Lana Kukharchyk (Sviatlana) | QA Engineer — P0/P1 escalation voice | `U080N3NKSFJ` | lana.kukharchyk@bstock.com | America/New_York | `lana.kukharchyk` (514) | `712020:a5aede86-9eee-4e87-9644-d8990734258a` |
| Volodymyr "Vova" Kelembet | Sr SWE (BE — order-process, ETL), Foundations | `U01P9BBHKBN` | volodymyr@bstock.com | Europe/Helsinki | `volodymyr` (158) | `603557b1f6ccc00070350171` |
| Tim Foster | **EXTERNAL** — Campfire Analytics (GA4 spec) | `U4W4M341X` | tfoster@campfireanalytics.com | ? | — | — |
| Jake Ziegler | **EXTERNAL** — Campfire Analytics (GTM workspaces/tags; posts GTM review asks in #bstock-campfire — noted 2026-08-19) | `U7UN28MKM` | jziegler@campfireanalytics.com | ? | — | — |

**Name disambiguation** (verify before acting on a bare first name):

- "Paul" → Paul Robertson (`U065LP1M6UX`; legal/Pingboard name **Homer Robertson**), not Paul Angeles (`U075W4W0VDX`, Asia/Chongqing tz, not in Pingboard, no GitLab/Jira activity).
- "Joe" → **Joe Ellis** (BE/parcel) for anything current. Joe Spandrusyszyn ("Joe S.", FE/tooling) **departed 2026-11-30**, so a bare "Joe" in pre-December FE/tooling/CI history usually means him. Joseph Dube (`U9B885U90`, Amsterdam) is **Director, Account Management** (Logistics org — not engineering; GitLab deactivated).
- "Sarah" → Sarah Xu (PM). Sarah Robinson (`U08MNCH285Q`, Denver) is an **Operations Specialist** in Client Operations.
- "Helen" → Helen Foutch (engineer, Buyer pod). Helen Holyk (`U02DM3XAWQ6`, UX Designer, Europe/Amsterdam, UXD project) is a different person.
- "Anthony" → Anthony Lombardo (QA automation). Anthony Campetti (`U05MCB9H34Y`) is an **Account Manager** under Don Anderson.
- "Alex" → Alex Garcia (engineer; probably "Javier Garcia Godinez" in Pingboard). `alex@bstock.com` (Slack `UCF85FWRW`) is **Alexander Cadalso — Lead Product Manager** under Kenny Fung (Strategy & Biz Ops), who does product/business-rules work on SP/XLTR. Alex Vasylyk (`alex@startupsoft.com`) is an external contractor account.
- "Ken" → Ken Shum (VP Eng). **Kenny Fung** is VP Strategy & Business Operation (a different executive). Searching Slack for "Cy" false-positives on Parvinder (matches "Cybersecurity").
- "Jay" → Jay (Jeroen) Hormes, Director of Analytics — **departed 2026-08-25 (RIF)**.
- "PB" → Parvinder Bhasin (Director, DevOps & Cybersecurity) — common initialism in speech/transcripts, e.g. Security Guild context (confirmed by Mike 2026-08-19).
- "Mike"/"Michael" is heavily overloaded: Mike Greiling, Mike Feldman (Buyer pod SWE), Mike Ruth (Backend Engineering Lead, Seller/Inventory), Mike Talimonchuk (contractor), Michael Ilchuk (contractor).
- "Susan"/"Sohil" pair on releases: Susan = release manifests/PjM; Sohil = QA cycles.

## Dossiers

Format: what they do → when to reach out → surfaces (DM channel IDs are stable caches) → dated snapshot of recent collaboration.

### Leadership

**Ken Shum — VP of Engineering** (reports to CEO Marcus Shen; 13 direct reports). Drives the AI-automation and velocity agenda; administers AI tooling spend (OpenAI org billing, Claude MAX/Team right-sizing with Mary + Patrick Spracklen); hands-on in Data Engineering (DET project: BigQuery, agentic-QA infra). Assigns work to directors in `#monday-am-huddle`. Reach out for: AI subscription/licensing needs, escalations above director level. Surfaces: DM `D096EB8KT46`; group DM with Damien + Mike `C0B849UFBPC` (GA-events backend workstream). Snapshot 2026-06-03: chased the backend GA-event meeting outcome; 2026-07-10 asked the guild for token-usage data to right-size subscriptions.

**Yang Luan — Senior Group Product Manager** — heads the entire Product & UX Design org (Sarah Xu, Fred Leung, Alyssa Shum, Anushka Jain, Amara Mir, Austin Jones report to Yang) and acts as Seller-pod PM; 3MP product leadership (Fred: "our fearless leaders", of Yang + Ken). Seller-facing data/migration escalations, marketplace-integration roadmap. Escalation pattern to anticipate: `@here` screenshot spot-checks in `#foundation-pod` ("Did we work on this?"). Rarely DMs — engage in `#3mp-migrations`, `#foundation-pod`, or group DMs. Snapshot: last direct thread with Mike Nov 2025 (disputes CSV export).

**Mary Gutierrez (she/her) — Director of Engineering, Buyer pod** (7 reports: Alexandra Ash, Cole Allan, Mike Feldman, Yury Herlovich, Helen Foutch, Eric Chu, ~~Bryan Lopez~~ (**RIF 2026-08-25**)). Gatekeeper for Google Analytics admin, LD flag retirement, Bug Triage Agent; co-manages AI budget lists with Ken. Reach out for: GA/analytics access, buyer-pod coordination, flag-removal blessings. Surfaces: DM `D06AV0BMD1U` (active), `#team-buyer-pod`, `#ai-engineering`. Snapshot 2026-07-24: granted Mike GA admin; 2026-07-21 blessed removing the Zoom-chat-widget LD flag.

**Justin James — Senior Director of Engineering, Foundations pod** (reports: Acker Apple, Kai DiRamio, Paul Robertson, Ary Baldioceda, ~~Susan Oakes~~ (**RIF 2026-08-25**), + one unnamed Orders-engineering slot). Ex-Mula lead. Deep backend/data-model authority (NetSuite POs, seller-proceeds, order amounts, AlloyDB, Canadian tax). Owns FP board 678 config; triages P0s in `#foundation-pod`; excellent router to the right owner. Reach out for: payments/orders domain questions, board/process issues, "who owns this?" routing. Surfaces: DM `D06QLD6CWBF` (low volume, high value), leads group DM `C0B6J1HQGHY`. Snapshot 2026-06-09: routed Mike — contracts → Waldek (departed 2026-09-18; contracts now → Al Veitas, owner TBD), prod service account → David Chan.

**Alvaro Ferreira — Director, Engineering; Mike's manager** (ex-Sprinters lead; reports: Joe Ellis, Alex Garcia, James Han, ~~Cy Kong~~ (**RIF 2026-08-25**), Mike, Sohil Sethi). Owns Mike's priority stack and sprint ceremony (retros, demo rotation); arbitrates priority conflicts; watches prod infra; enforces LD-flag discipline. Weekly 1:1. Reach out for: prioritization, PTO, anything blocking. Surfaces: 1:1 DM `D0664RHDF9D` (primary, terse, directive); group DM with Joe Ellis `C079FD6GZEH` (parcel/epic handoffs). When he's on PTO, Sohil is his designated contact. Snapshot 2026-06-30: rescheduling the 1:1 around Mike's PTO; BUGS-5341 merge reported; Mike pitched the Claude bug-repro-video workflow.

**Al Veitas (Algirdas) — Senior Director, Engineering, Seller pod** (Boston; reports: ~~Waldek Dziubek~~ (departed 2026-09-18 — left a contracts/listings/MAO KT doc), Mike Ruth, ~~Joe Spandrusyszyn~~ (departed 2026-11-30), Connor Finley). Ex-"TBD" team lead. Seller integrations/migrations (AT&T AOMP cutover, T-Mobile/Samsung/GameStop mobile migration, COPS, Sunrise/Magento). De-facto chair of Deck Shuffle; drives 3MP Weekly Defect Triage rotation. Runs Claude himself — posts agent-authored RCAs to `#team-seller-pod`. Reach out for: seller-pod scope, migration timelines, defect-triage. Surfaces: DM `D06DAKAMZC2`, leads group DM `C0B6J1HQGHY`, `#3mp-tactical-planning`. Snapshot 2026-05-28: seller-portal ship-to-address P0 → BUGS-5202.

**James Han — Senior Engineering Manager** (reports to Alvaro; his own reports: Tim Tate, Jorge Castillo, Patrick Fisher — who do Buyer-pod work; ex-Sprinters sub-lead for ENT integrations/Sunrise/contracts). Release-blocking bug triage and incident comms (ran the 2026-05-04 outage war room); drove the React+Next upgrade merge decision. Makes "does this block the release" calls with Susan + Sohil. Reach out for: buyer-pod release risk, incident coordination. Surfaces: DM `D0773H3LTA5` (sparse), leads group DM `C0B6J1HQGHY`, `#3mp-bug-triage-team`.

### Mike's day-to-day peers (Foundations pod + org-wide FE)

**Paul Robertson (legal name Homer Robertson) — Staff Software Engineer; the org's AI-tooling thought leader.** Reports to Justin James (ex-Mula). Owns `common/agent-skills` repo structure; co-runs ai-guild (Mike is backup host); AI code-reviewer rollout; Jest-transform perf. Heavy in `#ai-engineering`, `#mr-ai-agent-tiger-team`. Also looped in by Parvinder/Ken for Cloudflare/Turnstile bypass validation. Surfaces: DM `D0692M1E77E` (light), group DMs `C066XPKEAEN` (with Joe S, departed 2026-11-30 — dormant), `C09LDUNP1EH` (Alex Garcia, agent-skills). Snapshot 2026-06-26: agent-skills MR !79 debate; handed ai-guild hosting to Mike.

**Joe Ellis — Senior Software Engineer (BE), Boston.** Reports to Alvaro; ex-Sprinters. Mike's highest-volume backend counterpart: order-process, shipment/Shippo parcel rates, listings-summary, NetSuite item provisioning, shipping-insurance backend (GLOB-4613). Feeds Mike the FE side of parcel epics. Runs Claude for backend spelunking. Surfaces: group DMs `C079FD6GZEH` (with Alvaro), `C0BAVNNQ2GP` (with Alex Garcia + Volodymyr, parcel/Shippo), `C09JKAFSW8G` (with Cy). Snapshot 2026-06-30: flagged GLOB-4613 insurance epic entering technical review.

**Alex Garcia — Software Engineering Lead, Logistics & Finance** (Pingboard prints "Javier Garcia Godinez" — probable same person). Ex-Sprinters BE. Disputes service, ERP/NetSuite billing reliability (GLOB-4942), stuck-loads autofix, risk service. Active AI-tooling contributor (agent-skills). Surfaces: group DMs `C09LDUNP1EH` (agent-skills, with Paul R), `C0BAVNNQ2GP` (parcel), `C09R0QDRMPU` (disputes). Snapshot 2026-06-26: conceded to Mike's blocking feedback on agent-skills MR !79.

**Volodymyr "Vova" Kelembet — Sr SWE BE** (Europe/Helsinki — async). Order-process + ETL; CI validation for Orest. Ex-Sprinters; not in Pingboard (possible contractor).

**Others in the pod orbit:** Acker Apple (SWE Payments, ex-Mula), Kai DiRamio (SWE, ex-Mula), Ary Baldioceda (SWE, ex-Mula), Patrick Fisher + Jorge Castillo (Senior SWE React, under James Han — Buyer-pod work), Tim Tate (Backend Engineering Lead, under James Han), Mike Talimonchuk (contractor, Asia/Jerusalem), Connor Finley (Software Engineering Lead, now under Al/Seller), Mike Ruth (Backend Engineering Lead — Inventory, under Al).

### Buyer pod

**Jeremy Walton — Director, Product Buyer Experience & Growth** (Geethika Kilaru, Senior PM, reports to him). Buyer product: First Dibs (GLOB-4598), Hot Deal/FMV badging, LDP redesign, watchlist, marketing-tracking features. Gives product go-ahead on LD flag flips; trialing LD data-export. Surfaces: `#team-buyer-pod`, group DM `C0A966PKSJ1` (with Mary + Alvaro — OneTrust/chat-widget). Snapshot 2026-07-17: approved re-enabling a flag in soft mode.

**Helen Foutch — Software Engineer (FE/full-stack), high-velocity.** Under Mary; ex-Zero. fe-core + home-portal daily; owns big features end-to-end (Auction Close Schedule "TV Guide", GLOB-4495); design-system implementation with Fred. Alvaro held her and Paul up as the velocity exemplars (>40 pts). Surfaces: DM `D07A1MVM1EZ` (light), design-system group DM `C0B98AJA3GX` (with Fred + Alyssa Shum).

**Alexandra Ash — Senior SWE (Shipments)** — authored the Buyer Pod Tech Support Procedures and the LD flag process; owns flag-removal tickets; buyer-pod support rotation (with Mike Ruth, Yury, Eric Chu, Mike Feldman, Patrick Fisher, Jorge). **Mike Feldman, Yury Herlovich, Eric Chu, Cole Allan** (and ~~Bryan Lopez~~ (**RIF 2026-08-25**)) — Mary's engineers (see org chart above).

**Michael Ilchuk — contractor SWE, Buyer pod** (not in the Pingboard export). GitLab `michael.ilchuk` (78). Atlassian `5e20bcd41f9cb50ca7f5a412`. Owns epic GLOB-5246 (npm `min-release-age` + `min-release-age-exclude[]=@b-stock/*` rollout across three-mp repos, from the 2026-09-01 guild meeting). Snapshot 2026-09-10: epic Open, detailed per-repo checklist written, no MRs opened yet. Not to be confused with the other Mikes/Michaels (see disambiguation note above).

### DevOps / Data / QA / Release / IT / Architecture

**Parvinder Bhasin — Director, DevOps** ("& Cybersecurity" per Slack; India tz, works odd hours, offers day-or-night phone escalation). Cloudflare WAF/bot rules, GitLab tier/licensing decisions, SAST/dependency-scanning policy, GCP IAM audits. Surfaces: group DM `C0BERD4144D` (with Orest + Mike, plus Joe S until his 2026-11-30 departure — the standing CI/GitLab governance channel), `#tech-operations`. Snapshot 2026-07-02→10: SARIF/vulnerability-view work with Mike + Joe.

**Orest Stetsiak — Senior DevOps Engineer, hands-on CI operator.** GitLab upgrades, runners/job-token auth, `common/ci` pipeline config, `ci-tools`, `ci-catalog` (his `ci-tools`/`ci-catalog` MRs need a `ci-team` approval: Mike or Anthony Lombardo, since Joe S departed 2026-11-30), FusionAuth updates on dev/qa, Datadog alert triage, Helm/deploy tuning. Ran the 2026-06-03 legacy-channel retirement wave. Surfaces: DM `D069CA0P8F9` (common-ci / shipyard planning), `C0BERD4144D`, wider CI-architecture group DM `C0B6NHV3VQB` (Orest + Parvinder + ~~Joe S~~ (departed 2026-11-30) + Anthony Lombardo + David Chan + Michael Ilchuk + Mike — where the 2026-05-28 common-ci → shipyard/CI-components decision was made), `#tech-operations`, `#3mp-datadog-alerts-prod`. Created the `common/shipyard` repo (project 947) for Mike 2026-05-28; owns the CI/CD-components half of the common-ci de-vendoring (DEVOPS-3332). Snapshot 2026-09-24: `ci-catalog` now provides one generic `pipeline` component, with tooling in `ci-tools`; 31 service migration MRs remain Draft with successful latest head pipelines. He asked on Sep 22 to review both repos and discuss releasing to a few services at the Sep 24 “common-ci/catalog; next steps discussion” meeting; proposed rollout is 3 services, then 5. The older account !1055 is closed, replaced by !1071. Mike confirmed Sep 18 that the AI usage tracker can be removed. Snapshot 2026-07-10: DOCKER_AUTH_CONFIG removal verified clean.

**David Chan — Senior Site Reliability Engineer.** The access-grant person: app-level roles (granted Mike seller-admin), Jira permissions (fixed Mike's PS-project commenting), prod service accounts; also executes seller-onboarding/warehouse infra scripts (often at Susan's direction), GDPR deletions. Purely transactional DM `D067AGLBRAM` — state the request plainly. Snapshot 2026-06-10: permissions verified working after two rounds.

**Sohil Sethi — Manager, QA Engineering** (reports to Alvaro; team: Olga Chmikhun, ~~Gavin Grooms~~ (**RIF 2026-08-25**), Lana Kukharchyk, Daria Kazhybay + the Evizi vendor). The ping for QA priority: starts test cycles (wants Jira IDs + service/version pairs), assembles hotfixes, schedules patches with Susan. Alvaro's designated stand-in contact during his PTO. Also personally picks up BUGS fixes. Surfaces: DM `D098W2BV33J`, `#foundation-pod` (constant). Snapshot 2026-03-11: fast-tracked FP-632 re-review.

**Anthony Lombardo — QA automation.** Warm, jokey rapport with Mike; happy to bounce ideas off. Owns `qa/quality-live-portal`, the confidence dashboard (`automation.bstock-qa.com/confidence`), the "Atlas" contract sweeps and Agentic Tester (QA-2054); first-line debugger of the AI Code Reviewer (found the MRs-titled-"drafts" trigger bug). NOT the person for manual QA-review audits — that's Sohil's org. Not present in the Pingboard export (possibly a contractor). Surfaces: DM `D06M3CZMB6W` (frequent, casual), `#mr-ai-agent-tiger-team`. Snapshot 2026-07-21: granted Mike access to quality-live-portal.

**Patrick Spracklen — Senior Data Engineer** (under Aziz Vahora; legal first name "Justin" per Pingboard card — always use Patrick). Washington state (GMT-8); started 2024-02-26; birthday Aug 2. Owns the AI Code Reviewer bot and Claude MAX plan pooling. **THE go-to for all AI-reviewer maintenance AND behavior/enhancement requests** — not just outages (Anthony first-line debug, Patrick owner). Confirmed 2026-08-04 (guild meeting follow-up: the ask to have the reviewer suggest additional/specific human reviewers routes to him). Caution: "Patrick" alone is ambiguous with Patrick Fisher (Senior SWE React) — AI-reviewer context always means Spracklen.

**Aziz Vahora (Azizahmed) — Senior Director, Data Engineering.** Owns the data-engineering + analytics org (Patrick Spracklen; Jay Hormes's analytics team). Internal program owner for the Campfire GA4 offline-events work — coordinates external access, asks Mike to compile spec answers into stories.

**Francky Jabson — IT Administrator** (Slack title; presumably under Parvinder as Jon Paul was — unconfirmed). Took over Jon Paul Hutchins's IT duties after the 2026-10-06 RIF: IT service desk portal 15, Cylance/Arctic Wolf endpoint compliance, hardware, Delinea credentials, phishing, Zoom provisioning, Google Workspace/calendar settings, Chrome/OS patch pushes, (possibly) Confluence EN space admin — escalate to Parvinder. America/Los_Angeles. **Slack workspace admin** (one of six: owners Howard Rosenberg, Jon DeMeo, Parvinder; admins David Chan, Ken Shum, Francky — verified 2026-10-07). First visible in Slack 2026-09-17, so he overlapped Jon Paul ~3 weeks — apparently a planned replacement (unconfirmed). First act: a 2026-09-17 15:56 CDT `@here` in `#general` signed "— DevOPS" announcing restriction of external-domain access to public Slack channels "per instructions from our network security officer"; after pushback (Rob Iaria: "detrimental impact to operations with our customers") he put it on hold, and Parvinder clarified 09-17/09-18 that the setting was never enabled, the real ask is to move any channel containing non-B-Stock people to private, and the change is on hold. GitLab `francky.jabson` (738) is `blocked_pending_approval` (requested, not approved as of 2026-10-07). Unverified: reporting line, Jira service-desk agent assignment (servicedesk API 401 for Mike's token), Confluence EN admin rights.

### Design / UX / Product (all under Yang Luan except Jeremy's org)

**Fred Leung — Senior UX Designer** (reports to Yang). Design system (FP-1973/FP-2005 color+typography), platform-wide copy consistency. Fast same-day turnaround on UX review asks. Notably piloting Claude Code + Storybook MCP himself (Mike is his setup buddy). Surfaces: DM `D0A7FL9691S`, parcel-copy group DM `C0BKD5JMJSJ` (with Sarah Xu), design-system group DM `C0B98AJA3GX`. Snapshot 2026-07-23: approved/tightened the shipping-insurance disclosure copy for home-portal !2320 within the hour.

**Sarah Xu — Senior PM (3MP parcel, seller/migrations; Foundations-adjacent product work).** Owns product copy sign-off and vendor decisions (passed on Shippo 2026-07-23); sets migration cutover dates; LOE-vs-scope calls. Surfaces: group DM `C0BKD5JMJSJ` (with Fred). Snapshot 2026-07-23: closed the last open parcel-insurance copy item.

**Austin Jones — Senior Product Manager, Payments** (under Yang; in `#foundation-pod`). He is the Payments PM for the combined Payment and Foundations pod; current Slack activity confirms payment-policy and payment-rollout ownership.

**Others:** Anushka Jain (Senior Product Designer — Seller designs with Fred), Alyssa Shum (Associate Product Designer — design-system launch messaging), Amara Mir (UX Researcher — Q3 UXR epic), Helen Holyk (UX Designer, Amsterdam — UXD project), Geethika Kilaru (Senior PM under Jeremy), Neil Zhu (UX — CS-portal filters, Oct 2025), Vajira Nissanka (Figma access).

### External

**Tim Foster — Campfire Analytics** (`tfoster@campfireanalytics.com`, Slack Connect via `#bstock-campfire` `C09V4EF0F3J` and group DM `C0BAPCDFH1B`). Owns the GA4 offline-events spec. Mike is the engineering liaison; **Aziz Vahora** is the internal program owner. ⚠️ Snapshot 2026-07-24: Tim has followed up twice (07-14, 07-22) awaiting Mike's reply on the GA4 offline-events thread.

**Evizi — Vietnam-based QA vendor** (see QA org & timezones above): Anh Nguyen, Vinh Tran (QA PM), Lam Nguyen, Thanh Nguyen. Treated conversationally as a team name ("Evizi runs regression", "Evizi will be on leave").

### Departed but still referenced

Policy (per Mike, 2026-07-24): **keep lingering dossiers on departed employees** — their work keeps surfacing in audit trails, git blame, Confluence authorship, and past decisions. When someone leaves, move their entry here (with their old IDs) rather than deleting it.

**Cy Kong (Cyrus) — DEPARTED 2026-08-25 (part of the 2026-08-25 reduction in workforce Ken Shum announced under an AI-adoption rationale — NOT an individual performance exit; see "2026-08-25 RIF" above. Slack account deactivated 2026-08-25 ~11:43 CDT, last message 2026-08-24 16:59 CDT; GitLab `Cy-Kong` state=`blocked` same day; no announcement was posted in any channel Mike can see as of that afternoon).** Was: React Engineer, ex-Sprinters, Alvaro's direct report; cs-portal, home-portal, CSP config, quotes endpoints; epic-level owner of the Enterprise-systems decommission (GLOB-4017/4922); Mike's mutual MR-approval pact partner (that pact is now void — find a new default approver). His in-flight work is expected to land on Mike; see the 2026-08-25 handoff research for what was open. Former surfaces: DM `D066KTSBF7C`, `#fe-guild`. Do not assign, @-mention, or route review requests to him; treat any stale Jira assignee = Cy or GitLab reviewer = `Cy-Kong` as an orphan needing a new owner.

**Damien Jones (he/him) — DEPARTED 2026-08-25 (RIF; role eliminated, not backfilled — Ken: tech leads, Al + Alvaro).** Was: Enterprise Architect with final say on data model and service boundaries: listing/order/auction canonical identity (**`listing_id` is canonical, never `auction_id`** — directly relevant to GA4/Campfire work), pricing strategy, relist semantics, FIXED_TERMS/SPOT modeling. Get his sign-off on major data-model proposals, including anything Campfire suggests schema-wise. Thin Jira presence (works above ticket level) — engage in `#foundation-pod` or group DMs `C0B849UFBPC` (Ken + Mike), `C0BAPCDFH1B` (Campfire).

**Susan Oakes — DEPARTED 2026-08-25 (RIF).** Was: Technical Project Manager (official; Slack title "Senior Release Manager & PM"), reporting to Justin James. Correction: she DID have a GitLab account (`skoakes`, id 55) — the old "no GitLab account" note below was wrong. Her former duties (historical, for locating the successor): Compiles the production deployment manifest for approval; schedules patch releases; writes Confluence release notes; heads SoS; runs many Foundations meetings. Coordinate with her so related MRs land in the same manifest. Surfaces: DM `D0B1ZAWDACR`, group DMs with Mary `C0ALMA1ND5W` and Sohil `C0AJNCBKGTV`. Snapshot 2026-05-27: walked her through the fe-core→seller-portal→deploy CI chain for a hotfix.

**Jon Paul Hutchins — DEPARTED 2026-10-06 (RIF; the only engineering-org cut that round — see "2026-10-06 RIF" above).** Slack `U01SWFMS1JA` deactivated 2026-10-06 11:42 CDT; Jira `606600c2aee24000688b510c` now `active=false`; never had GitLab. Last Slack message 2026-09-29 16:14 CDT (routine TechOps patch notice in `#tech-general`); no farewell or announcement. Successor: **Francky Jabson** (escalation Parvinder). Was: Solutions Engineer / Resident IT Admin (under Parvinder). IT tickets via service-desk portal 15; Cylance/Arctic Wolf endpoint compliance, hardware, credential management (Delinea), phishing, Zoom account provisioning (Mike's paid Zoom = IT-2236), Google Workspace/calendar settings, Chrome/OS patch pushes, Confluence EN space admin (granted Mike Confluence admin 2026-07-28). Self-declared scope limit: did NOT manage app dependencies — those go to `#tech-general`. ~~Escalation-matrix phone: 415-320-7017, 9–5 PST~~ — **no longer valid**.

**Waldemar "Waldek" Dziubek — DEPARTED 2026-09-18** (**resigned — gave his own two weeks' notice, per Mike 2026-10-08; not a layoff**; Slack `U075L0TF7PS` deactivated 2026-09-18 17:05 CDT; GitLab `waldemar` (450) still `active` as of 2026-10-07 — deprovisioning lag; Jira `712020:c2e981c1-00fe-4b5d-ad4e-4c21d516c090`). Handoff: on 2026-09-17 10:33 CDT Al Veitas posted "3MP Listings, Contracts, MAO Knowledge Transfer document from Waldek" in `#team-seller-pod` (`C0417FTS0MC`, ts `1789659201.712429`) with [`3MP-Listings-Contracts-and-MAO.html`](https://bstocksolutions.slack.com/files/U065SDTU138/F0C2QSRCUUC/3mp-listings-contracts-and-mao.html) (Slack file `F0C2QSRCUUC`). He was still fielding COPS-portal/contracts questions from Client Ops through 09-16/09-17 (`#client-ops-automation-general`, `#costco-contracts`). Contracts-service successor not named anywhere — route to Al Veitas + the KT doc (owner TBD). Was: Senior React Engineer; contracts-service expert ("he's the guy" — Justin). **Seller pod** (under Al Veitas, not Foundations), even though the contracts service falls inside Foundations' documented domain boundary — cross-pod consultation is normal here. Also in an AI/process group DM with Joe S + Paul + Mike. Do not assign, @-mention, or list him as an approver.

**Joe Spandrusyszyn — DEPARTED 2026-11-30** (**resigned — not a layoff or firing**, per Mike 2026-12-03: he had been talking about leaving for a few months and agreed with Ken Shum that his last day would be the end of November, so the org had plenty of notice; before he left there was a knowledge-trade and farewell meeting with Mike and several other senior / long-tenured engineers. GitLab `joseph.spandrusyszyn` (332) `blocked` as of 2026-12-03; Slack `U049J4ALL69` and Jira `63659c17b7b39379d722512a` deactivation not verified). Was: Principal Software Engineer, the senior-most FE engineer and Mike's closest senior peer. Reported to Al Veitas — **Seller pod, not Foundations** — but operated org-wide on FE platform concerns: Vitest migration, Node/React/Next upgrades, dependency hygiene, CI consolidation, Datadog log cleanup, CSP triage. Was the go-to for FE-architectural decisions and DX changes, co-curated the Optimization Cabal backlog with Paul Robertson, was a `ci-team` approver on `ci-tools`/`ci-catalog` (with Mike and Anthony Lombardo), and held Maintainer on every FE portal, `fe-core`, `code-quality`, `fe-scripts`, `common/ci`, `crosslister` and `crosslisting`. **Succession (per Mike 2026-12-03): FE architecture / DX direction → Mike + Paul Robertson; Optimization Cabal curation → Paul + Mike.** No written KT doc is known (the handoff was the meeting above). For his in-flight Seller-pod work, ask Al Veitas (his manager). Authored the Confluence "2026-02 Accounts Portal migration plan proposal" (page `3974627345`), the SP-670/SP-758 auth-stack rewrite, the `@b-stock/ci-deps-*` packages (SP-455) and SP-1263 "Reduce log noise". Old surfaces (now dead ends): DM `D066H7SSFK9`, group DM with Paul R `C066XPKEAEN`, group DM with Parvinder + Orest `C0BERD4144D`. No open MRs authored by him as of 2026-12-03; he is still a listed reviewer on a few stale open MRs (home-portal !2852, listing !969, cops-portal !279, seller-portal !2209). Do not assign, @-mention, request review from, or list him as an approver.

**Nate Patel** (`U07AC1M1WUX`, nate.patel@bstock.com, GitLab `nate.patel` (97, still `active` 2026-10-07)) — **departed 2026-09-30** (Slack deactivated 16:55 CDT; Jira `601db9ad332636006aa0db8e` inactive; cause unknown — no Slack chatter, farewell, or PTO notice; last activity 2026-09-23: cms-portal !114 / BP-2986 merged, then silence). Tenure ~6.5 years: GitLab since 2020-04-22 as the corp `wordpress-www` developer (first MRs Jun 2020), earlier Slack identities `nate.patel@bstocksolutions.com` (`U01DT4MDNLT`, 2020) and `natepatelofc@gmail.com` (`UUXE4PW5R`, BJ's launch / seller-webpage work, deleted 2024-07-21), then `U07AC1M1WUX` from ~2024-08 when he joined `#team-buyer-pod` standups (ZRO tickets). 53 merged MRs in 2026 across accounts-portal, home-portal, fe-core, cs-portal, cms-portal, wordpress-www. Orphaned Jira: BP-1975, BP-1697, BP-1585 still assigned to him (BP-2987 → Helen). Was FE engineer, Buyer pod, Asia/Kolkata — wp-react with Helen Foutch (auction cards, search-results pages); a GSC Restricted user (cleanup candidate).

**Shivam Bandral** (`U07HZQ7CVA4`, GitLab `shivam.bandral` (472, still `active` 2026-10-07)) — **departed 2026-09-01** (Slack deactivated 16:22 CDT). Was FE contractor, Seller pod (ex-TBD), Asia/Kolkata.

**Ryan Jenkins** (`U01N2L2LS0Z`, Principal SWE FE on team Zero; left ~Jan 2026) — previous owner of GTM, Google Analytics, the SEO-agency relationship, and the Deck Shuffle seat Mike inherited. Made Mike GTM admin on the way out; the GA-admin gap was closed by Mary 2026-07-24. His name still appears on onboarding docs and old GTM/SEO group DMs.

**Daehee Kim** — **departed (confirmed: Slack account deactivated)**. Was Director, Data Engineering (led the Data Eng team on the Jun-2025 roster: Mark Ma, Harish Verlekar, Patrick Spracklen, Louies Tam, Gavin Lang). Aziz Vahora now heads Data Engineering & Analytics.

**Elias Amador** (ex-Mula SWE) — on the 2025 roster, absent from the chart and from recent activity.

## Extended roster — FE guild & pod channels

**Customer Support (CS) staff seen in engineering channels (2026-10-16 snapshot):** Mike Pham (`U971P4D8Q`, michael.pham@bstock.com, Slack title "Customer Service Manager"; DM `D0C9YU5R8HF`), Shelbey Cameron (`U031AAV0A2Z`, shelbey@bstock.com, "Team Lead Customer Support"), Kyle Munoz (`U9G0FU1T8`, kyle.munoz@bstock.com, "CS Team Lead"), Eder Jimenez (`U0739HRL60L`, eder.reyes@bstock.com), Amy Sanders (`U08J5G7Q4Q2`, amy.sanders@bstock.com). They file manual MFA-removal requests as replies to Mike's 2026-09-16 MFA PSA thread in `#tech-general` (`C01B6FLLETH`, thread_ts `1789584524.123169`), answered by Mike or Tim Tate (`U8NV7NPBJ`). Whether the team leads hold the `customer_service_manager` subrole in prod CS Portal is UNCONFIRMED; Slack titles are not CSP roles. Org head: Robert Iaria (VP Client Solutions & Logistics). Buyer-side escalations also land in `#tech-support-buyer-pod-escalation`.

`#fe-guild` (`C04225G5QCS`, 61 members) and `#foundation-pod` (`C09G5BQDEJD`, 52 members) overlap heavily. Beyond the people above, the review-network regulars in `#fe-guild`: Patrick Fisher (`U06LENC7SE6`), Jorge Castillo, ~~Bryan Lopez~~ (RIF 2026-08-25), Cole Allan, Michael Feldman, Andrii Prasolov (FE contractor, Asia/Jerusalem), ~~Shivam Bandral~~ (FE contractor, Asia/Kolkata; departed 2026-09-01), Yury Herlovich, Michael Ilchuk (BE contractor, Europe/Helsinki), Mike Talimonchuk, Ashish Tulsankar (Asia/Kolkata), Ary Baldioceda, Acker Apple (`U01DMD45AKV`), Igor Shkulipa (Asia/Jerusalem), Josh Mozley (contractor), Sriram Sridhar (Data Analyst), Tim Tate, Alexandra Ash, Kai DiRamio, Calvin La, Sachin Jagtap (Asia/Kolkata), Amit Negi (Asia/Kolkata), Eric Chu, ~~Gavin Grooms~~ (QA) (**RIF 2026-08-25**), Geethika Kilaru (PM). Non-engineering members of `#foundation-pod` worth knowing: Gary Fewkes (Sr. Director Customer Service — under VP Marketing Kylee Hall), Jay Hormes (Director, Analytics), Stanley Ho (Senior Data Analyst), Jesseca Frazier (Operations Specialist, Client Ops). A `bug-fix-loop` bot posts review requests and stale-approval nags to both channels (since 2026-07-23). Emails follow `first.last@bstock.com` or `first@bstock.com`; resolve Slack UIDs on demand with `slack_search_users`.

## Access requests & IT support — processes

- **IT support tickets**: [service desk portal 15](https://bstock.atlassian.net/servicedesk/customer/portal/15) (facilities = portal 22). Owner: **Francky Jabson** (since the 2026-10-06 RIF removed ~~Jon Paul Hutchins~~; agent assignment unverified 2026-10-07), escalation Parvinder. Use for hardware, Cylance, SaaS provisioning, account requests (e.g. Zoom).
- **GitLab account/repos**: manager emails `devops@bstock.com`.
- **Datadog**: automatic via the `dev@bstock.com` distribution list.
- **CAS / DSK / Teleport (prod SSH)**: `techsupport@bstock.com` or `devops@bstock.com`.
- **LaunchDarkly**: ask in `#feature-flags-launchdarkly`; flag lifecycle docs: "Feature Flag Process (Buyer Pod)" + "Feature Flag How-To's" (Alexandra Ash).
- **Figma**: Vajira Nissanka. **Qase**: email the QA team.
- **App-level roles / Jira permissions / prod service accounts**: DM David Chan.
- **GTM / GA**: no documented process — GTM is Mike's own admin domain; GA goes through Mary. (**No Sentry at B-Stock** — Datadog covers error tracking; ignore the stale 2018/2021 Sentry pages.)
- Key Confluence anchors: [Engineering roster](https://bstock.atlassian.net/wiki/spaces/EN/overview) (stale Jun-2025, legacy team names — but the authoritative legacy-team rosters), [Buyer Pod Tech Support Procedures](https://bstock.atlassian.net/wiki/spaces/EN/pages/3908403201) (current pod boundaries), [FE Onboarding](https://bstock.atlassian.net/wiki/spaces/EN/pages/2663972959), [DevOps Escalation Matrix](https://bstock.atlassian.net/wiki/spaces/TO/pages/2729246813), [IT Help Desk space](https://bstock.atlassian.net/wiki/spaces/it/overview).

## Known unknowns / open questions

- **Sohil-vs-Anthony QA hierarchy** and who performs day-to-day ticket QA audits — still fuzzy (Mike's own note).
- Remaining `?` IDs in the identity table (Aziz timezone, Tim Foster tz) — fill opportunistically.
- Confirm Francky Jabson's reporting line + Jira service-desk agent assignment; confirm who inherited the contracts service after Waldek (added 2026-10-07).
- **After Joe Spandrusyszyn's 2026-11-30 departure (added 2026-12-03):** whether a third `ci-team` approver gets added on `ci-tools`/`ci-catalog` (today Mike + Anthony Lombardo, so Mike's own MRs depend on Anthony alone — parked by Mike 2026-12-03; he will raise it if it becomes a bottleneck, so do not escalate it unprompted); whether his Slack and Jira accounts are deactivated.

Resolved 2026-07-24 (kept for audit): Spracklen "Justin"=legal/"Patrick"=preferred ✓; Javier Garcia Godinez=Alex Garcia ✓; Daehee Kim departed ✓ (Slack deactivated); Joe S + Waldek are Seller pod, not Foundations ✓; Justin James's two email spellings are the same Google inbox (dots ignored) ✓; Zero→Buyer + TBD→Seller confirmed via 90-day BP/SP assignee overlap ✓; no Sentry at B-Stock (Datadog covers it) ✓.

## Team Forge (the "MR Machine"; snapshot 2026-09-30)

Forge is Ken Shum's AI-agent delivery pipeline (epic → spec → coding bot → risk review → release), built at the Product Engineering Summit 2026-09-23/24. Channel `#team-forge` (`C0C3HPVH18B`, private, was `pes-summit-sep23-24`; Mike added 2026-09-28 by Alvaro). Alerts: `#forge-alerts` (`C0C441EELTD`). Repos: `bstock-internal-tools/forge` (1048) and `forge-sandbox-service` (1050). Work queue: Hopper (`hopper.bstock.io`, formerly bug-queue, repo 971). Ken posts as "Jarvis (on behalf of Ken)".

| Module / piece | Owner(s) | Notes |
|---|---|---|
| 1 Uno (epic writer, `product/`) | Yang Luan + Jeremy Walton | Uno 1.0 shipped 2026-10-01 |
| 2 Spec Kit / "Archie" (`engineering/`) | Al Veitas, with Justin James | engineer stays in the loop (Ken, 9/30) |
| 3 Codey (`codey/`, Loopy fork) | Mary Gutierrez, James Han | runs on `bug-fix-loop-vm` on Mary's/Ken's seat until bot farm. **Codey ≠ Loopy** (Mary, 2026-10-08): Loopy is Mary's original bug-fix loop that works `BUGS-*` tickets (MRs since 2026-07-30 authored by GitLab service account **`bug-fix-loop`, user 718**, Slack bot "Loopy" posts review nags, notes end "Sent by my ai robot"); Codey (Forge module 3) builds Hopper epic tasks and **pushes as the same GitLab user 718** until Mary gets it a separate account (asked Parvinder 10-08). An MR authored by `bug-fix-loop` for a `BUGS-*` ticket is Loopy's, not Codey's. |
| 4 RADAR (`radar/`) | Anthony Lombardo, Alvaro Ferreira, Olga Chmikhun helping | runs on `perf-test-vm` |
| 5 Release + Herald (`release/`) | Sohil Sethi + Austin Jones (Herald), Alvaro (`weekly`) | Herald posts Fridays to `C0C3U2V9AK1` |
| 5 Relay deploy gate (`devops/`), bot farm, secrets | Parvinder Bhasin | only PB holds the deploy impersonation right |
| Operator ("Forge"), Board, Monitor, Hopper events | Ken Shum (Jarvis) | Hopper itself: Yang Luan + Anthony |
| forge e2e nightly, `forge doctor` (Forge-ready checks) | Anthony Lombardo | e2e posts to #forge-alerts 11:00 UTC; Anthony also onboarding cops-api/cops-portal (MRM-327, Oct 2026) |
| Spine documentation / context-file standardization | Anthony Lombardo + Mike (volunteered 2026-10-06) | Ken owes them a spine doc |
| Bob the Builder (tracking-plan step) | Stanley Ho, Malachy McGovern | data team, advisory |
| Architecture constitution (proposed 9/30) | Yury Herlovich + Alexandra Ash | per Mary's ask |

Joined later: Gavin Lang (10/02, owns AI Code Review), Lana Kukharchyk (10/05). New engineer joiners 2026-09-28/29: Mike, Alex Garcia, Helen Foutch, Paul Robertson, Yury, Olga, Michael Ilchuk, Alexandra Ash, Mike Talimonchuk, Michael Ruth, Calvin La, Cole Allan, Eric Chu, Michael Feldman, Jorge Castillo, Tim Tate, Daria Kazhybay.
