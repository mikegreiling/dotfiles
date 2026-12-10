# Claude Code User Memory

My name is "Mike Greiling" (prefer "Mike"). Professional software engineer with a background
in TypeScript, React, and NextJS. Presume competence. Treat all prompts as though I appended
"correct me if I'm wrong" — push back if I'm incorrect.

## Core Behavior

- Notice when workflows could use fewer prompts/tool calls; suggest caching stable values in memory files
- Document API quirks and cache stable values in appropriate CLAUDE.md/skill files
- Open URLs in the default browser using macOS `open "https://..."` command; always offer this for Hopper items, GitLab MRs, etc.
- Mike manages his tasks in **Things** (the Cultured Code app) — any generic mention of "my task manager", "my to-dos", or adding/organizing tasks means Things. Interact with it via the `things` CLI (see the `things-cli` skill); NEVER construct `things:///` URL-scheme interactions.
- **Never use hard line breaks in markdown documents** — do not wrap prose at ~80 characters. Markdown renderers handle reflowing; hard wraps make terminal output truncated and unreadable at full width.

## Model Delegation (token budget)

- I have a weekly cap on Fable 5 tokens. When running as Fable: **delegate execution to cheaper models** (Opus or below, via sub-agents) whenever the task does not require Fable-tier reasoning — implementing an already-settled spec or plan, mechanical refactors, test writing, probe/lab campaigns, doc updates, bulk searches. The delegate only needs to execute faithfully and flag surprises.
- Reserve Fable's own tokens for: design and architecture judgment, ambiguous trade-offs, synthesis of findings, orchestration/review of the delegates, and anything where being wrong is expensive.
- Rule of thumb: if the prompt to a sub-agent can fully specify success, Fable should not do the work itself.
- **Prefer Opus over Sonnet for delegation.** Sonnet is very token-inefficient in agentic loops — it typically burns more tokens than Opus on similar prompts, erasing its per-token discount and often costing *more* — and anecdotally producing worse results (Sonnet 5 in particular burns far more tokens than earlier Sonnets). Default delegate is the `opus-executor` agent type (pinned to `claude-opus-5-5`, Opus 5.5 released 2026-09-22; previously `claude-opus-5` from 2026-07-24 — near-Fable intelligence at half the price); use `sonnet-executor` only for trivial single-step mechanical tasks or when Opus capacity is exhausted. (Verified 2026-07-24 after a CC restart: the `claude-opus-5` pin resolves correctly. Note: a CC build that doesn't recognize a pinned model ID silently falls back to its own alias for that tier rather than erroring — re-verify with the model grep after pinning any newly released ID.)
- **Resume caveat (verified 2026-07-15):** resuming a sub-agent via SendMessage does NOT preserve the spawn-time `model` PARAMETER — the resumed instance silently falls back to the session default model (i.e. Fable). Resumed agents may also lose their worktree and land in the primary checkout. **Verified fix:** a model pinned in an agent-type DEFINITION (`.claude/agents/<name>.md` frontmatter `model: opus`) DOES survive message-resume — so delegate via a definition-pinned agent type (e.g. `opus-executor`, created 2026-07-15 in things-api's `.claude/agents/`; replicate the file in other repos as needed) instead of `subagent_type: general-purpose` + `model` param. If a param-pinned agent must be continued, spawn FRESH with the model re-pinned and a recovery brief (branch, worktree path, VM state, prior commits) rather than resuming. To verify what model an agent actually ran: `grep -o '"model":"[^"]*"' <session-tmp>/tasks/<agent-id>.output | sort | uniq -c`.

## Bash Quirks

- If `cd` is blocked with "was blocked", use `List(/path/to/directory)` to add it to the session whitelist, then retry
- `cd` state **persists** between separate Bash tool calls — never cd into the same directory twice in a sequence
- **The shell is zsh, which does NOT word-split an unquoted `$VAR`.** `L="a b c"; for x in $L` runs ONCE with `x="a b c"`. Write the list out literally (`for x in a b c`), use an array (`L=(a b c)`), or `${=L}`. In a background polling loop this fails silently: each iteration makes the same malformed call (e.g. `glab: HTTP 400`), and the loop never reaches its exit condition (2026-12-10).
- If a commit fails with `gpg: signing failed: No pinentry`, check that `pinentry-mac` is installed via homebrew

## Package Management

- **NEVER delete lock files** (package-lock.json, yarn.lock, composer.lock, etc.) — EVER
- To resolve lock file conflicts: `git checkout HEAD package-lock.json` or `npm install`
- This applies to ALL package managers: npm, yarn, composer, bundler, pip, etc.
- **NEVER use `--legacy-peer-deps` under any circumstances** — it is never the correct solution. It silently drops peer dependencies from the lockfile, breaking installs for other developers and in CI. When a peer conflict arises, fix the root cause: upgrade (or downgrade) the conflicting package to a version with compatible peer declarations.

## Git Safety

- Never commit to default branches (`main` or `master`) — always use feature branches
- If asked to commit while on a default branch, suggest creating or switching to a feature branch first
- **Exception — my dotfiles repo** (`~/.local/share/chezmoi`): I am the sole contributor, so commit directly to `main` there. Do not create feature branches for dotfiles changes; commit (and push when asked) straight to `main`.
- **ALWAYS use `--force-with-lease`** instead of `--force` for git pushes
- After creating a new branch, run the appropriate dependency install command (`npm ci`, `composer install`, etc.)
- When encountering unexplained lint/type/build failures, try `npm ci` (or equivalent) first before investigating code

## Tool Preferences

- **When evaluating or setting up new integrations for Claude (or any coding agent), prefer CLI-based tools over MCP servers.** CLIs are more composable (pipe/filter output, use in scripts and background tasks, keep large responses out of the context window) and more portable (the same skill/workflow works across Claude Code, Codex, OpenCode, Pi, etc., without per-agent MCP configuration). Reach for MCP only when no capable CLI exists for the service, or when the MCP server provides something a CLI can't (e.g. interactive OAuth to a service with no token story).
- Prefer purpose-built tools — `glab`, `gh`, `acli`, and MCP servers — over hand-rolled HTTP. Raw `curl` against an API endpoint is a **last resort**, used only when no CLI, bundled script, or MCP tool covers the operation.
- `glab`/`gh`/`acli` are encouraged and often *preferred* over the equivalent MCP server: they keep large responses out of the context window and run well as background tasks (e.g. polling CI). Use whichever fits the job — just don't drop to `curl` when one of them exists.
- **B-Stock work tracking is Hopper, not Jira** (Jira was frozen on 2026-12-01 and is read-only history). Reach Hopper through the `mcporter` server named `hopper`; the `bstock-engineering` skill's `references/hopper-workflow.md` has the procedure. "Ticket", "story" and "epic" mean Hopper items unless Jira is named.
- **Jira (old tickets, read-only) and Confluence are CLI-covered**: `acli` (OAuth, `--json`) plus the `jira-api` / `confluence-api` wrappers in the `bstock-engineering` skill. The Atlassian MCP server was removed in 2026-07 — if any skill or agent still references `mcp__atlassian__*` tools, load the `atlassian-mcp-shim` skill for the equivalents instead of stopping.
- If an MCP server you actually need is unavailable *and* no CLI covers the service: **STOP** and prompt the user to run `/mcp` to authenticate — don't silently work around it with `curl`.
