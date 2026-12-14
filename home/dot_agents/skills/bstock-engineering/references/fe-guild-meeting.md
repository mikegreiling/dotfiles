# FE+BE Guild Meeting Automation

Mike runs the bi-weekly FE+BE guild meeting (colloquially still "FE Guild"). This file canonizes the delegated actions: **(1) the pre-meeting agenda reminder**, **(2) the interactive post-meeting workflow**, and **(3) the quarterly archival sweep**. Structure facts verified live 2026-07-28 against page version 427.

## Stable facts

- **Charter page**: **"FE+BE Guild Charter"** — pageId `2345959440`, space `EN`, URL `https://bstock.atlassian.net/wiki/spaces/EN/pages/2345959440` (renamed from "Front End Guild Charter" + preamble rewritten to reflect the FE+BE merger, v428, 2026-07-28). **Owner: Mike** (Mike also holds Confluence admin).
- **Archive page**: "Historical Guild Meeting Notes" — pageId `3357933581`, also **owned by Mike**. Ryan's tradition: older meeting sections get moved here verbatim; continued via the quarterly sweep below.
- **Cadence**: every other **Tuesday**, **3pm CT** since the 2026-11-10 meeting (was 11am CT Aug–Oct 2026; alternate Wednesdays before late June 2026). Moved because the morning slot had started colliding with other meetings and attendance had thinned (decided 2026-10-27). Compute next meeting = newest dated section + 14 days; sanity-check it's a Tuesday. No calendar access yet — **always confirm the computed date with Mike** (meetings get moved for conflicts/holidays; the calendar event "FE+BE Guild meeting (bi-weekly)" is the source of truth only he can see).
- **No agenda, no meeting (agreed at the 2026-11-10 meeting).** Attendance had thinned, so the group agreed to cancel a meeting when the `## Next Meeting` slot is empty, and Mike committed to signposting in advance whether a meeting is needed. Reminder copy should say so (topics are what make the meeting happen). Before the meeting-day `#fe-guild` reminder fires, check the slot: if it is empty, tell Mike so he can cancel the calendar event, and cancel or replace the scheduled reminder (`slack-api.sh scheduled-*`) with a short "no topics, skipping this one" note. Never cancel on Mike's behalf without his say-so.
- **Slack channels for reminders**: `#3mp_developers` = `C026MMX70H4` (primary — full reminder text, traditionally with `<!here>`; low-traffic channel, so vary the wording each cycle to avoid visible copy-paste) and `#fe-guild` = `C04225G5QCS` (traditionally gets a permalink share of the #3mp message, no `@here` — avoids double-pinging the shared membership). Mike's historical template: `<!here>` + greeting (`:wave:`) + "bi-weekly FE+BE guild meeting coming up …" + "if you have any topics to raise, please add them to the agenda here:" + charter URL with the `#Next-Meeting` anchor.
- Scope covers FE **and** BE topics (BE Guild merged in). Meeting time: Tuesdays **3pm CT = 4pm Eastern / 1pm Pacific** (from 2026-11-10; EST/PST in winter, EDT/PDT in summer).

## Page anatomy (do not deviate)

Under `# Meeting Topics / Notes` → `## Recording Policy`, sections run newest-first:

1. **`## Next Meeting`** — the accumulation slot where people add agenda rows between meetings. Canonical empty state = table header (`**Topic (FE and BE topics)** | **Outcome** | **Owner**`) plus three empty rows.
2. **`## YYYY-MM-DD`** dated sections, each: same table with filled rows, then the Zoom recording smartlink on its own line, then `Passcode: <passcode>`. Owners/people are **mention nodes**, not plain text.

Storage format (XHTML) is the ONLY safe read/write representation — markdown is lossy on smartlinks/mentions. The body is ~80KB post-archival: always redirect to a file, extract regions by grep/offset, never dump into context.

**`scripts/guild-charter.py` is the deterministic engine** for all structural edits (first live run 2026-07-28: rollover + 19-section archival, both pages verified). It operates on local storage-XML files only — fetch with acli, write with `confluence-api`. Commands: `lint` (validates the section model: one Next Meeting slot, dated sections newest-first, each with a table + ≤3 trailing blocks — headings count as dated if their text cleanly parses as a date, so richer formats like "February 21, 2027" also work), `rollover --date --section-file` (replaces the slot with an agent-composed dated section and inserts a fresh canonical slot), `archive-split --keep-after` (cuts the contiguous trailing run of old sections, groups them under `<h1>YEAR</h1>`), `archive-merge` (prepends year buckets into the archive page). Every command lints its output and **fails loudly on shape surprises**. The agent's job shrinks to: compose the dated section's table content (topics/outcomes/owners with mention nodes), run the pipeline, PUT both pages (archive FIRST, then charter — a mid-failure then means temporary duplication, never loss), and verify with `lint` against the re-fetched live bodies.

## Action 1 — pre-meeting agenda reminder

1. Read the `## Next Meeting` slot (region-extract, not whole page) and note queued topics.
2. Compose one message per channel. **Message-writing rules (Mike's feedback, 2026-07-28)**:
   - The two messages are **independent** — belt-and-suspenders for people who miss one channel. Never cross-reference the other channel or message ("reminder for this channel as well" is exactly wrong).
   - **Both get `<!here>`**, but on **different days** so the shared membership is never double-pinged at once: `#3mp_developers` on the **Monday before, mid-morning CT** (10:00am CT); `#fe-guild` on the **meeting day, ~90 minutes before start** (1:30pm CT for the 3pm meeting; was 9:30am for the old 11am slot).
   - Don't qualify topics as "FE or BE" — the guilds consolidated long ago and everyone knows; it's just "the guild meeting".
   - **Active voice for topic solicitation**: people who raise topics drive the conversation — "a topic you'd like to discuss" / "something to bring to the group", never the passive "anything you'd like discussed".
   - State meeting times in **Eastern + Pacific** (4pm EST / 1pm PST in winter, 4pm EDT / 1pm PDT in summer — a dated Things task covers the DST boundary check), not CT. For the first few cycles after the 2026-11-10 time change, call out that the time moved (people still have the old slot in their heads).
   - **Keep them short (Mike, 2026-11-30)**: one or two sentences plus the agenda link. Do not name who has topics queued or describe the topics; at most allude to it ("a couple of topics are already on the agenda and there's room for more").
   - **Vary the wording every cycle** — these land near the previous cycle's message in low-traffic channels; never reuse phrasing.
3. **Scheduling is sending** — Mike approves exact text + time first. Use **raw `chat.scheduleMessage`** (via `slack-api.sh`'s `_token()` — mcporter vault token), NOT the MCP tool, so `slack-api.sh scheduled-*` can list/cancel/reschedule (see slack-workflow.md "Two scheduling subsystems"); report the `Q…` scheduled-message ids.

## Action 2 — post-meeting workflow (interim, hands-on)

Trigger: Mike says something like "run the guild post-meeting workflow". No Zoom/email/calendar access exists yet, so the agent drives an interactive checklist, prompting Mike for what only he can see:

1. **Read the page** (acli, storage → file) and validate anchors: `## Next Meeting` heading + canonical table present, newest dated section identified. Report the queued agenda rows.
2. **Prompt Mike for the inputs**:
   - the meeting date being processed (default: the most recent expected Tuesday — confirm, don't assume);
   - Zoom recording **share URL + passcode** (from the Zoom email; treat passcodes as opaque — shell-hostile chars);
   - the **transcript and/or AI summary** (pasted or a file path);
   - whether the **next meeting is on schedule** (+14d Tuesday) or moved/cancelled;
   - which queued topics were **actually discussed** — undiscussed rows **carry forward** into the fresh Next Meeting table rather than getting buried under the dated header.
3. **Transform** (touch ONLY the Next Meeting section; never edit older dated sections):
   - Rename `## Next Meeting` → `## YYYY-MM-DD`.
   - **Reconcile every proper noun before it goes on the page (Mike, 2026-10-27).** Zoom transcripts and AI summaries mangle names ("Harvinder"/"Harbinger" for Parvinder, "Pv"/"PV" for Parvinder, "Cody" for Codey, "crappy score" for CRAPPY, the Forge full-bar check). For every person, team, tool, initiative, or product named: resolve it against `references/people-org.md` (people, pods, Team Forge glossary) or the project memory; if nothing matches unambiguously, **ask Mike** rather than copying the transcript spelling. Never invent a canonical spelling. Keep a short glossary of recurring transcript mis-hearings in this file as they are found.
   - Transcript mis-hearing glossary: Harvinder / Harbinger / Harvender → **Parvinder Bhasin** (DevOps); Pv / PV → Parvinder; Cody → **Codey** (Forge coding bot); "crappy score" → **CRAPPY** (a Forge full-bar check, alongside LCR 2.0 — verified in the Team Forge memory); "Commons DI" → common-ci; "SGS10" / "SGES 10" → **NestJS 10**; "Jastion" → Justin (James); "Magic Quest" → merge request; "Jess on TypeScript" → Jest and TypeScript; "login, notification" common libs → probably the `logging` and `notification` projects (Yury, 12/08 — unconfirmed, left unnamed on the page); "Herlo Park" → unresolved (Alex Garcia, 10/27 — ask). Also verify *claims* people make from memory, not just spellings: Patrick's "I think it was Lerna" (10/13) contradicted the Front-end Monorepo RFC (page 4219306001: Nx / Turborepo) and had to be corrected on the page.
   - Fill Outcome cells from the transcript — terse, decision-focused (what was decided + who acts), matching prior sections' style; keep/add Owner mention nodes; drop leftover empty rows; add rows for substantive unlisted topics discussed.
   - Below the table: the Zoom share URL as a plain link (Confluence smartlinks it on render), then `Passcode: <passcode>`.
   - Insert a fresh `## Next Meeting` empty-state block above the new dated section, seeded with any carry-forward rows.
4. **Quarterly archival check** (see Action 3) — if due, fold it into the same edit.
5. **Confirm before writing** — show Mike the composed dated section (transcript ambiguities as questions, not guesses). Shared team page: no write without his OK on the content.
6. **Write and verify**: PUT the full storage body with version+1 via `confluence-api` (recipe below), then re-read the region and confirm: heading renamed, fresh slot present, recording+passcode in place, byte-identical below the edit. Report the page URL.
7. **Notes-available announcement in `#fe-guild`** (added 2026-08-04): after the page write is verified, post a short message announcing that notes + recording are on the charter page, as a **broadcast thread reply** to that cycle's `#fe-guild` reminder message — i.e. the "Also send to #fe-guild" behavior, so it lands in the thread AND at the channel root. Mechanics (verified 2026-08-04): the MCP `slack_send_message` supports this directly via `thread_ts: <reminder ts>` + `reply_broadcast: true` (read back `subtype: thread_broadcast` to confirm); find the reminder's ts via `conversations.history` on `C04225G5QCS` windowed to the meeting morning. No `<!here>` — the broadcast itself is the surfacing. Link with the dated-section anchor (`…/FE+BE+Guild+Charter#YYYY-MM-DD`). Confirmation rule applies: Mike approves the text before sending. If the reminder message can't be found (e.g. it was cancelled), fall back to a plain channel message. **Raw-API equivalent (verified 2026-09-09)**: `chat.postMessage` with `thread_ts` + `reply_broadcast: true` via `slack-api.sh`'s `_api` works identically and returns `subtype: thread_broadcast` — load the helpers without running the dispatcher via `source <(sed -n '1,174p' scripts/slack-api.sh)` (the file's dispatcher starts at `cmd=${1:-}`; re-check the line number if the script is edited). Same trick gives raw `chat.scheduleMessage` for Action 1.

```bash
acli confluence page view --id 2345959440 --body-format storage --json > /tmp/guild.json   # read
v=$(confluence-api GET '/api/v2/pages/2345959440' | jq '.version.number')                  # write:
jq -n --argjson v "$((v + 1))" --arg t "<current title>" --rawfile b /tmp/guild-updated.html \
  '{id:"2345959440", status:"current", title:$t, version:{number:$v},
    body:{representation:"storage", value:$b}}' | confluence-api PUT '/api/v2/pages/2345959440'
```

**Collab-editing caveat**: API publishes rebase any open editor drafts; worst case is a messy merge in the touched region, never silent data loss (version history restores anything). Prefer quiet windows (right after the meeting / evening), keep the write atomic, and ask Mike to publish/discard his own unpublished draft first if the page banner shows one. **Draft-detection guard (unverified — probe when the API token exists)**: v1 exposed a `draftVersion` expansion and v2 has a draft-fetch variant (`get-draft`); if fetching the draft succeeds and its version/content differs from published, someone has pending changes — warn before writing. Verify which of these actually works on this tenant, then promote the working one into the pre-write checklist here.

8. **Snooze the T3 Code thread until the next cycle (Mike, 2026-11-30)**: once the page is written and the reminders are scheduled, snooze this thread with `t3_thread_organize` (`action: "snooze"`, `snoozedUntil` = the day before the next meeting, ~9am CT) so it drops out of the active sidebar and resurfaces in time. Snooze, never settle or archive — the thread is reused every cycle.

## Action 3 — quarterly archival sweep

Tradition inherited from Ryan Jenkins, continued on Mike's direction (2026-07-28). Policy: the charter retains the trailing **~9 months** of dated sections (12 months is the hard ceiling — Mike: "12 at the maximum, possibly as low as 9; that's plenty"); everything older moves **verbatim** (exact storage-format cut, order preserved) to "Historical Guild Meeting Notes" (`3357933581`), slotted under the year headings that page already uses. Sweep ~quarterly, folded into a post-meeting edit when due (one atomic write per page: cut from charter, prepend to archive), with Mike's confirmation on the exact sections moving. Before the FIRST sweep, inspect the archive page's storage structure and mirror its existing layout — do not invent a new one.

## Operational lessons (verified 2026-07-28, first live write cycle)

- **Read via acli, write via `confluence-api`.** The v2 GET with `body-format=storage` through `confluence-api` (basic auth) **hangs for minutes** on this 180KB page — while `acli confluence page view --body-format storage --json` returns in seconds, and `confluence-api PUT` works fine. The metadata-only GET (`/api/v2/pages/<id>`, no body param) is also fast — use it for the version number.
- **Expect harmless normalization noise on write**: Confluence canonicalizes storage format, e.g. reordering `<ac:parameter>` children inside Jira-issue macros throughout the page. A byte-diff of sent-vs-read-back will show these; they are semantics-preserving. Verify with **targeted region checks** (preamble strings, section headings, tail text) rather than whole-body hashes.
- **Edit recipe that worked**: exact-string replacements each asserted to occur exactly once, whole-`<li>` removals located by `local-id`, and a pre-write assert that everything from `Meeting Topics` onward is byte-identical to the fetched original. Preserve existing `local-id` attributes; omit them on new nodes.
- **Draft-detection guard (partial)**: `GET /api/v2/pages/<id>?get-draft=true` (no body) is fast and returns a draft object — but the draft object **persists after publishing** with its own version counter, so existence ≠ pending changes. Body-compare is impractical (the body-format draft fetch hangs). Best available signal: compare the draft's version timestamp against the published version's; treat as heuristic, and keep relying on quiet-window timing + Mike confirming his editor is closed.

- **`archive-merge` only creates NEW year buckets** (verified 2026-10-13, second sweep): when the archive already has `<h1>YEAR</h1>` for a moved section's year it refuses with "merge into existing buckets is not implemented". Manual recipe that worked: strip the leading `<h1>YEAR</h1>` from `moved.xml`, splice the remainder immediately after the archive's existing `<h1>YEAR</h1>` (sections are newest-first, so the moved run lands ahead of the bucket's current newest `<h2>`), then assert (a) every moved `<h2…>` section is a verbatim substring of the new archive body, (b) new archive with the spliced block removed == old archive, (c) original charter with the moved block removed == kept charter. Then write archive first, charter second, re-fetch and `lint` both. The charter's trailing `## Historical Meetings` blurb after the oldest dated section is expected — `archive-split` preserves it.
- Sweep #2 (2026-10-13): moved 2025-10-29 .. 2025-12-10 (3 sections) → archive v4; charter v448 now spans 2026-01-07 .. newest (20 sections). Next sweep due ~2027-01 (cut at the 9-month mark; year boundary keeps buckets clean).

> **Auth**: personal Atlassian API token, minted 2026-07-28, keychain service `atlassian-api-token` (annual expiry — re-mint and re-store with `security add-generic-password -U …` when it lapses). `confluence-api` reads it in-process; never print it.

## Notes for future sessions

- Zoom email parsing: share URL (`bstock.zoom.us/rec/share/...`) + passcode arrive verbatim in the recording email; passcodes contain `^ ! $ *` — never interpolate unquoted.
- Future upgrades parked in the Things project "FE Guild Meeting Automation" (`JtnuWw8T89sRpNYv9kNifS`): Zoom MCP (blocked on IT-granted developer role), Apple Mail/Calendar scripting for email+calendar reads (zero-OAuth local path), full deterministic `guild-charter` helper script (template-splice edits driven by a small JSON payload so no agent ingests the 180KB body). Keep that project in sync via the `things` CLI.
- If the newest dated section is ≥3 weeks old, a meeting was skipped or moved — ask Mike, never guess the date.
