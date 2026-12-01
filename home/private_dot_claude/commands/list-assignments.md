---
argument-hint: [force|refresh|refetch]
description: Generate an epic-grouped summary of my current Hopper assignments with 48-hour caching
---

Please generate a summary of my current assignments, grouped by epic, from **Hopper** (B-Stock's work tracker; Jira was frozen on 2026-12-01 and is no longer the source). Access is through `mcporter`, as described in the `bstock-engineering` skill's `references/hopper-workflow.md`:

```bash
mcporter call hopper.find_bugs --output json --no-oauth --args '{"scope":"all","hopql":"<query>","limit":100}' \
  | jq -c '.rows[] | {key, kind, status, title, project, updated: .updated_at[:10]}'
```

- Me: `mike.greiling@bstock.com` (HopQL short name `mike.greiling`).
- The default projection has `key`, `kind`, `status`, `severity`, `title`, `updated_at`, `project` (and `rollup` on epics). Add `"verbose": true` only when you need `parent_ref`, `developer`, `claimed_by` or `points`, and then always pipe through `jq` to keep just those fields; verbose rows include the full description.
- The response carries a real `total`, plus `has_more` and `next_offset`; page with `"offset"`.
- If a call reports an auth problem, stop and ask me to run `mcporter auth hopper`.

> **Workflow note:** there are no sprints. Work is epics I own, with child tasks and bugs under them, plus items I hold directly.

## Caching Behavior

- **Cache Duration**: Assignment data is cached for 48 hours in `~/.claude/caches/bstock-assignments-cache.md`
- **Cache Override**: Pass `force`, `refresh`, or `refetch` as `$ARGUMENTS` to bypass cache and fetch fresh data
- **Cache Display**: When using cached data, show the timestamp of when the data was last fetched
- A cache written before 2026-12-01 holds Jira keys. Treat it as stale and refetch.

## Implementation Steps

1. **Check Cache First**:
   - Read `~/.claude/caches/bstock-assignments-cache.md`.
   - If `$ARGUMENTS` contains `force`, `refresh`, or `refetch`, skip the cache and fetch fresh.
   - If the cache exists, is <48 hours old and holds Hopper keys, display the cached results with their timestamp.
   - Otherwise fetch fresh (steps below) and rewrite the cache.

2. **Fetch my open epics**:
   `developer = mike.greiling AND kind = epic AND bucket = open ORDER BY updated DESC`
   Each epic row has a `rollup` (`total`, `open`, `done`, `percent_done`, `by_status`). Collect the keys → EPIC_KEYS.

3. **Fetch the children of each of my epics** (all children, any owner or status), one query per epic:
   `epic = <EPIC_KEY> ORDER BY status ASC` with `"verbose": true`, projected through `jq` to `{key, kind, status, title, developer, claimed_by, points}`.
   **Skip the catch-all epic `GLO-596` "Optimization Cabal Work"** here: it has hundreds of children from every pod. Show it as one line with its rollup, and list only my own open items under it (they come back in step 4).

4. **Fetch my open non-epic items**:
   `(developer = mike.greiling OR claimed_by = mike.greiling) AND kind != epic AND bucket = open ORDER BY updated DESC` with `"verbose": true`, projected to `{key, kind, status, title, parent_ref, parent_project, points}`.
   Bucket each by its epic:
   - `parent_ref` names one of EPIC_KEYS (by Hopper key, or by the Jira key an imported epic carries, such as `GLOB-1987` for `GLO-596`) → already listed under step 3.
   - `parent_ref` names another epic → fetch that epic (`get_bug`, or HopQL `jira = <KEY>` when the value is a Jira key) and render it under a header labeled "Not assigned to me", listing only my items beneath.
   - no `parent_ref` → **items with no epic**.

5. **Fetch recently completed (light detail, last 30 days)**:
   `(developer = mike.greiling OR claimed_by = mike.greiling) AND status = closed AND updated > -30d ORDER BY updated DESC`
   Imported items closed in Jira before the cutover also match if they were touched recently; that is fine.

6. **Rewrite the cache** `~/.claude/caches/bstock-assignments-cache.md` with the rendered snapshot and a fresh ISO timestamp.

7. **Present the summary**:
   - Start with the data-source indicator:
     - Cached: "📋 **Cached Results** (last updated: [timestamp], [age] ago)"
     - Fresh: "🔄 **Fresh Results** (fetched at [current timestamp])"
   - **Active** section:
     - Each of my epics: `KEY — title (status, N% done)`, then its children as bullets: `* KEY — title (status)`. Annotate a child `[not mine: <developer>]` or `[unowned]` when its developer is not me.
     - Epics not assigned to me but with my children: header `KEY — title — Not assigned to me`, then only my items beneath.
     - `### Items with no epic (assigned to me)`: flat bullet list with status.
   - **Recently Completed (last 30 days — light detail)**: flat, status only.
   - Show `points` only where set. Order epics by how far along they are.
   - Write every key as a link: `[F00-3860](https://hopper.bstock.io/F00-3860)`.

## Notes

- Hopper statuses, in order: `proposed`, `actionable`, `claimed`, `fixing`, `in_review`, `fixed` (merged), `deployed` (on dev), `testing`, `promotable`, `closed`; parked or ended: `blocked`, `deferred`, `rejected`, `superseded`. `bucket = open` covers everything not closed, rejected, superseded or deferred.
- `developer` says whose item it is; `claimed_by` says who is working it now. An item I own may be unclaimed.
- For how this worked against Jira (JQL, `jira-api`), see the git history of this file and the deprecated `references/jira-workflow.md`.
