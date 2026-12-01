---
argument-hint: "[days=14] - Look-back window in days for 'recent activity' section (default: 14)"
description: Weekly prep analysis for Optimization Cabal (Hopper epic GLO-596, formerly Jira GLOB-1987) board meeting - surfaces recent changes and highest-priority items
---

You are preparing a weekly prioritization briefing for the **Optimization Cabal** epic
(Hopper `GLO-596`, formerly Jira `GLOB-1987`) board meeting. This epic is a catch-all for tech debt, DX improvements,
and performance/optimization work across B-Stock's frontend ecosystem.

The goal is a **concise, actionable briefing** Mike can review in 5 minutes before
the meeting to have a good sense of the board's current state.

---

## Configuration

- **Recency window**: `$ARGUMENTS` days (default: 14 if not specified or if `$ARGUMENTS` is empty)
- **Tracker**: Hopper (Jira was frozen on 2026-12-01). Access through `mcporter`, per the `bstock-engineering` skill's `references/hopper-workflow.md`. If a call reports an auth problem, stop and ask Mike to run `mcporter auth hopper`.
- **Epic**: `GLO-596` "Optimization Cabal Work" (this is the old Jira `GLOB-1987`; its children live in `fp`, `glob`, `bp`, `sp`, `c3` and `devops`)
- **Open statuses**: `proposed`, `actionable`, `claimed`, `fixing`, `in_review` ("To Do" in Jira became `proposed`; "In Progress" became `fixing`). Deferred items are parked and listed separately.

---

## Implementation Steps

### 1. Determine recency window

Parse `$ARGUMENTS` for a number (e.g. `7`, `14`, `30`). Default to **14** if absent.

### 2. Fetch data with two HopQL queries

Issue them in one Bash call or parallel tool calls, and pipe each through `jq` so the raw JSON never enters context. `verbose: true` returns every column including the full description, so always project.

**Query A — Recent Activity** (open items modified within the recency window):
```bash
mcporter call hopper.find_bugs --output json --no-oauth --args '{"scope":"all","verbose":true,"limit":30,"hopql":"epic = GLO-596 AND status IN (proposed, actionable, claimed, fixing, in_review) AND updated > -14d ORDER BY updated DESC"}' \
  | jq -c '.total, (.rows[] | {key, kind, status, title, developer, claimed_by, updated: .updated_at[:10], severity})'
```
(substitute the actual window for `-14d`)

**Query B — Full Open Board** (all open items, most-recently-modified first), `limit: 50`, adding `summary` and a truncated description for the analysis step:
```bash
mcporter call hopper.find_bugs --output json --no-oauth --args '{"scope":"all","verbose":true,"limit":50,"hopql":"epic = GLO-596 AND status IN (proposed, actionable, claimed, fixing, in_review) ORDER BY updated DESC"}' \
  | jq -c '.total, .has_more, (.rows[] | {key, kind, status, title, developer, updated: .updated_at[:10], summary, description: (.description // "" | .[0:1500])})'
```

If `has_more` is true and you need more, repeat with `"offset": <next_offset>`. The response's `total` is the real count of open items.

Imported items updated by the Jira import itself (2026-11-20 and 2026-11-24) will show those dates as `updated`; do not read that as human activity.

### 3. Analyze using parallel sub-agents (Agent tool)

Split Query B results into 2-3 batches and analyze each in parallel using
the `Agent` tool with `subagent_type: "general-purpose"`. Each sub-agent
should score tickets using this rubric:

**Effort scoring:**
- **Low** — Scoped to 1-2 files, config changes, documentation, or well-defined refactors
  with a clear implementation path (< 1 day of work)
- **Medium** — 3-10 files, some cross-portal coordination, or moderate complexity (1-3 days)
- **High** — Architectural changes, requires cross-team coordination, many unknowns,
  or touches many files across multiple portals (3+ days)

**Impact scoring:**
- **High** — Performance improvement for users or developers, unblocks other work,
  eliminates recurring pain/toil, affects all portals or most developers
- **Medium** — Improves DX or UX for a subset of users/devs, reduces tech debt in
  one area, enables future work
