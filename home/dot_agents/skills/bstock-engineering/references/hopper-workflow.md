# Hopper Workflow

Hopper (`https://hopper.bstock.io`, formerly "bug-queue") is B-Stock's in-house work tracker. It replaced Jira for Product and Engineering on **2026-12-01**: the Jira engineering projects (BP, SP, FP, DAT, DET, BUGS, QA, CR, GLOB, XLTR, DEVOPS) became read-only that day, and Jira stays readable until early 2027. All tracking work goes through this file. `jira-workflow.md` is a historical record only.

Last verified against the live server, the Hopper source and Slack on 2026-12-09. Hopper ships changes most days, so this file holds what the server cannot tell you itself: where Mike's work goes, his conventions, and the traps. **When this file and the server disagree, the server wins; correct this file in the same task.**

## Quick recipe: "create and claim a ticket for X"

```bash
# 1. Look for an existing item first (imported Jira tickets are already here)
mcporter call hopper.find_bugs --args '{"scope":"all","hopql":"title ~ \"pnpm\" AND bucket = open ORDER BY updated DESC","limit":10}' --output json --no-oauth

# 2. File it (lands in `proposed`)
mcporter call hopper.file_bug --output json --no-oauth --args '{
  "project": "fp", "kind": "task", "source": "coding_agent",
  "title": "[fe-core] Short sentence in product words",
  "summary": "A few plain sentences: the problem, what we want, how we will know it is done.",
  "description": "## Context\n...\n\n## Scope of Work\n...\n\n## Acceptance Criteria\n...",
  "idempotency_key": "fp:short-stable-slug",
  "parent_ref": "GLO-596",
  "pod_key": "foundations",
  "developer": "mike.greiling@bstock.com",
  "repo": "fe-core",
  "created_by": "mike.greiling@bstock.com:claude"
}'

# 3. Promote, then claim straight away (two calls; there is no single one)
mcporter call hopper.triage_bug --args '{"bug_id":"F00-3999","decision":"promote","actor":"mike.greiling@bstock.com:claude"}' --output json --no-oauth
mcporter call hopper.claim_bug  --args '{"bug_id":"F00-3999","actor":"mike.greiling@bstock.com:claude"}' --output json --no-oauth
```

Then report the key as a link: `[F00-3999](https://hopper.bstock.io/F00-3999)`. When Mike names another project ("in the fe-core project"), use that project instead (`"project": "fe-core"`, keys `FEC-`). The rest of this file explains each choice in that recipe.

## Access

