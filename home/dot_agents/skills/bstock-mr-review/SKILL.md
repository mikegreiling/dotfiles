---
name: bstock-mr-review
description: Review a B-Stock GitLab merge request on Mike's behalf and stage everything for his approval. Input is a Slack permalink to a review request or a GitLab MR URL. Leaves GitLab DRAFT review notes (never published), stages a Slack DRAFT reply in the request's thread, and gives Mike an executive summary, an approve/hold recommendation and a list of what was staged. Use whenever Mike pastes a Slack review-request link or an MR link and asks to "review this", "review X's MR for me", "stage feedback", "leave draft comments", or similar, even if he doesn't say "draft".
---

# B-Stock MR review → staged drafts

Mike pastes a Slack permalink (someone asking for a review) or a GitLab MR URL. You review the MR, stage feedback as **GitLab draft notes** and a **Slack draft reply**, and report back. Mike reads your report, edits what he wants, then submits the review and sends the Slack message himself.

**Nothing you do here is visible to anyone but Mike.** Never publish the draft review (`bulk_publish`), never approve, never send the Slack message, never react. Those are Mike's calls.

Load `bstock-engineering` (its Slack and GitLab references) and `bstock-code-review-guidelines` before starting. Slack calls go through the `slack` skill (mcporter).

## 1. Resolve the input

- **Slack permalink** `https://bstocksolutions.slack.com/archives/<CHANNEL>/p<16 digits>`: the ts is the digits with a dot after the 10th (`p1796946466647049` → `1796946466.647049`). Read the thread with `slack.slack_read_thread` (`channel_id`, `message_ts`) and pull the MR URL(s) out of it. If the link is a reply inside a thread, use the thread's parent ts for the draft.
- **GitLab MR URL**: optionally search Slack for the MR URL to find a matching review request (`slack_search_public_and_private`, keywords = the MR path or `!<iid>`, newest first). If there isn't one, skip the Slack draft and say so in the report.
- **Several MRs**: review each in its own sub-agent (`opus-executor`) running this skill, in parallel, then merge the reports. One Slack draft per thread at most.

Run `mcporter` from a directory without an asdf `.tool-versions` that lacks mcporter's runtime (e.g. the workspace root, not inside a portal repo), or it fails with "No version is set for command mcporter". If it answers `Unknown MCP server 'slack'`, the shell is missing the XDG variables (the registry lives at `~/.config/mcporter/mcporter.json`, the token vault under `~/.local/share/mcporter`): prefix the call with `export XDG_CONFIG_HOME=~/.config XDG_DATA_HOME=~/.local/share XDG_STATE_HOME=~/.local/state;`.

