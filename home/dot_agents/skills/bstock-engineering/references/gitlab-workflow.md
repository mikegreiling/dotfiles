# GitLab Workflow Reference

## GitLab (glab) Configuration

B-Stock's GitLab instance is at `https://gitlab.bstock.io`. All GitLab work goes through the `glab` CLI, which stores its own credential for that host. Prefix commands with `GITLAB_HOST=gitlab.bstock.io` so `glab` targets the B-Stock instance regardless of the current directory. Anything a subcommand doesn't cover is reachable via `GITLAB_HOST=gitlab.bstock.io glab api <endpoint>`.

- Check auth with `GITLAB_HOST=gitlab.bstock.io glab auth status`; re-authenticate with `glab auth login --hostname gitlab.bstock.io`
- On 401/403 errors: re-run `glab auth status` and re-authenticate if the stored credential has expired
- Do not guess the user's username — ask if unknown
- Mike's GitLab username: `mike.greiling` (ID: `421`)

## Pipeline & Job Operations

Use `glab` for CI status and control:

- `GITLAB_HOST=gitlab.bstock.io glab ci list --ref main` — list recent pipelines on a ref
- `GITLAB_HOST=gitlab.bstock.io glab ci get` — detail for a pipeline (defaults to current branch; pass `--pipeline-id <id>` or `--branch <ref>`)
- `GITLAB_HOST=gitlab.bstock.io glab ci retry <job-id>` — retry a failed job

For long waits, use the background poller in `references/pipeline-polling.md` rather than polling inline.

### Merging

`glab mr merge <iid> --squash --remove-source-branch` merges an MR and works against the B-Stock instance.

**Policy:** merge only on Mike's explicit instruction for that MR — do not merge proactively. Once he says to merge, run the `glab` merge (or open the MR in the browser if he prefers to click through), then handle cleanup: verify the merge, pull latest `main`, and delete the local branch.

**Always verify a merge via the API — `glab mr merge` lies.** `glab mr merge <iid> --repo <path> --yes` can print `✓ Merged!` and exit 0 while GitLab silently refuses the merge server-side (observed 2026-07-16 with unmet approval rules: `detailed_merge_status: "not_approved"` — genuine conflicts DO error honestly, approval-gate refusals do NOT). After every merge command, confirm it actually merged: `GITLAB_HOST=gitlab.bstock.io glab api projects/<id>/merge_requests/<iid> | jq -r '.state'` must print `merged`. Before attempting a merge, check readiness with `... | jq '{detailed_merge_status, has_conflicts}'` Pushing new commits does **NOT** reset existing approvals on B-Stock projects (at most 1–2 repos are configured otherwise) — don't avoid fix-up pushes for approval-preservation reasons.

## MR Creation — Load the Skill First

**Always load the `bstock-merge-requests` skill before running `glab mr create`.** The skill provides B-Stock-specific guidance on title formatting, Hopper item references, template retrieval, checklist validation, and assignee configuration.

## MR Title Format

```
{SEMANTIC_PREFIX}: {HOPPER_KEY} {Brief description}
```

Semantic prefixes:
- `MAJOR:` — Breaking changes (API or major UI)
- `MINOR:` — New features (non-breaking)
- `PATCH:` — Bug fixes or minor improvements
- `NO-RELEASE:` — No user/consumer-visible changes (docs, tests, CI)

Rules:
- MR title MUST NOT exceed 128 characters
- A Hopper item key is required (bare, for example `F00-3860`; GitLab links it to Hopper) — ask for clarification or offer to file an item if unknown. Jira keys are no longer used for new MRs; look up the Hopper item for an old Jira key with HopQL `jira = <KEY>` (see `hopper-workflow.md`)
- `MAJOR` and `MINOR` MRs require a `CHANGELOG.md` entry or CI will fail

Examples:
```
MINOR: F00-79 Add risky buyers grid to CSP
PATCH: F00-123 Fix cookie consent banner styling
NO-RELEASE: F00-456 Update TypeScript strict mode config
```

## MR Default Configuration

When creating MRs with `glab mr create`, always include these flags:

```bash
GITLAB_HOST=gitlab.bstock.io glab mr create \
  -t "<title>" -d "<body>" \
  --assignee mike.greiling \
  --remove-source-branch --squash-before-merge \
  --target-branch main --yes
```

## MR Assignee

