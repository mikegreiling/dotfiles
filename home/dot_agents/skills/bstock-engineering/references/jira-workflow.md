# Jira Workflow Reference (DEPRECATED — historical reference only)

> **Jira is deprecated. Hopper replaced it company-wide on 2026-12-01, and Jira is effectively read-only.** Work tracking now follows `hopper-workflow.md`. Nothing in this file is an instruction to act any more.
>
> - **Do not** create, edit, transition, comment on, link, or attach to a Jira ticket. If Mike explicitly asks for a Jira write in his own words, try it once and report the result; do not work around a refusal.
> - **Do** use this file to read old tickets (`acli` and `jira-api` reads still work), to understand how something *used to* work when Mike compares the two systems, and to look up cached Jira IDs.
> - Every "must", "always", "never" and "default" below describes the Jira-era process as it stood on 2026-11-30. It is written in the present tense because it was live guidance; read it as past tense. Where a rule still applies in Hopper (acceptance criteria before merge, scope-not-implementation, title tags, spike conventions), `hopper-workflow.md` restates it. If it is not restated there, do not carry it over without asking.
> - Jira keys (`FP-123`, `GLOB-1987`) are not Hopper keys. To find the Hopper item for a Jira ticket, see *Old to new* in `hopper-workflow.md`.

## Important Terminology

- "Ticket", "issue", and "story" are used interchangeably — they all mean Jira tickets
- B-Stock does NOT use GitLab issues. All issue/ticket/story operations go through `acli jira …` (add `--json`), falling back to the bundled `jira-api` wrapper for the handful of things acli can't do — see **Atlassian Tooling Limits** below
- Mike's primary team is **Foundations Pod** (`FP` project key)

## Ticket Status Workflow

Applies to projects: `FP`, `SPR`, `MULA`, `TBD`, `ZRO`, `WRH`, `GLOB`
(The `BUGS` project follows completely different statuses)

### Standard Path: To Do → Done

| Step | From | To | Transition Name | ID |
|------|------|-----|----------------|-----|
| 1 | To Do | In Progress | "Start Work" | `11` |
| 2 | In Progress | Technical Review | "Merge Request" | `21` |
| 3 | Technical Review | Merged | "Merge" | `31` |
| 4 | Merged | Quality Review | "Ready for QA" | `41` |
| 5 | Quality Review | Done | "QA BYPASS" | `211` |

> **Tooling note (verified 2026-09-23):** `acli jira workitem transition --status <X>` takes the TARGET STATUS name (`"Technical Review"`, `"Merged"`, `"Quality Review"`), not the transition name — passing `"Merge Request"` / `"Merge"` / `"Ready for QA"` fails with "No allowed transitions found for given status". The reliable path is `jira-api POST /rest/api/3/issue/<KEY>/transitions` with the IDs above (`21` → `31` → `41`), checking `GET .../transitions` first.

Step 2 ("Merge Request") should happen when the GitLab MR is created and ready for review.
Step 3 ("Merge") should happen when ALL associated MRs have been merged or closed.

### QA Workflow Decision Logic

When transitioning to Quality Review (step 4 above):

**If "nontestable" label exists on the ticket:**
→ Use "QA BYPASS" (id: 211) to go directly to Done

**If no "nontestable" label:**
→ Check for "Acceptance Criteria" section in the ticket description
  - If missing: prompt to add QA testing instructions to the description
  - If present: **review it for accuracy against the work actually done** (see *Acceptance Criteria — the QA contract* below), then leave in Quality Review for a QA engineer to use "QA PASS"

**Rules:**
- "QA PASS" (id: 51) is for QA engineers only — developers MUST NOT use this
- ALWAYS ask for confirmation before using "QA BYPASS"
- ALWAYS ask to apply "nontestable" label when using "QA BYPASS"

### Acceptance Criteria — the QA contract

The **Acceptance Criteria** section of a ticket is the checklist QA works off of to confirm the work was done correctly. Whenever a ticket is moved to Quality Review ("Ready for QA"), the AC must be **accurate and up to date** — review it at transition time, not just at ticket creation.