**Re-reviews** ("X addressed the feedback, take another look"): diff the previous reviewed head against the new head (both SHAs are in the discussion's "changed this line in version N" notes, or in the old `diff_refs`), read the author's replies on each thread, and check each fix against what the note asked. Don't resolve threads; that's Mike's call. If nothing new turns up, stage no GitLab notes and say so. The Slack draft is a short follow-up in the same thread.

## 2. Gather context

Use `GITLAB_HOST=gitlab.bstock.io glab ...`. Project path goes URL-encoded in API calls (`b-stock%2Fcode%2Fthree-mp%2Ffe%2Faccounts-portal`).

1. **Metadata**: `glab mr view <iid> --repo <path> -F json`, keep title, description, author, draft, `diff_refs` (base/start/head SHAs), `head_pipeline.status`, labels.
2. **Pipeline**: if it is not green, find the failing jobs (`pipelines/<id>/jobs`) and read the failing job's trace (strip ANSI, grep `FAIL`, `●`, `Tests:`). A red pipeline caused by the MR is usually the top finding. Compare against `main` before calling a failure pre-existing.
3. **Existing discussion**: `merge_requests/<iid>/discussions` (other reviewers, the `ai-code-reviewer` summary) and `merge_requests/<iid>/draft_notes` (Mike's own pending drafts). Don't repeat what someone already said. A short "+1 to …" is fine when you have verified the point and it matters.
4. **Diff**: `git fetch` the source branch in the local checkout and diff **`base_sha`..`head_sha`** (the merge base). Do not diff `start_sha`..`head_sha`: that two-dot diff includes everything `main` gained since the branch was cut, shown reversed, and looks like the MR downgrades dependencies. The MR file list (`merge_requests/<iid>/diffs`) is the authority on what is in scope. Save the diff to the scratchpad; read source files first and tests second.
5. **Don't touch Mike's working tree.** Read branch files with `git show <sha>:<path>`. Never check out the MR branch in his checkout (he may have work in progress). In zsh write `${SHA}:path`, not `$SHA:path`: zsh treats `:s`, `:h` and the like after a bare `$VAR` as modifiers.
6. Read related code (callers, the backend contract, the ticket's git history) when a finding depends on it. `git log -S<symbol>` on removed code tells you which bug fix it was.

## 3. Decide what to say

Follow `bstock-code-review-guidelines`, with Mike's priorities on top:

- **Not nitpicky.** Usually 1–4 notes. Raise correctness problems, regressions, broken CI, missing tests for real branching logic, and claims in the MR description that the code doesn't back up. Skip style, naming, comment wording and "could be cleaner" unless it is a real readability problem. A `nit:` is allowed only when it is cheap to fix and clearly worth it.
- **Verify before staging.** Every claim must be checked against the code (or the other service's code) on the MR's head. If something is only plausible, phrase it as a question or say what you didn't check ("I didn't check whether…"). Don't +1 another reviewer's point you haven't verified.
- **Stay in scope**: only lines the MR adds or changes, plus problems those changes cause elsewhere.
- Prefer questions over directives when the author may have context ("Is this intended?", "your call").

## 4. Voice (sound like Mike, not like an AI)

GitLab notes: plain, direct, full sentences, first person, short. One or two short paragraphs at most. Backticks for code, links for jobs/commits/tickets. Examples of his real comments:

> nit: "For tests" is stale now that shutdown calls this too.

> This always builds the FusionAuth forgot-password link, including for people whose stored provider is Salesforce or Google. Probably rare enough to ignore, just noting it.

> These three routes go live on merge regardless of `ANONYMOUS_SIGNUP_SAME_ANSWER`, with no auth, no `fraudRiskGuard`, and (as far as I can tell) no rate limit inside the service. Is something upstream limiting them, or would it be worth putting them behind the flag too? Non-blocking, your call.

Slack reply: casual, mostly lowercase, a few sentences (≤ ~60 words), no headers or bullets. Say there are comments, name the blocking ones in a phrase each, and say where he stands ("happy to approve once those are sorted", "approved, just a couple nits"). Link the MR as `[repo !iid](url)` and tickets per `bstock-engineering`'s Slack linking rules.

Both: avoid em dashes (one at most), "Not X — Y" constructions, triads, bold lead-ins, "worth noting", "to be clear". Reread every draft once to hunt for these before staging.

## 5. Stage the GitLab draft notes

Endpoint: `POST projects/<enc-path>/merge_requests/<iid>/draft_notes`.

- **Inline notes need a JSON body.** `glab api -f 'position[new_line]=…'` sends the bracketed keys literally and GitLab silently drops the position (the note lands as a general note). Build the body with `jq -n` into a scratch file and send it with `-H "Content-Type: application/json" --input <file>`:

  ```bash
  jq -n --arg note "$NOTE" --arg path "$FILE" --argjson line 156 \
    --arg base "$BASE" --arg start "$START" --arg head "$HEAD" \
    '{note:$note, position:{position_type:"text", base_sha:$base, start_sha:$start, head_sha:$head, old_path:$path, new_path:$path, new_line:$line}}' > "$SCRATCH/note1.json"
  GITLAB_HOST=gitlab.bstock.io glab api -X POST "projects/$ENC/merge_requests/$IID/draft_notes" \
    -H "Content-Type: application/json" --input "$SCRATCH/note1.json"
  ```

  `new_line` must be an added (`+`) line at `head_sha`. To comment on a deleted line use `old_line` instead; for an unchanged context line pass both. Get line numbers from `git show ${HEAD}:<path> | grep -n`, not by counting diff hunks.
- **General notes** (CI failures, cross-cutting points, files not in the diff): `{"note": "..."}` with no position.
- Use the SHAs from `diff_refs`. If the author pushes while you work, refetch and re-anchor.
- After staging, `GET .../draft_notes` and check each one has the path and line you meant. Delete and recreate any that came out wrong (`DELETE .../draft_notes/<id>`).

## 6. Stage the Slack draft

Reply in the request's thread: `slack.slack_send_message_draft` with `channel_id`, `thread_ts` (the parent ts) and `message`. Check the response for `draft_id`. If it is missing, the thread composer already held a draft and nothing was written: show Mike the text so he can paste it. The draft says comments were left, so remind Mike to **submit the GitLab review before sending** the Slack reply.

## 7. Report to Mike

Keep it scannable, in this order:

1. **What the MR does**: 2–4 plain sentences, including risk and rollout (flags, dependencies on other MRs).
2. **Recommendation**: approve / approve after X / hold, with one line of why. Mention CI state and whether others (AI reviewer, other approvers) already approved, and whether approving triggers auto-merge.
3. **Staged GitLab drafts**: one bullet each with `file:line` (or "general"), a one-line gist, and how sure you are. Link the MR.
4. **Things you looked at and chose not to raise** (one line each, only if there are any): so Mike can add them back.
5. **Slack draft**: quote the text, and give the `slack://channel?team=T0475GQNN&id=<CHANNEL>&message=<parent ts>` deep link. Offer to `open` the MR and the deep link (never open https Slack URLs).
