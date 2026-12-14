---
name: bstock-engineering
description: This skill should be used when working on any B-Stock engineering task, including "create a merge request", "create MR", "push a branch", "create a branch", "check pipeline status", "monitor a release", "package release", "update changelog", "create a ticket", "file a ticket", "file a bug", "create an epic", "create a story", "create and claim a ticket", "claim a ticket", "assign a ticket", "transition a ticket", "move ticket to done", "mark ticket as complete", "what's in Hopper", "look up swagger", "API docs", "api-client", "microservice API", "B-Stock workflow", or any task involving GitLab, Hopper (B-Stock's work tracker, which replaced Jira on 2026-12-01), old Jira tickets, or B-Stock projects. Always load this skill when working in the bstock-projects directory.
version: 0.1.0
---

# B-Stock Engineering

This skill provides comprehensive guidance for B-Stock engineering workflows including GitLab operations, work tracking in Hopper, microservice API documentation, and release pipeline processes.

**Tracker status: Hopper is the tracker. Jira is deprecated** (mandated company-wide 2026-12-01; Jira is effectively read-only). Every Jira section in this skill is kept as a historical reference and is labelled as such. See *Work Tracking* below.

## B-Stock Ecosystem Overview

B-Stock uses microservices + frontend portals deployed to four environments:

- `bstock-dev.com` — auto-deployed after merging to `main`
- `bstock-qa.com`, `bstock-staging.com` — manual deployment
- `bstock.com` — production

Dev/QA environments require VPN access. The GitLab instance is at `https://gitlab.bstock.io`.

**Terminology: "Magento", "Legacy", and "Enterprise" are interchangeable** — all three refer to B-Stock's old PHP-based platform (hosted separately from 3MP), which the company has been migrating away from for several years. All new seller sign-ups land on 3MP (the microservices + Next.js platform), but legacy code still interacts with Magento services — e.g. the bridge service and the `ua_id` JWT claim ("token from enterprise" in account-service docs means a bridge/Magento-issued token). Mike does not have source access to the Magento codebase. Domain experts to consult: Alvaro, Justin James, Mary Gutierrez — and generally anyone at B-Stock 4–5+ years has worked on Magento to some degree.

## Mike's Projects

"My projects" refers to these six:

| Project | Type | Notes |
|---------|------|-------|
| `accounts-portal` | Vite portal | `/acct/*` URLs |
| `cs-portal` | Next.js portal | `/csportal/*` URLs |
| `seller-portal` | Next.js portal | `/sell/*` URLs |
| `home-portal` | Next.js portal | `/`, `/all-auctions/*`, `/buy/*` |
| `cops-portal` | Next.js portal | `/cops/*` URLs (Client Operations) |
| `fe-core` | npm package | Shared component + utility library |

Supporting libraries: `fe-scripts`, `code-quality` (formerly `bstock-eslint-config` — renamed; exports the org's primary **oxlint/oxfmt** presets, with eslint/prettier configs kept only as legacy compatibility exports)

Note: **`crosslister` is also a frontend Next.js portal** (`/crosslister/*` URLs, App Router, project id `888`) even though it doesn't follow the `*-portal` naming convention — treat it as a portal in any frontend-wide sweep. It is not one of Mike's six primary projects.

## Key Stable IDs (Quick Reference)

### GitLab

| Project | ID |
|---------|-----|
| `fe-core` | `506` |
| `code-quality` (was `bstock-eslint-config`) | `525` |

Full service project ID mapping (19 services) → see `references/project-ids.md`

### User Identities

- **GitLab username**: `mike.greiling` (ID: `421`) — B-Stock GitLab instance only
- **Atlassian user ID**: `712020:102e13ca-76c4-4a0c-89e1-c9fc45369c5d`
- **Atlassian cloud ID**: `8fd1c100-2018-43ac-bdc1-ca69369799c3`
- **Atlassian instance**: `https://bstock.atlassian.net`

### Hopper

| What | Value |
|------|-------|
| Site | `https://hopper.bstock.io` (an item's page is `https://hopper.bstock.io/<KEY>`) |
| Access | `mcporter call hopper.<tool> --args '<json>' --output json --no-oauth` |
| Mike as `developer` / `me` | `mike.greiling@bstock.com` |
| Audit name for `created_by` / `actor` | `mike.greiling@bstock.com:claude` |
| Pod | `pod_key: "foundations"` |
| Default project for Mike's tasks and bugs | `fp` (keys `F00-<n>`, the old Jira `FP`), since 2026-12-08. Not `mr-machine`, which is Forge's project and no longer in the Foundations pod |
| Default project for Mike's epics | `glob` (keys `GLO-<n>`) |
| Story points | not expected; do not set unless Mike asks |
| Tech-debt catch-all epic | `GLO-596` "Optimization Cabal Work" (the old Jira `GLOB-1987`); children set `parent_ref: "GLO-596"` |

Project choice, key codes for every project, and the Jira-to-Hopper map → `references/hopper-workflow.md`.

### Jira (deprecated — historical reference; do not write to Jira)

| Project | Key | ID | Board |
|---------|-----|----|-------|
| Foundations Pod (primary team) | `FP` | `10200` | `678` (kanban; board epics live in `GLOB` with Pod "Payment and Foundations" — see `references/jira-workflow.md`) |
| Team Sprinters (former) | `SPR` | `10059` | `59` |

**Jira custom fields**: Story Points: `customfield_10049` · Sprint: `customfield_10018` · Epic Link: `customfield_10013`

## Work Tracking: Hopper (Jira is deprecated)

- **B-Stock tracks work in Hopper.** "Ticket", "issue", "story", "task", "bug", "epic" and "item" all mean a Hopper item unless Mike names Jira. Never use GitLab Issues, and never use `glab` for ticket operations.
- **Load `references/hopper-workflow.md` before any tracker action**: filing, claiming, moving, searching, linking, or choosing a project. A request like "create and claim a ticket for X" (or "…in the fp project") is fully covered there; do it in Hopper without asking which tracker.
- **Jira is read-only history.** Do not create, edit, transition or comment on Jira tickets. A Jira key in conversation (`FP-123`, `GLOB-1987`, `BUGS-456`) refers to an old ticket: find its Hopper copy with the `jira = <KEY>` lookup in `references/hopper-workflow.md` and work on that. `references/jira-workflow.md` and `references/jira-attachments.md` describe how things used to work and hold the cached Jira IDs; they are not instructions.
- **Keys look alike but are different systems.** Hopper keys are a three-character code plus a number (`F00-3811`, `GLO-596`, `FEC-7`, `BUG-3320`, `DEV-5013`). Jira keys were the project key plus a number (`FP-4164`, `GLOB-1987`, `BUGS-6700`, `DEVOPS-4760`). `F00-` is Hopper and `FP-` is Jira. Never convert one into the other by editing the prefix; look it up.
- **File, claim and move Hopper items only on Mike's instruction.** A plain "create a ticket for X" for his own work in `fp` is filed directly and then shown to him; epics, items in another team's project, and items that name other people get a draft review first (see *Filing an item* in `references/hopper-workflow.md`).
- **In T3 Code, do not call `link_issue` (or `read_issue`, `create_issue`, `comment_on_issue`, `set_issue_state`) for Hopper items.** T3 Code only recognises its built-in trackers, so a Hopper URL or key always fails with "This is not a recognised issue URL" (verified in T3 Code's source 2026-12-03; no setting adds a tracker). Never work around it with a Jira or GitLab-issue URL. Instead: link the item's MRs to the thread (`link_pull_request`), which Hopper maps back to the item, and until an MR exists put the Hopper keys in the thread title (`t3_thread_update`, `action: "rename"`), for example `Consent analytics (F00-3880, F00-3881)`. Drop this bullet if T3 Code gains custom trackers or thread metadata.
- Every feature branch pushed to GitLab should have a corresponding MR.
- Every MR should be associated with at least one Hopper item.
- **Every QA-able item MUST have valid, QA-facing acceptance criteria BEFORE its MR is merged.** Merging auto-deploys to dev, and automated testing reads the item's `## Acceptance Criteria` section soon after. See *QA* in `references/hopper-workflow.md`.
- Always load the `bstock-merge-requests` skill before creating MRs with `glab mr create`.

## Verify Latest `origin/main` Before Planning or Exploration

Before doing **any** planning or codebase-exploration work on a B-Stock project, make sure you are reading the *latest* `origin/main` — not a stale local copy and not an unrelated feature branch. Planning against outdated code wastes effort: assumptions about dependency versions and related in-flight work get invalidated the moment implementation branches off a fresh `origin/main`.

For **each** project you inspect, check the current branch and working-tree state, then follow this ladder:

1. **Not on `main`** → Ask whether to switch to `main`. Exploration based on an unintegrated feature branch is almost never what we want. **Exception:** the task is explicitly meant to build *on top of* that feature branch — then stay, and say so.
2. **On `main`, clean working tree** → `git pull` to fast-forward to the latest `origin/main`.
3. **On `main` but dirty, OR on a feature branch you cannot switch away from** → `git fetch`, then inspect files as they exist on `origin/main` *without* checking out (e.g. `git show origin/main:<path>`, `git diff origin/main`, `git log origin/main`). This is the least-ideal path — note in your findings that it was used, and avoid it whenever a clean switch is possible.

**Never** base research or a plan on an outdated branch or a feature branch unless that is your explicit, stated intent.

## Current Assignments

To get Mike's current assignments, read `~/.claude/caches/bstock-assignments-cache.md`. This file is managed by the `/list-assignments` command, which refreshes it from Hopper. For a quick live answer, run `find_bugs` with `scope: "all"`, `view: "mine"` and `me` set to Mike's email (see `references/hopper-workflow.md`).

## Slack

The team's Slack workflows — key channels (`#fe-guild` for FE-wide MR review requests, `#foundation-pod` for pod business, `#bstock-campfire` for the Campfire Analytics contractor relationship, `#tech-availability` for stepping away), reaction-emoji conventions (`:white_check_mark:` = approved, `:merged:` = approved+merged, `:eyes:` = looking, `:thankyou:` = thanks), and rules for posting as Mike — live in `references/slack-workflow.md`. Load it before **any** Slack action — reading, posting, reacting, drafting, or scheduling — and before concluding something is impossible: many gaps the MCP tools can't cover are solved there via the bundled `scripts/slack-api.sh` (e.g. **drafting to a user or group Mike has never messaged** via `open-conversation` then the draft tool; thread-reply drafts; scheduled-message list/delete/reschedule; permalinks; reaction removal; mark-read; presence/status reads; guarded message delete/edit). Messages sent via the Slack MCP appear as Mike **with a visible "Sent using @Claude" footer**; reactions show no attribution. Only post or react on explicit instruction.

## People & Organization

`references/people-org.md` is the who's-who: org structure (pods, EMs, PMs, leadership), cross-system identity map (Slack/email/GitLab/Jira IDs, timezones), per-person dossiers (domain expertise, when to reach out, DM channel IDs), service gatekeepers (who gates LaunchDarkly, Datadog, GA/GTM, releases, QA, IT, access grants), and recurring meetings. Consult it whenever a task involves **any named colleague** ("catch me up on X and Mary", "draft a message to Sohil"), routing a question ("who should I ask about schema changes?"), access/permissions, or org/team/meeting context.

**Do NOT ingest the whole file into the main context.** It is large (~15k tokens) and mostly irrelevant to any single question. Default access pattern: dispatch a small explorer/sub-agent (e.g. the Explore agent type) to read it and return only the slice you need — a person's IDs, a gatekeeper answer, a pod roster — or run a targeted `grep` on the file for a name/ID. A direct full Read is justified only for whole-document maintenance (reconciling a new org-chart export, restructuring).

**Standing order — keep it correct.** This document is information-dense and fragile to org churn (hires, departures, promotions, re-orgs). Whenever ANY source — a Slack interaction, a Jira assignment, a meeting, an MR review, or a sub-agent's synthesized answer — reveals that something in the file is stale, wrong, or missing (a person's role, team, expertise, a collaboration relationship, an ID), correct or extend the file as part of that task, and date snapshot-type facts. This applies equally when the error surfaces indirectly (e.g. a sub-agent's summary contradicts observed reality): fix the source document, not just the answer. Likely future direction (not yet done): splitting it into smaller purposeful sub-documents (team leads, org-navigation advice, per-pod rosters).

## Workflow Reference Files

Load the appropriate reference file when performing these tasks:

| Task | Reference File |
|------|---------------|
| GitLab MR creation, branch naming, pipeline ops | `references/gitlab-workflow.md` |
| **Work tracking (Hopper):** filing tasks, bugs and epics, choosing a project, claiming, lifecycle moves, searching (HopQL), MR linking, QA, the Jira-to-Hopper map | `references/hopper-workflow.md` |
| *Deprecated, historical:* how Jira tickets, transitions, QA, epic sizing and story points worked; cached Jira IDs; reading old tickets | `references/jira-workflow.md` |
| Package versioning, release pipeline, changelog | `references/release-pipeline.md` |
| Swagger docs, microservice API lookup | `references/api-docs.md` |
| All stable project IDs and cached values | `references/project-ids.md` |
| GitLab MR required-approver lookup, SME/code-owner routing | `references/mr-approval-rules.md` |
| Waiting for / polling CI pipelines & jobs (background task) | `references/pipeline-polling.md` |
| Filing DevOps requests (GCP/IAM/access) + owner ping pattern | `references/devops-tickets.md` |
| Slack channels, review requests, reaction emojis | `references/slack-workflow.md` |
| People, pods, gatekeepers, meetings, cross-system IDs | `references/people-org.md` |
| FE Guild meeting: agenda reminder, post-meeting Confluence notes processing | `references/fe-guild-meeting.md` |
| *Deprecated, historical:* Jira attachment upload and media embeds (still useful for downloading attachments from old tickets) | `references/jira-attachments.md` |

## Tool Preferences (GitLab, Hopper & Atlassian)

Prefer purpose-built CLIs — `glab`, `gh`, `acli` — over hand-rolled HTTP. Raw `curl` against an API endpoint is a **last resort**, only when no CLI or bundled script covers the operation.

- **GitLab**: `glab` (authenticated to `gitlab.bstock.io`) is the tool for all GitLab work — reads, routine ops, CI polling (see `references/pipeline-polling.md`), and MR creation. Use it freely; it keeps responses out of the context window. Anything the subcommands don't cover directly is reachable via `GITLAB_HOST=gitlab.bstock.io glab api <endpoint>`.
- **Hopper**: the `mcporter` server named `hopper` (`mcporter call hopper.<tool> --args '<json>' --output json --no-oauth`), never the in-session Hopper MCP connector or plugin tools, and never `curl`. Details and the auth-failure procedure are in `references/hopper-workflow.md`.
- **The Jira bullets below are for READING old tickets only** (Jira is deprecated; see *Work Tracking*). Confluence is still live and unaffected.
- **Jira**: `acli` is **the** tool — searches (`acli jira workitem search --jql … --json`), issue reads (`workitem view KEY --fields … --json`), create/edit, comments, links, transitions, assignment, and bulk operations over a JQL/filter set. Always pass `--json`; the default table output is unparseable, and the short flags are inconsistent (on `search`, `-j` means `--jql`). Liveness probe: `acli jira auth status`.
- **Jira gaps → `scripts/jira-api`** (on PATH as `jira-api`; `jira-api METHOD PATH`, JSON body on stdin). Use it for what acli can't do: JQL searches needing fields outside acli's 10-field allowlist (`POST /rest/api/3/search/jql`), **any custom-field edit** (story points/sprint/epic link — `acli workitem edit` cannot set them), transition listing, user lookup, createmeta, remote links, worklogs. It reuses acli's OAuth token from the keychain.
- **Confluence**: `acli confluence page view --id N --body-format storage --json` reads a page. Everything else (CQL search, space/page listing, create/update, comments) goes through `scripts/confluence-api` (on PATH as `confluence-api`), which needs a **personal Atlassian API token** — acli's OAuth scopes are rejected by the Confluence API. Setup: mint at <https://id.atlassian.com/manage-profile/security/api-tokens>, then `security add-generic-password -s atlassian-api-token -a mike.greiling@bstock.com -w '<token>'`.
- **Jira attachments & media embeds**: `acli` can only list/delete attachments. Use the bundled `scripts/jira-attach` (also on PATH as `jira-attach`): upload, embed in a new comment or threaded reply (`--comment` / `--reply-to`), or losslessly append embeds to the description or an existing comment (`--append-description` / `--append-comment`). Full mechanism notes, capability matrix, and safe-editing recipes: `references/jira-attachments.md`.
- If Atlassian access fails, run `acli jira auth status`. If it reports unauthenticated, re-authenticate with `acli auth login` (opens a browser flow) — prompt Mike rather than trying to script it.
- The `bstock-common` plugin skills (`jira-create-stories`, `jira-create-epics`, `jira-story-pointer`, `jira-epic-sizer`) and any other skill still written against `mcp__atlassian__*` tools: the Atlassian MCP server has been **removed by design**. Load the `atlassian-mcp-shim` skill alongside them and translate every `mcp__atlassian__*` call per the shim — do not stop or report Atlassian as unavailable.
- **LaunchDarkly**: `ldcli` (official CLI, Homebrew) covers flag reads, per-environment status, toggles, and semantic-patch updates; load the `launchdarkly-cli` skill for B-Stock's project/environment keys, `jq` recipes, the audit-log helper, and the prod-flip approval rules.
- If a `glab` call returns 401/403, run `GITLAB_HOST=gitlab.bstock.io glab auth status`; re-authenticate with `glab auth login --hostname gitlab.bstock.io` if needed.

## Jira API Response Optimization (deprecated tracker — applies to reads of old tickets)

Always limit the fields you request — an unbounded issue read can exceed 40,000 tokens:

```bash
acli jira workitem view FP-123 --fields "summary,status,created,updated,description,assignee" --json
```

`workitem view`'s `--fields` is unrestricted (any field, including `customfield_*`, plus `*all` / `*navigable` / `-field` exclusions) but takes **one key per call**. Its default field set includes the full description, so pass `--fields` explicitly even for cheap lookups. The same discipline applies to `workitem search --fields` and to `jira-api` search payloads.

## Working Rules

- Always `cd` into project directories — never use `git -C /path` or similar flag-based approaches
- Run the repo's install after creating new branches or when encountering unexplained failures that could be caused by outdated or missing dependencies: `pnpm install` when the repo has a `pnpm-lock.yaml` (the frontend repos are migrating to pnpm 12 under FP-1830; npm is refused there with `EBADDEVENGINES`), otherwise `npm ci`
- **NEVER run build commands** (`npm run build`, `pnpm run build`, `next build`, `vite build`) — CI/CD handles builds

## Project Memory Files (AGENTS.md / CLAUDE.md)

The convention for B-Stock repos: agent guidance lives in a single `AGENTS.md` at the repo root (readable by any agent — Claude Code, Codex, Cursor, opencode), and there is **no `CLAUDE.md`**. `fe-core/AGENTS.md` is the reference example for content.

**No `CLAUDE.md` shim in new migrations (Mike, 2026-12-11).** Claude Code 2.1.277+ reads `AGENTS.md` natively when the project has no `CLAUDE.md` (see https://code.claude.com/docs/en/memory#agents-md), so the old `@AGENTS.md` shell is no longer written. First done this way in cms-portal !147. Details that matter:

- Repos migrated in July 2026 still carry a `CLAUDE.md` whose first line is `@AGENTS.md`. Those keep working; do not remove one unless Mike asks, and do not copy it into a new repo.
- Claude Code reads `AGENTS.md` **only when no `CLAUDE.md` exists in the working directory or above it**. A parent-directory `CLAUDE.md` (for example `bstock-projects/CLAUDE.md` on Mike's machine) suppresses a repo's `AGENTS.md` unless `/config` → "Project instructions" is set to load both (`claude-md-and-agents-md`). Mention this when it could explain missing repo guidance.
- Keep a `CLAUDE.md` only for guidance that is truly Claude-Code-specific and cannot live in `AGENTS.md` (high bar; usually nothing). If one is needed, its first line must be `@AGENTS.md`, because a `CLAUDE.md` turns the native `AGENTS.md` read off.
- When a migration omits the shim, say so in the MR description (reviewers used to the July pattern will look for it).

When migrating a repo's CLAUDE.md to this convention, use a **two-commit structure** so the change is reviewable: commit 1 moves the CLAUDE.md content to AGENTS.md **verbatim** (`git mv`, zero content changes, no replacement file); commit 2 makes all functional edits **in place**. Reviewers then see the real changes in one diff instead of comparing across files.

When editing an AGENTS.md (commit 2, or any later edit):

- **Priorities, in order**: (1) remove or correct **falsehoods** — verify each against `package.json` / CI config / the actual tree; (2) remove **fluff** only with a stated justification (a removal ledger in the commit body and MR description: each removed line/section → why it won't be missed); (3) **when in doubt, keep it**. Old CLAUDE.md files (written for 2024–25 models) are presumed rotted until verified.
- **Accuracy beats brevity.** Leanness is desirable but never a target that justifies deleting repo-specific tribal knowledge (enforced architecture patterns, contract surfaces, i18n message-ID systems, dual-router schemes, sandbox/guardrail rules that name repo specifics). Generic content that any frontier model already knows — tech-stack inventories, script listings restating package.json, accessibility/performance boilerplate, standard-pattern code samples — is fair game to prune, with a ledger entry. **Directory maps need a finer test**: an annotation-free tree that restates file names ("`hooks/` — custom React hooks") is prunable, but an annotated signpost map — where new code goes, colocation preferences, which dirs are generated, which feature owns what — is judgment an agent can't `ls` its way to, and stays (verify each entry against the tree first).
- **Pointers over caches**: prefer "Node version comes from `.nvmrc`" over embedding the value; restate a value only when it's load-bearing for orientation. Anything restated is a cache the file's maintenance note makes agents responsible for invalidating.
- **Preserve structure**: edit in place, keep headings/ordering, don't rewrite from scratch — the diff should be reviewable.
- **Don't duplicate skills**: MR/tracker/release/pipeline ceremony lives in this skill, `bstock-merge-requests`, and the `bstock-common` plugin skills that engineers pre-install. Repo memory files hold repo facts, not workflow instructions.
- If the repo's README references CLAUDE.md sections, update it to point at AGENTS.md.
- Every AGENTS.md **ends with this exact section** (add it if missing):

```markdown
## Maintaining this file

This is a living document — every claim in it should match the repo as it exists today. If you notice guidance here that contradicts the actual code or config, verify against the source of truth and correct this file in a small separate commit on your current branch (mention it in your MR); a known-stale claim is worse than none. Prefer pointing at sources (`.nvmrc`, `package.json`, CI config) over restating their values — anything restated here is a cache you are responsible for invalidating.
```


## Additional Resources

### Reference Files

For detailed workflow guidance, load:

- **`references/gitlab-workflow.md`** — glab configuration, MR conventions, branch naming, commit formatting
- **`references/hopper-workflow.md`** — Hopper, the work tracker: access through `mcporter`, where to file what, the Jira-to-Hopper map of projects, keys and terms, filing tasks/bugs/epics, claiming, lifecycle, HopQL search, MR conventions, QA, Forge
- **`references/jira-workflow.md`** — DEPRECATED, historical reference: Jira-era transitions, QA workflow logic, ticket creation guidelines, title/prefix policy, spike conventions, epic sizing & story-point policy, API limitations
- **`references/release-pipeline.md`** — Package version management, automated release pipeline, changelog requirements
- **`references/api-docs.md`** — Swagger documentation retrieval, service-to-project-ID mapping
- **`references/project-ids.md`** — Complete stable ID cache: all GitLab project IDs, Atlassian IDs, Jira field IDs
- **`references/pipeline-polling.md`** — Wait for CI pipelines/jobs via the bundled `gitlab-ci-poll.sh` background task (replaces the old `polling-agent`)
- **`references/slack-workflow.md`** — Slack channels, review-request workflow, reaction-emoji conventions, status/PTO conventions, posting-as-Mike ground rules
- **`references/people-org.md`** — who's who: org structure, pods/EMs/PMs, cross-system identity map, per-person dossiers, service gatekeepers, recurring meetings, access-request + IT-support processes (living document — amend freely)
- **`references/fe-guild-meeting.md`** — FE Guild meeting automation: pre-meeting agenda reminder to #fe-guild, post-meeting Confluence notes processing (agenda table, recording link, fresh Next Meeting slot)
- **`references/jira-attachments.md`** — DEPRECATED, historical reference: Upload attachments (`scripts/jira-attach`), embed media in comments/threaded replies/descriptions, ADF-laundering append recipe, acli keychain-token reuse, safe body-editing rules