**HARD RULE — AC lands BEFORE the merge, not after.** Every QA-able ticket MUST have valid, QA-facing acceptance criteria on it *before any associated MR is merged*. The forcing mechanism: merging to `main` auto-deploys to dev, and the deploy pipeline's `dev_run_ai_tester` job fires Patrick Spracklen's AI Tester against the ticket **within minutes of the merge**. If the ticket has no AC — or only engineer-facing AC ("emits X to GA4, confirmed received") — the bot posts a "no valid Acceptance Criteria, please manually test" rejection that then sits **stale**: description edits do NOT re-trigger the bot, only Patrick can manually re-run it, and the rejection reads as the current verdict to everyone triaging the ticket. Evidence from 2026-08: GLOB-5046/5047 got AC ~30 minutes *after* the deploy → stale rejections that lingered for two weeks awaiting a re-trigger; GLOB-5127/5128 got AC *at ticket creation* → the bot's first-ever verdict was PASS, same day, zero intervention. Practice: generate the AC block with the `jira-ac-assistant` skill **when the ticket is created** (or at the latest before hitting merge) — observable, browser-verifiable criteria only, with server-side/unobservable verification explicitly fenced out-of-scope pointing at engineering evidence comments. Genuinely non-observable work takes the `nontestable` label instead (see the spike rules below) — never fake observable AC, and never merge first intending to "add AC later."