Use the `mcporter` server named `hopper` (registered in `~/.config/mcporter/mcporter.json`). Do not use the in-session Hopper MCP connector or the `hopper@bstock` plugin tools (often not signed in, and the plugin's skill text is stale, BCP-138), and do not `curl` Hopper.

```bash
mcporter list hopper --no-oauth --schema            # live tool list with parameters (60 tools)
mcporter call hopper.get_ticket_guide --no-oauth    # how to write an item; read before writing one
mcporter call hopper.<tool> --args '<json>' --output json --no-oauth
```

- Always pass `--no-oauth`. If a result reports an auth problem, stop and ask Mike to run `mcporter auth hopper` in a terminal. The sign-in lasts at most 30 days from when he signed in.
- Tool descriptions, enums and required fields come from the server on every call. Read them there instead of trusting a remembered parameter name (for example the item argument is `bug_id`, and it accepts a key such as `F00-3860`).
- Every write is recorded as Mike. Pass `created_by` when filing and `actor` on every later call, always as `mike.greiling@bstock.com:claude`. Hopper counts this as agent-assisted work in its analytics, which is correct.
- There is no personal access token, no CLI, and no documented REST API for people.

## Old to new: Jira to Hopper

### Terms

| Jira | Hopper | Notes |
|---|---|---|
| Story, Task | `task` | There is no "story" kind. People still say "story"; it means a task. |
| Sub-task | (none) | Not imported and not available. Use a task under the same epic, or a `follow_up_of` link. |
| Bug | `bug` | The default kind when `kind` is omitted. |
| Epic | `epic` | A container, not a unit of work. It cannot be claimed, started or resolved. |
| Issue type field | `kind` | The only way to tell an epic from a task. The key does not show it (`GLO-596` is an epic, `GLO-3343` is a task). Search with `kind = epic`. |
| Project key (`FP`) | `project` (`fp`) plus a three-character key code (`F00`) | See the table below. |
| Pod field (on GLOB epics only) | `pod_key` on any item | Mike's pod is `foundations`. Set it on what he files in `fp`, `glob`, `fe-core` and `payments`. Leave it off items filed into another team's queue (`bugs`, `devops`, `hopper`, `forge`…). |
| Assignee | `developer` (an `@bstock.com` email) and, separately, the claim (`claimed_by`) | `developer` says whose item it is. The claim says who is working it now. Claiming sets `developer` if it was empty. |
| Reporter | `created_by` | |
| Epic Link / parent | `parent_ref` | One level: item → epic. |
| Labels | `labels` | Lowercase letters, digits and hyphens; at most 10 per item. |
| Issue links | `links` with roles `relates_to`, `blocks`, `blocked_by`, `follow_up_of`, `has_follow_up`, `duplicates`, `duplicated_by` | A target can be a Hopper key or a Jira key. |
| Story points | `points`, set with `edit_bug` after filing | **Not expected and not set** (Alvaro, 2026-12-01). Do not estimate or set points unless Mike explicitly asks. How points used to be estimated is recorded in `jira-workflow.md` in case this changes. |
| T-shirt size, priority (epics) | `size`, `priority` (`p0`–`p2`) on epics | Same: leave unset unless asked. |
| Acceptance Criteria | A `## Acceptance Criteria` section, last in the description | |
| `nontestable` label + "QA BYPASS" | The `nontestable` label, then `verify_bug` green from `deployed` | See *QA*. |
| Statuses | See *Lifecycle* | |
| JQL | HopQL | See *Searching*. |
| Watchers | Automatic: Mike watches anything he files, claims, owns, comments on or is mentioned on | Watchers get a Slack DM when the item moves or gets a comment. |
| Comment | `add_comment` (threaded with `reply_to`; own comments can be edited or deleted) | Use `append_note` to add findings to the description itself. |

### Projects and keys

A Hopper key is the project's three-character code plus a number. A project name shorter than three letters gets a letter and two digits. **The number is not the Jira number**: `FP-1830` became `F00-1754`.

| Jira project | Hopper project | Key code | What goes there now |
|---|---|---|---|
| `FP` (Foundations Pod) | `fp` | `F00-` | The imported Foundations backlog. Still gets some new items, but it is not the pod's default any more; use it when Mike names it or when adopting an item that is already there. |
| `GLOB` (3MP Global; where Jira epics lived) | `glob` | `GLO-` | **Where the pod's epics go** (Alvaro, 2026-12-01), as in Jira. Also holds the imported epics, including the tech-debt catch-all. |
| `BUGS` (QA's bug triage) | `bugs` | `BUG-` | "Every defect lands here from Dec 1, before triage moves it to a team." It has its own layout (see *Filing*). |
| `DEVOPS` | `devops` | `DEV-` | Infra and access requests. **Enforced template**: an item that does not follow it is refused. See `devops-tickets.md`. |
| `BP` / `SP` | `bp` / `sp` | `B00-` / `S00-` | Buyer and Seller pods. Not Mike's; file there only when he says so. |
| `QA`, `CR` | `qa`, `cr` | `Q00-`, `C01-` | QA's and change-request projects. Not Mike's. |
| `DAT` requests | `data-analytics` | `DAN-` | Requests to the data team, through `https://hopper.bstock.io/?project=data-analytics&file=task`. |
| `SPR`, `MULA`, `TBD`, `ZRO`, `WRH` (old team projects) | not imported | n/a | Old keys such as `SPR-4008` exist only in Jira. All were closed. Example: 204 of GLOB-1987's 572 Jira children were in these projects, so `GLO-596` shows 368. |
| `IT`, `PS` (Jira service desks) | none | n/a | **Still in Jira**, not frozen. The stated goal is to move them in Q1 2027. |

Hopper-only projects that matter to Mike:

| Project | Key code | Use |
|---|---|---|
| `fe-core` | `FEC-` | Exists for fe-core-only work (7 items so far). Use it when Mike names it; otherwise fe-core work goes in `fp` with `repo: "fe-core"`. |
| `mr-machine` | `MRM-` | **Not Mike's project; do not file hand-made work here.** It is named after Forge's old name and is the company-wide home for Forge-built work. It sat under the Foundations pod only because Justin James was driving it (Anthony, 2026-12-08), which is why Alvaro first named it as the pod's default on 2026-12-01. Anthony removed it from the Foundations pod on 2026-12-08, and it is now assigned to no pod. Items Mike filed there between 12-01 and 12-08 stay where they are. |
| `payments` | `PAM-` | Payments work for the Foundations pod (for example PAM-9). |
| `hopper` | `HOP-` | Bugs and feature requests **about Hopper itself**. |
| `forge` | `FOG-` | Bugs and requests about Forge. |
| `bstock-claude-plugins` | `BCP-` | Bugs in the Claude plugin marketplace. |

Traps:

- `fe` (keys `F02-`) is the imported old Jira **FE** project, not "frontend". Do not file there.
- `fog` (keys `F01-`) is not `forge` (`FOG-`).
- `F00-` is Hopper's `fp`. `FP-` is Jira. Both appear in old MR titles and messages.
- There are about 80 projects. `list_projects` gives the current list and each pod's projects. If the right project is unclear, ask Mike; a wrong-project item can only be fixed by superseding it within the same project or re-filing.

### Finding the Hopper item for a Jira key

Every ticket in the frozen Jira projects was imported (31,279 of them, with comments, status history and issue links).

```bash
mcporter call hopper.find_bugs --args '{"scope":"all","hopql":"jira = FP-4164"}' --output json --no-oauth
```

- In a browser or a GitLab link, `https://hopper.bstock.io/browse/FP-4164` redirects to the same item.
- Children of an imported epic still carry the epic's **Jira** key in `parent_ref` (`parent_ref: "GLOB-1987"`, `parent_project: "glob"`). New items should name the epic by its Hopper key (`parent_ref: "GLO-596"`). To list an epic's children either way, use HopQL `epic = GLO-596`.
- **Attachments were not imported**, and inline Jira images became the text `*(Jira attachment: name)*`. The originals are only in Jira; download them with the recipe in `jira-workflow.md` (*JQL gotchas*) while Jira is still readable, and attach them to the Hopper item with `attach_file` when they matter. Jira's Duplicate and Parent-Child link types and all sub-tasks were also dropped.

### Mike's standing references, translated

| Was (Jira) | Now (Hopper) |
|---|---|
| "File it in FP" (named explicitly) | `project: "fp"`, key `F00-<n>` |
| A ticket for Mike's work, no project named | `project: "fp"`, key `F00-<n>` |
| `GLOB-1987` "Optimization Cabal Work", the tech-debt catch-all epic | `GLO-596` (same title; label `work-tech-debt`). Default parent for tech-debt-class tasks: `parent_ref: "GLO-596"` |
| "Epics go in GLOB, never FP" | Epics go in `glob` with `pod_key: "foundations"` (Alvaro, 2026-12-01). |
| "Always Story, never Task" | Always `kind: "task"` (there is nothing else). |
| `[DO NOT USE - moved to FP-xxxx]` rename for relocated tickets | `supersede_bug` (same project) or `triage_bug` reject with `duplicate_of`. |
| `nontestable` + QA BYPASS for spikes and dev-only work | Label `nontestable`; once deployed, `verify_bug` green closes it. See *QA*. |
| MR title `PATCH: FP-123 …`, branch `mg-FP-123-…` | `PATCH: F00-123 …`, branch `mg-F00-123-…`; see *Merge requests*. |

## Glossary: project, pod, group

These four things are easy to confuse, and the Hopper screens use "POD" for two of them.

| Term | What it is | Who sets it | Where you see it |
|---|---|---|---|
| **Project** | Where an item lives. Fixes the key prefix (`fp` → `F00-`) and the project's template. One per item, permanent. | Chosen when filing. | The Project picker and the PROJECT column. |
| **Pod** | A team: `foundations`, `buyer`, `seller`, `data`, `devops`, `xltr` (plus `argus` and `legacy`, which are not teams). The roster is one shared list. | Admins, in Settings. | Names in the POD menus. |
| **A project's pod** | The one pod a project is assigned to, if any. Since 2026-12-08 `fp`, `fe-core`, `payments`, `artifact-repo` and `bstock-credits` are assigned to Foundations; `glob`, `bugs`, `mr-machine`, `sp` and `bp` are assigned to none. Shared by everyone. | **Admins only** since 2026-12-02 (HOP-686); everyone else gets a 403 and sees no "…" menu. There is no connector tool for it. | The pod headings inside the Project picker. |
| **An item's pod** (`pod_key`) | The item's own team. When empty, the item takes its project's pod. This is the "POD" field in an item's side panel; its first option, "Inherit from project (<Name>)", means "empty, inherit". | Anyone editing the item; the Jira import set it on imported items. | The POD field on the item page (hidden when the item has no pod either way), and HopQL `pod = foundations`. |
| **Group** | A saved set of projects on the "Groups" row, for quick filtering. **Personal**: stored per person and seeded from the pods' projects until edited. "Foundations POD" there means "the projects assigned to the Foundations pod", not "items whose pod is Foundations". | Each person, for themselves. | The Groups chips above the list. |

- To see everything that belongs to the pod regardless of project, search `pod = foundations` (optionally `AND bucket = open`). The Groups chip will miss items in `glob`, `bugs` and `mr-machine`.
- Hopper's metrics are defined to split by the item's pod, else its project's pod (`docs/metrics.md` in the Hopper repo); most of those numbers are still marked as planned there.
- Children of an epic imported from Jira still store the **Jira** key in `parent_ref`, but since 2026-12-02 (HOP-688) the EPIC column, card chip and filter chip show the epic's Hopper key (`GLO-596`), with the stored key in the tooltip. Parent text that matches no epic is marked "· no epic".

## Where to file what

These defaults come from Alvaro's answers in `#foundation-pod` on 2026-12-01 and 2026-12-02. A project Mike names always wins.

**The default project is `fp`** (since 2026-12-08). Alvaro first answered `mr-machine`, then on 2026-12-02 said the pod should file new tickets in `fp` once `fp`, `fe-core` and `payments` were assigned to the Foundations pod. Anthony made that assignment on 2026-12-08 and took `mr-machine` out of the pod.

1. **A piece of engineering work Mike will do or wants tracked** → `fp`, `kind: "task"`.
2. **Tech debt, DX, tooling, CI, dependency bumps, small cross-cutting fixes** → `fp` task with `parent_ref: "GLO-596"`, without asking. Alvaro confirmed `GLO-596` is still the home for tech debt. Ask about the parent only for feature work that plausibly belongs to a specific epic.
3. **A defect in the product** (something QA, support or a user would report) → `bugs`, `kind: "bug"`, using that project's layout. Triage moves it to a team. **A bug Mike is about to fix himself** as part of his own work can go straight in `fp` as `kind: "bug"`; if it is unclear which this is, ask.
4. **An epic** → `glob`, `kind: "epic"`, `pod_key: "foundations"`, unless Mike names another project. Use an epic when the items together are one deliverable; use a label when they only share a theme.
5. **A DevOps request** → `devops`, following `get_project_template` exactly.
6. **A problem with Hopper, Forge or a plugin** → `hopper`, `forge`, `bstock-claude-plugins`.
7. **A task with no epic** is allowed, but Hopper warns unless `unplanned_reason` (200 characters at most) says why it has none. Give one.

## Filing an item

1. **Read `get_ticket_guide`** and follow its layout for the kind. Its two readers are a product owner who does not know the code and an implementer starting cold.
   - Task: `summary` field, then a description with `## Open Questions` (only if any), `## Context`, `## Scope of Work`, `## Acceptance Criteria` (last).
   - Bug in `bugs`: one or two sentences, then `## Steps to reproduce`, `## Expected`, `## Actual`, `## Evidence`. Bug elsewhere: Steps, Expected, Actual, Test data / Evidence, notes last.
   - Epic: TLDR, Background, Requirements (each with a `Done when:` line), How success is measured, Out of scope.
   - `devops`: its own template; call `get_project_template` with the project first. `fp` and `fe-core` have no template.
2. **Search first** (see *Searching*): `find_bugs` with `scope: "all"`, and `find_similar`. Adopt an existing item, including an imported one, instead of filing a second.
3. **Draft review.** When Mike says to create or file a task or bug of his own in `fp` or `fe-core`, file it without a separate approval round, then show him what was filed with its link; a wrong detail is fixed with `edit_bug`. **Show the draft and wait for his go-ahead first** when the item is an epic, goes into another team's project (`bugs`, `devops`, `hopper`, `forge`, `bp`, `sp`…), names another person as developer, product owner or watcher (they get a Slack DM), or when he asks to see it. If facts the item needs are missing (which listing, which environment, what was observed), ask for them instead of inventing them.
4. **`file_bug`** with:
   - `project`, `kind`, `source: "coding_agent"`, `title` (300 characters at most), `summary` (800 at most), `description`.
   - `idempotency_key`: required for a task or an epic. A stable slug such as `fp:pnpm-backend-pilot`. For an epic it is also the epic's identity.
   - `parent_ref`: the epic's Hopper key. Or `unplanned_reason` when there is no epic.
   - `created_by: "mike.greiling@bstock.com:claude"` always. `pod_key: "foundations"` and `developer: "mike.greiling@bstock.com"` on Mike's own work in `fp`, `glob`, `fe-core` and `payments` (set `pod_key` even though `fp` belongs to the pod: it makes the item's team explicit instead of depending on the project's pod assignment); leave both off an item filed into another team's queue.
   - Bugs: when there is no failing test or trace to name in `failing_signal`, add a one-line `verification_note` saying how the fix will be checked.
   - `repo` when one repo owns the work (the short repo name, for example `home-portal`). Automation that closes items after a production deploy needs it.
   - Optional: `links` (Hopper or Jira keys), `labels`, `product_owner`, `qa_owner`, `watchers`.
   - Do not set `external_key` or `source: "jira"` to tie a new item to an old Jira ticket; link to it instead.
5. **Long descriptions**: when the text is in a file or runs past a few thousand characters, file with a short stand-in description, then call `get_upload_url` with `field: "description"`, the `filename` and the file's `sha256` (`shasum -a 256 file.md`), run the `curl` command it returns, and compare the reply's `sha256` with the file's.
6. **Titles**: one sentence in product words that says what is wrong or wanted. In `bugs` the convention leads with the environment, then the app, then the screen: `[STAGING][SP][Listing Details] Wrong currency symbol shown for CAD listings`. Mike's bracketed scope tags still apply and are common in Hopper titles: `[fe-core]`, `[HP]`, `[SP]`, `[CSP]`, `[AP]`, `[BP]`, `[FE]` (cross-cutting frontend), `[3MP]`, `[3MP erp]`, `[<Name> svc]`, and `[SPIKE]` for research. Tags stack broad to specific. Then an action verb.
7. **Writing rules that carry over from Jira**: scope and acceptance criteria, not implementation steps; never cite transcripts, private documents or chat logs as sources; say plainly what is unconfirmed.
8. **Report the key as a link**, and offer to open it.

A new item starts in `proposed`. If Mike asked for it to be claimed, continue with *Claiming*.

## Claiming

- `triage_bug` with `decision: "promote"` moves `proposed` → `actionable`. Then `claim_bug` moves `actionable` → `claimed`. Run them back to back; an unclaimed `actionable` item is in the open queue.
- The claim is first-come-first-served and never expires. A claim on an item that is not `actionable` or is already held is refused and the result names the status or the holder. If someone else holds it, stop and tell Mike. Do not take over another holder's item.
- To give an item back: `unclaim_bug` (keeps the branch and MR on record). `release_bug` also clears them and is meant for agent recovery.
- An epic is never claimed. Its children are.
- **Reading `claimed_by`.** It is one free-text string, by convention `<operator>:<agent>[:<session>]`: who is responsible, what did the work, and an optional trace id. `human:<email>` is a person clicking in the web page; `<person>:manual` is a connector call that named no agent; `forge:build:<person>` is a Forge build run for that person; `<person>:gogo:…` is a gogo fixer. Through `mcporter` the operator part is bound to Mike's sign-in whatever is sent, and the agent part is ours to send, which is why the actor is always `mike.greiling@bstock.com:claude`. The server may store a normalized form, so never compare the returned `claimed_by` to the string that was sent; search with HopQL `claimed_by = mike.greiling`. Since 2026-12-02 (HOP-685) the server also splits every claim into `claimed_person` (an email), `claimed_agent` and `claimed_session` on the item, and `claimed_by = <person>` and the Mine view match on the person whatever the string's shape. Read those fields instead of parsing `claimed_by`.
- What could pick up an unclaimed `actionable` item: `gogo-fixer` (bugs in repos that have a `gogo.config`) and Forge (only when a person runs it on the item, or on an epic whose `automation` is on). Leave an epic's `automation` unset unless Mike asks for Forge.

## Lifecycle

`proposed` → `actionable` → `claimed` → `fixing` → `in_review` → `fixed` → `deployed` → `testing` → `promotable` → `closed`. Parked or ended: `blocked`, `deferred`, `rejected`, `superseded`, plus `product_review` / `eng_review` before `actionable`.

| When this really happens | Call | Moves to | Jira-era equivalent |
|---|---|---|---|
| Work begins on a claimed item | `start_bug` with `branch` (and `mr_iid` if it exists) | `fixing` | In Progress |
| The MR is open and ready for review | `review_bug` with `mr_iid` | `in_review` | Technical Review |
| The MR is merged (verify through the GitLab API first) | `merge_bug` | `fixed` | Merged |
| The dev deploy carries it | `resolve_bug` with a `note` (what changed, MR, deployed version) | `deployed` | Quality Review ("Ready for QA") |
| A tester starts on it | `testing_bug` | `testing` | QA's move |
| It passed on dev | `promote_bug` | `promotable` | Release Candidate |
| Production carries it | `verify_bug` with `signal_status: "green"` | `closed` | Done / Released |

- **Nothing moves a hand-worked item for you.** The GitLab webhook only records an MR against an item. Forge's RADAR moves items behind Forge-built MRs; whether it follows a hand-written MR is unverified, so assume not.
- **Make the first four moves as the events happen** when Mike has you doing the work on a claimed item; they are the record of his work, like the Jira transitions were. Never move ahead of the event: `fixed` means merged, `deployed` means running on dev.
- **Mike stops at `deployed`.** `testing_bug`, `promote_bug` and `verify_bug` belong to QA, the AI Tester or the release automation. Make those moves only when Mike explicitly asks. After a production deploy, prod-watch closes `promotable` **tasks** that have `repo` and `mr_iid` set; bugs and items missing those fields need a person.
- Pass `mr_iid` on `start_bug` or `review_bug` so the item carries its MR.
- Parking: `block_bug` / `unblock_bug` (waiting on someone; say who), `defer_bug` / `undefer_bug` (real, but not now).
- Ending without doing the work: `triage_bug` with `decision: "reject"` and a `reason` (required). For a duplicate, add `duplicate_of`. For a rescope or split, `supersede_bug` (the replacement must be in the same project). `reopen_bug` brings a closed, rejected or superseded item back.
- Many items at once: `batch_triage` applies one decision to up to 100 items of **one project** per call and returns a `batch_id`.
- Closing an epic: `close_epic`, refused while any child is open. An imported epic can show a status carried over from Jira (for example `fixing`) and can have **no children linked** (rollup `total: 0`) even though work shipped under it, in which case `close_epic` would succeed with nothing behind it. Check the rollup and tell Mike before closing such an epic.
- **"Rejected" is not "done".** An epic's progress counts rejected items as dropped. For an old item whose work already shipped there is no one-call "close as done" (see *Gaps*); ask Mike how he wants those recorded before walking them through the lifecycle or rejecting them.

## Searching (HopQL)

`find_bugs` takes `hopql`, a JQL-like read-only query. Give `project`, or `scope: "all"` to search every project. Results are a short projection by default (key, status, kind, title, updated) with a real `total`; `verbose: true` returns every column including the description, so keep `limit` small with it. Page with `offset`.

```
jira = FP-4164                                              the item imported from that Jira ticket
epic = GLO-596 AND bucket = open ORDER BY updated DESC      open children of an epic
developer = mike.greiling AND kind = epic AND bucket = open Mike's open epics
developer = mike.greiling AND status IN (claimed, fixing, in_review) ORDER BY updated DESC
created_by = mike.greiling AND source != jira AND created > -30d   what Mike (or his agents) filed by hand
project = fp AND kind = task AND status = proposed AND developer IS EMPTY
text ~ "turbopack" AND bucket = open                        word search over title, description and comments
external_key ~ "GLOB-*" AND kind = epic                     pattern on the Jira key
labels = work-tech-debt AND pod = foundations
```

- Fields: `project`, `pod`, `key`, `status`, `bucket` (`open`, `fixing`, `fixed`, `deferred`, `closed`), `severity`, `kind`, `source`, `priority`, `external_key`, `external_system`, `jira`, `repo`, `area`, `labels`, `epic`, `duplicate_of`, `title`, `description`, `comment`, `text`, the people fields (`developer`, `product_owner`, `qa_owner`, `claimed_by`, `created_by`), and the dates `created` / `updated`. An unknown field is refused with its position, so a typo fails loudly.
- `~` is word search on text fields (`*` and `?` wildcards, not leading); `=` on a text field is an error. Dates take `-7d`, `-2w`, or `2026-10-01`. `!=` never matches an empty field; use `IS EMPTY`. A person can be a short name or an email; `me()` needs the `me` argument.
- Built-in views: `find_bugs` with `view: "mine"` and `me: "mike.greiling@bstock.com"` (everything he owns or holds), also `triage-inbox`, `unclaimed`, `in-flight`, `blocked`, `my-qa-work`.
- Limits: 1,000 characters and 50 conditions per query, and a 3-second timeout.
- The full reference is `docs/hopql.md` in the Hopper repo (`/Volumes/Workspace/Projects/bstock-projects/hopper`; read it from `origin/main`).

## Merge requests for Hopper-tracked work

GitLab's ticket links point at Hopper since 2026-11-29: a bare key in an MR title, description or commit (`F00-3860`, and old Jira keys such as `FP-4164`) links to `https://hopper.bstock.io/browse/<KEY>`, which lands on the right item.

- **Title:** `{PREFIX}: {HOPPER-KEY} {description}`, for example `PATCH: F00-3860 Fix cookie banner styling`. The key is bare. This is what merged MRs across the portals look like; no CI check requires the key yet.
- **Description:** make the first link the item, written out: `[F00-3860](https://hopper.bstock.io/F00-3860)`. Forge's RADAR treats the first Hopper link in the description as the MR's item.
- **Changelog block** (`MAJOR` / `MINOR`): `- [F00-3860](https://hopper.bstock.io/F00-3860) Concise description`.
- **Branch:** `mg-F00-3860-short-slug` (Mike's `mg-` prefix, 42 characters at most). A CI check that wants the key first (`F00-3860-short-slug`) was decided on (ADR 0106, decision 20) but is not built; if a pipeline starts rejecting the `mg-` prefix, tell Mike.
- The MR templates in the portals and fe-core still say "The Jira ID for the associated ticket is included in the MR title". Read that as the Hopper key and tick it.
- A **new** MR for work that was tracked only in Jira uses the item's Hopper key (look it up with `jira = <KEY>`), not the Jira key.
- **Existing MRs and branches that carry a Jira key stay as they are** (`mg-FP-4164-pnpm`, `PATCH: FP-4164 …`); the old key still links to the right Hopper item. Before opening an MR for an item, check whether one already exists (`glab api 'merge_requests?scope=all&state=opened&search=<KEY>'` with both the Hopper and the Jira key).
- An item records one MR (`mr_iid` on `start_bug` / `review_bug`). When an item spans several repos, record the main MR there and list the rest in a comment or note on the item.

## QA

- Automated testing reads acceptance criteria from the `## Acceptance Criteria` section of the description, never from comments. The rule from Jira still holds: the criteria must be observable by a tester in the environment they test in, and must be on the item **before the MR merges**.
- The AI Tester takes items that reach `deployed` in repos it covers, holds them with `blocked_by: ai-tester`, and when it cannot finish adds the label `needs-manual-qa` and waits for a person. If Mike has checked the item on dev himself, the stated practice is: add a note saying what was checked, unblock it, and remove `needs-manual-qa`. Whether it picks up an item a person moved to `deployed` by hand in Mike's repos is unverified; look at the item after the dev deploy instead of assuming.
- `qa_owner` (up to three) names the QA engineers testing an item. QA set it; do not set it for them unless Mike asks.
- Labels: `manual-qa` asks for a person's walk-through; `test-<tag>` (a test group, lower case) and `test-skip` (needs no automated tests) drive release test selection. `test-skip` is **not** a QA bypass.
- **Non-testable work (spikes, docs, build tooling, CI config): add the label `nontestable`** (Anthony, `#team-forge`, 2026-12-01). The AI Tester and DART skip items that carry it, and once the work has shipped the item can go straight from `deployed` to `closed` with `verify_bug` green. Say why in the acceptance criteria section ("Not testable by QA: developer-facing only; verified by …"). As in Jira, confirm with Mike before closing an item this way. HOP-677 shipped this on 2026-12-02: the ticket guide documents it (alias `no-test`), and the manual-QA hold queue, release holds, DART and the AI Tester all skip such items. The "+ label" box suggests `nontestable` as you type (HOP-689).
- To help write QA-facing criteria, the `jira-ac-assistant` skill's guidance still applies to the wording. It is in the disabled `bstock-common` plugin; read `~/.claude/plugins/cache/bstock-engineering/bstock-common/<latest version>/skills/jira-ac-assistant/SKILL.md` directly and ignore its Jira mechanics.

## Forge

Forge is the company's intended way to build from Hopper: `/forge:forge-archie <EPIC>` shapes an epic into tasks, `/forge:forge-codey <TASK>` builds one task into one MR, `/forge:forge-radar <TASK>` follows the MR through merge, deploy and testing, and `forge go <TASK>` does the last two unattended. Forge files into `mr-machine` by default and needs onboarding (`/forge:forge-onboard --profile 3mp`). Mike's machine has been set up since 2026-12-04 (plugins installed, `forge doctor` required rows green); after each forge plugin update re-run `node ~/.forge/patch-identity.mjs` and `forge doctor --fresh`. Codey also builds a hand-filed task with no Spec Kit block, provided the item's `repo` field is set (verified in forge 0.102.0, 2026-12-10).

Everything in this file works without Forge, and working an item by hand is allowed. Do not run `/forge:*` commands or set an epic's `automation` unless Mike asks.

## Gaps and traps (as of 2026-12-01)

- No single call files and claims, or files straight into `actionable`. Three calls.
- An item whose work shipped before anyone tracked it in Hopper is closed with `close_shipped` (HOP-678, shipped 2026-12-02; "Already shipped" in the item page's Close dialog). It works from `proposed` through `fixed`, needs an MR (`mr_url`, or `repo` + `mr_iid`) or a commit SHA, and counts as done in the epic's progress. Only the item's developer, its product owner or an admin may do it, so Mike can close his own items this way but not other people's. Not yet exercised through `mcporter`; read the tool's schema first. Do not reject such items.
- To list an epic's children across projects use HopQL `epic = <KEY>`. `parent_ref` is not a HopQL field (although the tool description says it is), and the separate `parent_ref` filter only finds children in the one `project` you pass.
- HopQL cannot ask "was not imported" (`jira IS EMPTY` is refused); use `source != jira`. It has no history operators (no "status changed after"); `list_events` reads an item's history.
- `find_bugs` has no field list: it is the short projection or every column.
- `supersede_bug` and `batch_triage` work inside one project only. There is no bulk edit, relabel or re-parent.
- `points` cannot be set when filing.
- Sign-in lasts 30 days, with no token alternative.

## Open questions (update as they are answered)

- Answered by Alvaro, 2026-12-01: hand-filed work goes in `mr-machine`, epics in `glob`, `GLO-596` is still the tech-debt home, points are not expected. 2026-12-02: assign `fp`, `fe-core` and `payments` to Foundations, then file new tickets in `fp`. Anthony made the assignment on 2026-12-08, so the default is `fp`.
- Who moves a hand-worked, testable item from `deployed` to `closed`.
- Jira attachments and inline images: the import pass was built (HOP-679, 2026-12-02) but had not been run on production as of 2026-12-03; it waits on Ken's go. Until it runs, the originals are only in Jira.