- **Low** — Minor cleanup, process improvement, low visibility, or backend-only

**Frontend relevance** (apply a multiplier):
- Work in fe-core, portals (home/buyer/seller/cops), CI/DX tooling = **Relevant**
- Work in backend services (account-svc, listing-svc, ingestion, etc.) = **Less relevant**
  for Foundations Pod; note it but don't prioritize

### 4. Synthesize and produce output

Render the final briefing using the **Output Template** below.
Do not include raw JSON or verbose item descriptions — summarize concisely.

---

## Output Template

Use exactly this structure. Keep each section tight. Prefer bullet points over prose.

---

```markdown
# Optimization Cabal — Weekly Deck Shuffle
📅 [TODAY'S DATE] | Epic: GLO-596 | Open Tickets: [COUNT]

---

## 🆕 Recent Activity ([N] tickets modified in the last [WINDOW] days)

> Tickets that were **created or meaningfully updated** since the last meeting.
> Watch these — they're the board's current pulse.

| Ticket | Title | Status | Assignee | Last Modified |
|--------|-------|--------|----------|---------------|
| [KEY] | [Summary — truncated to ~60 chars] | [Status] | [Name or Unassigned] | [X days ago] |
...

**Highlights:**
- [1-3 bullet points calling out the most notable recent changes — e.g. newly created,
  status changed, important tickets that got assigned/unassigned, or anything surprising]

---

## 🎯 Top Quick Wins (Low Effort / High Impact)

> These are the tickets with the best effort-to-impact ratio.
> Recommend these for the upcoming sprint if unowned, or confirm they're progressing if assigned.

| # | Ticket | Title | Effort | Impact | Assignee | Status |
|---|--------|-------|--------|--------|----------|--------|
| 1 | [KEY] | [Title] | Low | High | [Name] | [Status] |
| 2 | [KEY] | [Title] | Low | High | [Name] | [Status] |
| 3 | [KEY] | [Title] | Low | Med  | [Name] | [Status] |
...

---

## 🔥 High Priority / High Impact (Worth Discussing)

> These may require more effort but are high value.
> Flag blockers, stalled tickets, or anything that needs an owner.

| Ticket | Title | Effort | Impact | Assignee | Notes |
|--------|-------|--------|--------|----------|-------|
| [KEY] | [Title] | [E] | [I] | [Name] | [One-line note] |
...

---

## ⚠️ Flags & Anomalies

> Issues that need attention beyond normal prioritization.

- **Stalled / In Progress but no recent activity:** [list items in `claimed`, `fixing` or `in_review` with no update in 2+ weeks]
- **Duplicate tickets:** [flag any tickets that appear to describe the same work]
- **Unassigned high-priority:** [list top unowned tickets that should have an owner]
- **Backend-only tickets on FE board:** [list any tickets that seem misplaced on this epic]

---

## 📊 Board Snapshot

- **Total open:** [N] tickets
- **In flight (`claimed` / `fixing` / `in_review`):** [N] (with a developer: [N], without: [N])
- **Not started (`proposed` / `actionable`):** [N]
- **Frontend-relevant:** ~[N]
- **Backend/other:** ~[N]

_Analysis focused on most recently modified tickets. Older tickets may exist on the board._
```

---

## Quality Checks

Before outputting:

1. **Keep it brief** — This is a meeting prep doc, not a deep audit. Each ticket title
   should be ≤ 60 characters in the table. Notes ≤ 1 sentence.
2. **Don't repeat yourself** — A ticket appearing in Quick Wins should not also appear
   in High Priority.
3. **Weight recency** — Tickets modified in the last 14 days should rank higher than older
   equivalents of similar effort/impact.
4. **Frontend-first perspective** — Mike is a frontend engineer on the Foundations Pod.
   Surface FP-* and frontend portal work prominently. Backend SP-*, BP-backend tickets
   can appear in the table but note them as less relevant.
5. **Be opinionated** — Don't hedge. Pick the top 5 quick wins. Give a clear recommendation,
   not a list of "maybe"s.