- **How to load `jira-ac-assistant`: read its SKILL.md directly.** The `bstock-common` plugin is installed but intentionally **disabled** in Mike's `settings.json` (much of its guidance contradicts his preferences), so the skill does not appear in the skill list and cannot be invoked with the Skill tool. Read `~/.claude/plugins/cache/bstock-engineering/bstock-common/<latest version>/skills/jira-ac-assistant/SKILL.md` and apply it by hand. Where it conflicts with this file, this file wins. Do not report the skill as unavailable and do not re-enable the plugin.
- **Every criterion must be verifiable.** No claims QA cannot actually check from the environment they test in. State *where* the change is deployed (dev auto-deploys from `main`; QA/staging/prod are manual) and any test-data setup needed — and verify setup instructions actually work (e.g. confirm an API accepts the field) before writing them down. It should be straightforward for a QA engineer to run through the list start to finish.
- **PRD-derived work: AC scope = PRD scope.** Do not retroactively add things to the AC that were not part of the PRD — conveniences, refactors, or nice-to-haves made in the course of the MR do not become new QA-verifiable requirements. (This has bitten us before: tickets accreted criteria beyond the PRD and QA was left validating claims nobody had signed up for.) Mention such extras in the MR description, not the AC.
- **Bug tickets: AC = the bug is gone.** Structure the criteria around *past behavior* (what was broken), *current behavior* (what QA should now observe), and *what changed*. Include a criterion that the originally-intended behavior adjacent to the fix still holds when the fix touches it (e.g. a filter regression fix also confirms the filter's original purpose), but do not expand into unrelated verification.

### Alternative Transitions

| Transition | ID | From → To |
|-----------|-----|-----------|
| MR Fail | `121` (from Technical Review) / `131` (from Merged) | Technical Review/Merged → In Progress |
| Rework | `181` (from Done) / `221` (from Quality Review) | Done/Quality Review → In Progress |
| QA Block | — | Quality Review → Blocked |
| Stop Work | `111` | In Progress → To Do |
| Work Block | `201` (from To Do) / `141` (from In Progress) | In Progress/To Do → Blocked |
| Backlog | `2` | To Do → Backlog |

### Reverting from Done

| Transition | ID | Destination |
|-----------|-----|------------|
| Rework | `181` | In Progress |
| Reopen | `81` | Reopened |
| QA | `231` | Quality Review |

### Closing a Ticket (Distinct from "Done")

"Closed" = work will NOT be completed. "Done" = work completed successfully. These are completely different statuses.

Path to close:
1. Return ticket to "To Do" (use "Stop Work" id: `111` from In Progress)
2. From "To Do": use "Close" transition (id: `191`)

Common close resolutions: "Won't Do", "Duplicate", "Cannot Reproduce"

## Epic Sizing & Story-Point Estimation

Sourced from the Engineering (`EN`) Confluence space. A canonical quantitative definition of the T-shirt
sizes **has not been located yet** — one may well exist (a team wiki, the Jira field config, a sizing
rubric) that simply hasn't been found and linked here. If you need the authoritative scale, it's worth
searching for. Until it surfaces, size **relative to peer epics**.

### Epic shaping & sizing policy (work under our purview)

When assigned work needs shaping into an Epic:

- Scope each Epic to be **independently deployable** and **separable for organizational traceability** — so a
  specific Epic ticket # can be referenced at a production deployment.
- An Epic represents one coherent, independently deployable iterative step; its stories are pieces that don't
  make sense to deploy on their own or execute out of order — that interdependence is *why* they're bundled
  under one Epic.
- **Never** let an Epic sit open and idle for months. Size it to flow shaping → development → production
  cleanly within an agile cycle, then close.
- Target roughly **15–40 story points per Epic** (wide range for now; may narrow later) — big enough to hold
  several stories, small enough to finish in a cycle or two.
- Epics may **bundle work across multiple projects/repos** and do **not** have to split frontend vs backend —
  that split is situational, not a rule. (Parcel Phase 1 split FE/BE because the two were separately
  deployable and separately owned; the per-requirement epics `GLOB-3930`↔`GLOB-4588`, `GLOB-4613`↔`GLOB-4672`,
  `GLOB-4614`↔`GLOB-4673`, `GLOB-4615`↔`GLOB-4674` are 1:1 BE↔FE pairs.)
- When a counterpart team uses per-requirement epics, **mirror with a 1:1 paired epic** (linked "relates to")
  to keep deployment tracking clean.

### Epic intake → delivery workflow

Per **Jira Epic Workflow**:

`Open → Needs Requirements (if needed) → Ready for Sizing → T-Shirt Sized → In Shaping → Shaped → In Development → Dev Complete → Quality Review → Release Candidate → Released to Production`

- **Ready for Sizing** — defined enough for dev leads to estimate.
- **T-Shirt Sized** — dev leads assign a rough size (XS / S / M / L / XL) in the **T-Shirt Size** field
  (`customfield_10394`). *Dev leads set this status* — not individual contributors by default.
- **In Shaping / Shaped** — ShapeUp shaping breaks the epic into stories.
- An epic typically only appears on the team **kanban board columns once it reaches In Development**; earlier
  planning statuses live in the board's **Backlog**.

### STORY workflow statuses differ from epics (verified 2026-07-27 via acli)

Stories/tasks do NOT use the epic status names. The story flow is:

`To Do → In Progress → Technical Review → Merged → Quality Review → Done`

- There is **no "In Development", "Dev Complete", or "Release Candidate" on stories** — acli/API transitions to those names fail with "No allowed transitions found". The dev-active status is `In Progress`; the QA-handoff parking status is `Merged` (reached only via `Technical Review` — step through both when advancing from In Progress).
- Failed-QA rework: the transition from Quality Review back to `In Progress` is named **"Rework"**.
- Mike's stop point on stories is `Merged` (analogous to epics' Dev Complete); QA moves `Merged → Quality Review → Done`.
- `acli jira workitem transition --key <KEY> --status "<exact status name>" --yes` — status names are the exact ones above.

### Who moves an epic through which statuses — MIKE STOPS AT DEV COMPLETE

Validated against the GLOB-4588/GLOB-4674 audit trails (2026-07-23):