Always assign MRs to the creator via `--assignee mike.greiling`. There is no user-ID lookup dance — pass the username directly. (Mike's GitLab username is `mike.greiling`, ID `421`.)

## Branch Naming Convention

Format: `mg-HOPPER_KEY-kebab-case-description`

- `mg` = Mike's initials (always prefix)
- `HOPPER_KEY` = Associated Hopper item key (omit for ad-hoc work)
- Description = Short, succinct, kebab-case
- **Maximum 42 characters total**

Examples:
- `mg-F00-670-move-husky-to-eslint-config`
- `mg-F00-631-audit-order-query-augments`

(Branches from before 2026-12 carry Jira keys, `mg-FP-670-…`. Leave existing branches as they are.)

This convention overrides any repo-level branch prefix rules (e.g., `feature/<ticket>` directives in repo CLAUDE.md files).

Base new branches on the latest HEAD of `main`. Fetch before branching.

## Commit Message Formatting

Individual commits within a branch do NOT use semantic version prefixes. Use plain descriptive messages:

```
✅ Add TypeScript strict mode configuration
✅ Fix failing tests in ManifestTable component
❌ MINOR: Add TypeScript strict mode  (wrong — no prefix on commits)
```

Semantic prefixes belong only on **MR titles**, where they trigger automated versioning.

## After Pushing a Branch

Check if an MR already exists (the `git push` response will indicate this). If not, load the `bstock-merge-requests` skill first, then run `glab mr create` with the B-Stock conventions the skill provides.

## AI Code Reviewer — Trigger Semantics

The `ai-code-reviewer` bot reviews an MR only on the **draft→ready transition** — it does NOT re-review on ordinary pushes to an open, ready MR (verified 2026-07-16: three MRs got 4–6 fix pushes over 6+ days with zero bot activity; toggling draft→ready produced full fresh reviews within ~5 minutes on all three). To force a re-review after addressing its findings: `glab mr update <iid> --repo <path> --draft`, wait ~15s, then `--ready`. Its approval counts toward required-approval rules (typically 1 of 2), and it may reject with "Changes Requested" — read the findings; they're often legitimate (e.g. it caught a rebase-artifact `package.json` version regression). A rejected review does not block re-triggering after fixes. Approvals on these portal repos are NOT reset by pushes.

## Sub-Agent Preflight Verification

Before running parallel Task tool operations that use GitLab or Atlassian:

1. Verify GitLab: `GITLAB_HOST=gitlab.bstock.io glab auth status`
2. Verify Hopper: `mcporter call hopper.list_views --args '{"project":"fp"}' --output json --no-oauth` returns views, not an auth error. (Atlassian, only if the task reads old Jira tickets or Confluence: `acli jira auth status`.)
3. If GitLab is unauthenticated: re-authenticate with `glab auth login --hostname gitlab.bstock.io`. If Hopper reports an auth problem: ask Mike to run `mcporter auth hopper`. If Atlassian is unauthenticated: `acli auth login` opens a browser flow — prompt Mike rather than scripting it.

## Hopper/GitLab Integration

Every pushed branch should have:
1. A corresponding GitLab MR
2. At least one associated Hopper item, with its key in the MR title and its link first in the description

When creating an MR, suggest the Hopper item from Mike's open work (`find_bugs` with `view: "mine"`). If none matches, offer to file one in the `fp` project. Ask for verification before filing.

When an MR is ready for code review, move the item to `in_review` with `review_bug` and the MR's `mr_iid`; after a verified merge, `merge_bug`; once dev carries it, `resolve_bug`. Details and limits are in `hopper-workflow.md`, *Lifecycle*. (Jira era, for reference: this was the "Technical Review" transition, id 21.)


## MR review drafts (staged batch comments) via API

GitLab's "Start a review / Submit review" flow is the **draft notes** API — `glab` has no subcommand, but `glab api` drives it. Draft notes stage under the token owner's pending review, visible only to them until they click **Submit review** in the MR UI (or `POST …/draft_notes/bulk_publish`).

- Create (unpositioned/overview): `glab api -X POST projects/<id>/merge_requests/<iid>/draft_notes -f note='…'`
- Create (inline/positioned): the `position` hash **MUST be sent as a JSON request body** — nested form fields (`-f 'position[base_sha]=…'`) and a JSON-string form value are both **silently ignored** (the note lands unpositioned; the create response even returns a truthy all-null `position`, so verify via the list endpoint, not the create response). Verified 2026-08-28 on MR 2286:

  ```bash
  # payload.json: {"note":"…","position":{"position_type":"text","base_sha":B,"head_sha":H,
  #   "start_sha":B,"new_path":"src/x.ts","old_path":"src/x.ts","new_line":420}}
  glab api -X POST "projects/<id>/merge_requests/<iid>/draft_notes"     -H "Content-Type: application/json" --input payload.json
  ```

- SHAs come from `GET …/merge_requests/<iid>/versions` (first entry: `base_commit_sha`/`head_commit_sha`/`start_commit_sha`); `new_line` for added lines only (omit `old_line`).
- **Editing a positioned draft note drops its position.** `PUT …/draft_notes/<id>` with a new `note` (even as a JSON body) silently nulls `position` — the note would publish as a general comment. `line_code` on the single-GET still looks intact, so check the LIST endpoint's `position.new_path`. To change the text of an inline draft, `DELETE` it and re-`POST` with the full `position` hash (verified 2026-09-02 on ci-pipelines !1 / ci-tools !1). Editing a *published* note (`PUT …/notes/<id>` with `body`) keeps its position.
- List/verify: `GET …/draft_notes` · delete one: `DELETE …/draft_notes/<id>` · never publish (`bulk_publish`) without Mike's explicit go-ahead — submitting the review is his action by default.


## Moved projects: `glab mr create` fails with 405 (verified 2026-09-23)

When a project has been moved to a new group (e.g. cops-portal → `b-stock/code/three-mp/fe/cops-portal`) and the local clone's `origin` still points at the old path, GitLab answers every write through the old path with `405 Non GET methods are not allowed for moved projects`. `glab mr create -R <new-path>` does NOT help — glab re-resolves the project from the git remote. Fixes: `git remote set-url origin git@gitlab.bstock.io:<new-path>.git` in the clone (preferred, but never do this to a checkout you were told not to touch), or create the MR by numeric id: `GITLAB_HOST=gitlab.bstock.io glab api --method POST projects/<id>/merge_requests --raw-field "source_branch=…" --raw-field "target_branch=main" --raw-field "title=…" --raw-field "description=$(cat body.md)" --field remove_source_branch=true --field squash=true --field assignee_id=421`. Two `glab api` quirks on that path: `--field key=@file` is NOT expanded (the literal `@/path` lands in the field), and `--input file.json` sends no content-type and fails with 415 — `--raw-field "key=$(cat file)"` is the form that works.