- **Mike (epic owner) advances an epic only as far as `Dev Complete`.** Parking there IS the signal to QA.
- **QA engineers** (e.g. Lana Kukharchyk, Vinh Tran) own `Dev Complete → Quality Review → Release Candidate` — they move it after their verification passes.
- **QA manager / release** (Susan Oakes) owns `Release Candidate → Released to Production` (the terminal status), typically in release-day batches.
- **NEVER transition an epic (or story) through the QA statuses on Mike's own initiative.** Narrow exception, per Mike (2026-07-23): changes with exclusively developer-facing impact — documentation updates, build tooling, CI configuration — may bypass QA (stories: use the `211` QA-bypass transition).
- Cautionary tale: Mike self-moved GLOB-4588 to Release Candidate on 2026-07-14; QA (Lam) flagged it; it took the awkward walk-back via Open (`RC → Open → re-walk to In Development`) to fix — there is no direct backward transition from Release Candidate.

### FP kanban board (board 678) — membership criteria & transition IDs

The team kanban board is `https://bstock.atlassian.net/jira/software/c/projects/FP/boards/678`. Validated empirically 2026-07-20 (full-field inspection of board-resident epics):

- **Epics are created in the `GLOB` project, never in `FP`** (per Mike, 2026-07-20). GLOB epics carry the **Pod** select field `customfield_11053` — Mike's pod is **"Payment and Foundations"** (option `11398`). FP issues have no Pod field at all (that's how you know an epic landed in the wrong project). Child stories/tasks/bugs live in `FP` and are parented to the GLOB epic (cross-project parenting works via the `parent` field).
- Board-resident epics also carry **`Components: kanban`** (component ids: `11289` in GLOB, `11322` in FP) and reach the board columns at **status In Development** (id `10295`). Set these at creation via the `additionalAttributes` object of an `acli jira workitem create --from-json` payload — the same object also accepts `"parent": {"key": "GLOB-1987"}` for cross-project epic parenting at create time (verified 2026-09-30; the template's `parentIssueId` is sub-task-only), e.g. `"additionalAttributes": {"components": [{"name": "kanban"}], "customfield_11053": {"id": "11398"}}` — or afterwards with `jira-api PUT '/rest/api/3/issue/KEY'` (`acli workitem edit` cannot set custom fields).
- **NEVER "move" an issue across projects by recreating it and re-parenting children** — the REST API has no true move; recreation loses history and leaves a zombie. Zombies are effectively **permanent**: Mike lacks issue-delete permission (verified 2026-07-20 — `acli jira workitem delete FP-2570` → "You do not have permission to delete issues in this project"), and unnecessary tombstones hurt auditability and add noise to the tracker. STOP and ask Mike to run the Jira UI Move wizard instead. (Clone-and-reparent only with his explicit permission.)
- The board's exact filter JQL has not been read directly — `acli jira board get --id 678` doesn't expose the filter id, and the board-configuration REST endpoints are not reachable with the available credentials. Capture it from Board settings → General in the UI and update this section.
- **Epic transition path** (workflow ids, validated on both GLOB and FP epics): Open → `211` "Ready for Sizing" → `201` "Sized" (→ T-shirt Sized) → `161` "Dev Started" (→ In Development). "In Shaping"/"Shaped" are optional intermediate stops, not required hops.
- **Story transition path** (validated, FP): To Do → `11` "Start Work" (→ In Progress) → `21` "Merge Request" (→ TECHNICAL REVIEW). T-Shirt Size option ids: XS `11033`, S `10839`, M `10840`, L `10841`, XL `10842`.

### T-shirt size field

- Field: `customfield_10394` ("T-Shirt Size"), options **XS / S / M / L / XL**.
- Quantitative definition of each size: **not found yet** (see note above) — until located, estimate
  **relative to peer epics**. Observed reference points: `GLOB-3930` (Parcel Phase 1, Backend) = **L**;
  `GLOB-2842` = **M**; `GLOB-4588` (Parcel Phase 1, Frontend) = **M**.

### Story points

> **Hopper, 2026-12-01: points are not expected on tasks and are not set** (Alvaro). The policy below is how estimation worked in Jira, kept in case points come back.

- Scale: **Fibonacci** (1, 2, 3, 5, 8, 13, …). Field: `customfield_10049`.
- **Estimate the effort assuming the engineer is NOT using AI assistance** — i.e. how much effort the story
  would take *without* Claude Code / Codex / Cursor. This is a deliberate current policy: points are held to
  a pre-AI baseline so that **velocity** (the term for story points closed per sprint, tracked over time)
  trends upward, and that increase can be attributed to AI tooling. The VP of Engineering uses this signal to
  quantify company-wide productivity gains and justify AI token spend. **Do not deflate an estimate just
  because AI will make the work fast** — size it as the pre-AI effort.
- **The old "split anything over 13 points" rule is relaxed.** Per-sprint point ceilings are now higher, and
  larger **vertical slices** can be taken on as single stories rather than chopped into bite-sized chunks —
  AI lets an engineer carry more in parallel and tackle bigger slices than was practical before adoption. The
  ShapeUp "5–8 points is the sweet spot" note (per **ShapeUp at B-Stock**) is now a historical reference
  point, not a hard cap.
- **QA-handoff threshold** (per **QA Handoffs**, Confluence page last revised Jan 2025): an epic/feature totaling **≥ 25 story points requires a QA
  handoff** (a recorded Zoom with QA Manager, Release Manager, Product; epic gets a `QA-Handoff` label); **≤ 24 makes it optional**. **CURRENCY CAVEAT (Mike, 2026-07-23): team processes are in heavy flux and this threshold may no longer be a valid qualifier** — GLOB-4674 (30 pts) reached Released to Production with story-level QA verdicts and no handoff meeting. Don't assert the threshold as binding; verify with QA (Lana/Susan) before scheduling one.

### Reference docs (Confluence → Engineering space)

| Doc | URL |
|-----|-----|
| Jira Epic Workflow | https://bstock.atlassian.net/wiki/spaces/EN/pages/3260448770 |
| Epic Documentation Process (Pre-Development) | https://bstock.atlassian.net/wiki/spaces/EN/pages/3255861267 |
| QA Handoffs | https://bstock.atlassian.net/wiki/spaces/EN/pages/3253043214 |
| ShapeUp at B-Stock | https://bstock.atlassian.net/wiki/spaces/EN/pages/2542567478 |

## Ticket Creation Guidelines

### Issue Type Default

Always use **Story** (id `10010`), never **Task** (id `10006`). This applies to all B-Stock projects.

### Parent Epic Assignment

Most tickets (outside `BUGS` project) should have a parent epic.

**Catch-all epic — `GLOB-1987` "Optimization Cabal Work"** (also called the "Optimization Cabal board"): the standing home for **technical debt, performance improvements, developer-experience, tooling/CI, and small cross-cutting fixes** (e.g. CSP tweaks, dependency bumps, lint/format migrations). When a new ticket is clearly one of these tech-debt-class items, **default its parent to `GLOB-1987` without asking** — Mike does not need to restate it each time. Only ask about the parent epic when the work is feature/product work that plausibly belongs to a *specific* epic, or when the classification is genuinely ambiguous.

**Default project**: When creating tickets not immediately assigned to Mike, use `GLOB` project unless specified otherwise.

### Title Formatting & Prefix Policy

**Structure:** `[<scope tag(s)>] <Action verb> <concise description>`

Prefixes are **bracketed tags identifying the affected app, service, domain, or work-type**. A tag describes *what the work touches* and is independent of the Jira project key the ticket lives in — a Seller Portal ticket is tagged `[SP]` whether it's filed under `FP` or `GLOB`. Roughly half of recent tickets carry a leading bracket tag and the rest are plain descriptive titles, so tags are **encouraged but not mandatory**. Multiple tags stack left-to-right from broad to specific (e.g. `[3MP][Net Terms]`, `[Epic A][must-have]`).

After the tag(s), lead with an **action verb** (Fix, Update, Add, Remove, Audit, Investigate, Evaluate, Standardize, Harden…) and keep it concise.

**Canonical tags by category:**

*Work-type — how the ticket behaves in the workflow:*
| Tag | Meaning |
|-----|---------|
| `[SPIKE]` | Research / investigation / prototyping. Time-boxed, **not QA-testable** → see **Spikes** below. |
| `[SHAPE]` | ShapeUp shaping work (breaking an epic into stories). |
| `[UXD]` | UX design / exploration work. |

*Frontend apps — use the short code, never the long name (`[SP]`, not `[seller-portal]`):*
| Tag | App |
|-----|-----|
| `[AP]` / `[ACCT]` | Accounts Portal |
| `[BP]` | Buyer Portal |
| `[SP]` | Seller Portal |
| `[CSP]` | CS Portal |
| `[HP]` | Home Portal |
| `[fe-core]` | Frontend shared library — **lowercase is canonical** (`[FE-CORE]` appears in history; normalize to lowercase) |
| `[FE]` | General / cross-cutting frontend |

*Backend, services & platform:*
| Tag | Scope |
|-----|-------|
| `[3MP]` | The 3MP marketplace/platform **as a whole** (the system of microservices). Often stacked with a sub-domain: `[3MP erp]`, `[3MP][Disputes]`. |
| `[erp]` / `[3MP erp]` | ERP / NetSuite integration surface. |
| `[order-service]`, `[<name> svc]`, `[BE - …]` | A specific backend service (e.g. `[Account svc]`, `[Search svc]`, `[BE - ERP Service]`). |

*Domain / feature / initiative* — free-form domain tags are common and acceptable: `[Payments]`, `[Contracts]`, `[Net Terms]`, `[Disputes]`, `[Notifications]`, `[Order]`, `[shipment]`, `[payment-methods]`, `[Credit Cards]`, `[Seller Collects]`; numbered initiatives like `[002-multi-currency]`; customer tags like `[Costco]`.

*Multi-scope* — combine with `/`, `+`, or stacked brackets: `[SP/CSP]`, `[CSP + BP]`, `[HP + ACCT]`, `[FE Portals]`.

**Not established conventions — don't invent these:**
- `[CI]` — **not used.** CI/pipeline work is tagged by the affected area (e.g. `[fe-core]`) or just described plainly. (See `gitlab-workflow.md` / `pipeline-polling.md` for CI ops.)
- Long-form app names (`[seller-portal]`, `[home-portal]`) — use the short codes above.

**Housekeeping convention:** a relocated/superseded ticket is renamed `[DO NOT USE - moved to FP-xxxx] <original title>` rather than deleted.

**Shaped-epic task enumeration** (mostly `GLOB`, AI-generated story breakdowns): tasks may carry a `T<n>:` sequence id, `[P]` (parallelizable), `[US<n>]` (user-story ref), and `[must-have]`/`[nice-to-have]` priority — e.g. `T156 [P] [US10]: Wire saved-view…`. Mirror the surrounding epic's scheme when adding to such an epic; don't impose it elsewhere.

**Examples:**
- `[fe-core] Fix logging context token + trace details`
- `[SP] Update deprecated 'legacyBehavior' Next Link component`
- `[3MP erp] Standardize order identifiers in invoice & payment queue failure logs`
- `[SPIKE] cs-portal Vitest migration: evaluate V8 vs Istanbul coverage provider performance`

### Spikes (research / investigation tickets)

There is **no "Spike" issue type** in B-Stock Jira — the available types are Epic / Story / Task / Sub-task / Bug. A spike is therefore an ordinary **Story** (the default type), distinguished purely by convention:

- **Prefix the summary with `[SPIKE]`** (uppercase). This title prefix — not a label — is the reliable signal across the project history. A `spike` label exists and is sometimes applied, but inconsistently; add it if you like, but the prefix is what defines a spike.
- **Story points still apply** — size the investigation effort like any story (Fibonacci, pre-AI baseline; see **Story points** above). Small spikes are commonly 1–3.
- **Spikes are not QA-testable.** Apply the **`nontestable`** label and close via **QA BYPASS** (see *QA Workflow Decision Logic*) rather than routing through Quality Review. Confirm with Mike before using QA BYPASS, per the workflow rules.
- **Description = research scope:** the question being answered, why it matters, and what's out of scope — *not* implementation steps. Capture the actual results/conclusion as a **comment** on the ticket once the research is done, so the finding is preserved for future reference.
- Give it a **parent epic** like any ticket (the catch-all `GLOB-1987` "Optimization Cabal" fits DX / performance / tech-debt research) and link related work with a **Relates** link.

Reference examples: `FP-1968` (Jest vs Vitest perf research), `FP-2256` (V8 vs Istanbul coverage), `GLOB-4479` (`[SPIKE]` Frontend Error Visibility).

### Sprint Assignment

To assign a ticket to the current sprint, set `customfield_10018` to a direct number (NOT an array). `acli jira workitem edit` cannot set custom fields, so use `jira-api`:

```bash
# ✅ Correct
echo '{"fields":{"customfield_10018":3660}}' | jira-api PUT '/rest/api/3/issue/FP-123'

# ❌ Wrong — an array is rejected
echo '{"fields":{"customfield_10018":[3660]}}' | jira-api PUT '/rest/api/3/issue/FP-123'
```

At creation time the same value goes in the `additionalAttributes` object of an `acli jira workitem create --from-json` payload.

**Note (2026-07): the Foundations Pod no longer runs sprints — work is tracked on a kanban board of epics.** `customfield_10018` is generally no longer set. The mechanics above remain only for the rare case a sprint field is still required. `~/.claude/caches/bstock-assignments-cache.md` no longer contains a sprint ID.

## Atlassian Tooling Limits

Two classes of limit: **platform** facts (true regardless of client) and **acli** edges (where you drop to `jira-api`).

### Platform limits

#### Issue Links — CAN be created programmatically

Verified 2026-06-03 (Relates + Parent-Child created successfully). Common link type IDs:

| Link Type | ID | inward / outward |
|-----------|-----|------------------|
| Relates | `10003` | relates to / relates to |
| Blocks | `10000` | is blocked by / blocks |
| Parent-Child | `10208` | is child of / is parent of |
| Duplicate | `10002` | is duplicated by / duplicates |
| Cloners | `10001` | is cloned by / clones |

```bash
acli jira workitem link create --out FP-123 --in FP-456 --type Blocks --yes   # NOTE: `link create` rejects --json ("unknown flag"); omit it (verified 2026-09-30)
acli jira workitem link type --json          # list available types
acli jira workitem link list --key FP-123    # existing links on an issue
```

**Direction semantics (counter-intuitive — re-verified 2026-08-25 after getting it backwards on 15 links):** the **inward issue is the SUBJECT of the outward verb.** Jira displays the *outward* description ("blocks") on the *inward* issue and the *inward* description ("is blocked by") on the *outward* issue. So:

- REST `POST /rest/api/3/issueLink` with `{"type":{"name":"Blocks"},"inwardIssue":{"key":"A"},"outwardIssue":{"key":"B"}}` → **A blocks B** (A = blocker, B = blocked). Mnemonic: *inwardIssue = the one doing the verb*.
- acli mirrors that: `--in` = inward issue = blocker, `--out` = outward issue = blocked; `--type` takes the outward description. `acli jira workitem link create --in A --out B --type Blocks` → "A blocks B". (An earlier version of this note had the acli example reversed.)
- Parent-Child: `--in` = parent ("is parent of"), `--out` = child.

Getting these backwards silently creates the inverse relationship with no error. After a batch, **verify from the blocked side**: `jira-api GET /rest/api/3/issue/B?fields=issuelinks` should show `inwardIssue: A` under the type's `inward` label ("is blocked by"). To fix a reversed batch, `DELETE /rest/api/3/issueLink/{id}` each link (ids come from the `issuelinks` field) and recreate — there is no in-place flip.

**Hierarchy caveat:** a Story cannot be a hierarchy `parent` of another Story — the `parent` field only accepts a higher level (Epic). To express "child of" between same-level issues (e.g. a Story under the GLOB-2674 umbrella Story), use a **Parent-Child link**, not the `parent` field.

#### Story Points on Bug issue types

`customfield_10049` (Story Points) cannot be set via API on `Bug` issue types in the `SPR` project:
- Works: Story, Task, Epic
- Fails: Bug (returns "Bad Request")

For Bug tickets, tell the user to set story points manually in the Jira UI.

#### No cross-project move, no delete

There is no true cross-project move in the REST API, and Mike has **no issue-delete permission** — see the board section above. Never clone-and-reparent without explicit permission.

### acli edges (drop to `jira-api`)

| acli can't | Use instead |
|---|---|
| `workitem search --fields` beyond the allowlist — only `key, issuetype, summary, status, assignee, priority, reporter, creator, labels, description` are accepted (no `created`/`updated`/`parent`/`customfield_*`) | `jira-api POST '/rest/api/3/search/jql'` with `{"jql":"…","fields":[…],"maxResults":50}`. Token-based paging: re-POST with `nextPageToken` until `isLast`; `total` is always `null`. The old `GET /rest/api/3/search` is 410 Gone. |
| Set **any** custom field via `workitem edit` (its `--from-json` schema has no `additionalAttributes`) | `echo '{"fields":{"customfield_10049":5}}' \| jira-api PUT '/rest/api/3/issue/KEY'` (204, empty body) |
| List available transitions for an issue | `jira-api GET '/rest/api/3/issue/KEY/transitions'` — then `acli jira workitem transition --key KEY --status "<name>" --yes` (acli takes the target status *name*, not a transition id) |
| Look up a user's accountId | `jira-api GET '/rest/api/3/user/search?query=<name-or-email>'` |
| Fetch createmeta (which fields a project/issue-type accepts) | `jira-api GET '/rest/api/3/issue/createmeta/FP/issuetypes'` and `…/issuetypes/<typeId>` |
| Upload attachments, embed media, threaded comment replies | `jira-attach` — see `references/jira-attachments.md` |

Custom fields **can** be set at creation time: `acli jira workitem create --from-json` accepts an `additionalAttributes` object (`--generate-json` prints the template to stdout).

**JQL gotchas (verified 2026-08-25):** `created >= -18M` silently returns zero rows via `POST /rest/api/3/search/jql` — use day units (`-540d`). `\[` is an illegal JQL escape, so `summary ~ "\[CI\]"` is rejected; search the bare word instead. `text ~` tokenizes hyphenated/dotted terms (`common-ci`, `deploy.js`) into noisy partial matches — prefer `summary ~ "…"` for precision. Confluence CQL needs a quoted phrase for hyphenated terms: `text ~ "\"common-ci\""`. Attachment downloads 302 — `jira-api GET '/rest/api/3/attachment/content/<id>' -L`.

### Keep field lists tight

Unbounded issue reads can exceed 40,000 tokens. `acli jira workitem view` defaults to `key,issuetype,summary,status,assignee,description` — always pass `--fields` explicitly:

```bash
acli jira workitem view FP-123 --fields "summary,status,created,updated,description,assignee" --json
```

`view`'s `--fields` is unrestricted (any field including `customfield_*`, plus `*all` / `*navigable` / `-field` exclusions) but takes **one key per call**. The same discipline applies to `workitem search --fields` and `jira-api` search payloads.

### When tooling limits block a task

1. Provide manual instructions with specific steps
2. Include resource URLs to relevant Jira interfaces
3. Offer to open URLs using macOS `open` command
4. Document the limitation for future reference

## Common Jira Projects

| Key | Team/Purpose |
|-----|-------------|
| `FP` | Foundations Pod — Mike's primary team |
| `BP` | Buyer Pod |
| `SP` | Seller Pod |
| `SPR` | Team Sprinters — Mike's former team |
| `MULA` | Team MULA |
| `TBD` | Team TBD |
| `ZRO` | Team ZERO |
| `WRH` | Team WRH |
| `GLOB` | 3MP Global |
| `BUGS` | Bug Triage Project (different workflow!) |
