---
name: Dotfiles Workflow
description: This skill should be used when the user asks to "update dotfiles", "commit to dotfiles", "add to chezmoi", "update bash config", "update zsh config", "update shell config", "update brew packages", "commit Claude config changes", "commit MCP config", "update Claude slash commands", or mentions "chezmoi" in the context of making configuration changes. Load this skill whenever modifying any file managed by chezmoi.
version: 0.1.0
---

# Dotfiles Workflow

This skill provides guidance for safely managing dotfiles and configuration files using chezmoi.

## The Cardinal Rule

**DO NOT EDIT CHEZMOI FILES DIRECTLY.** The source of truth is always the live file in the home directory (`~`), not the chezmoi repository copy.

Always follow this workflow:
1. **Edit the live file** in `~/.config/`, `~/.claude/`, `~/.bashrc`, etc.
2. **Test and validate** the changes work as intended
3. **Run `chezmoi add <file>`** to sync the validated change into the dotfiles repo
4. **Commit the change** to git in the dotfiles repo

## Before Using Any chezmoi Command

Read `~/.local/share/chezmoi/CLAUDE.md` for comprehensive guidelines. This is **mandatory** before executing any chezmoi command.

## Safety Rules

- **NEVER use `--force`** with `chezmoi apply`. This overwrites live files with potentially older dotfiles versions and destroys unsynced changes.
- **Always run `chezmoi status` first** before any apply operation to identify what would be overwritten.
- If `chezmoi apply` would interact with the user or block execution, stop and report the issue rather than using `--force`.

## What Gets Committed to Dotfiles

Any changes to the following should be committed to the dotfiles repo via chezmoi:

- `bash` or `zsh` config files
- macOS applications managed by `brew`
- Claude slash commands (`~/.claude/commands/`)
- Claude memory files (`~/.claude/CLAUDE.md`, etc.)
- Agent skills under `~/.agents/skills/` (symlinked from `~/.claude/skills/`) — but only the hand-written ones; `~/.agents/skills/AGENTS.md` explains which skills are chezmoi-managed vs installed by `npx skills` vs symlinked from elsewhere, and must be consulted before `chezmoi add`ing anything there
- MCP config files
- Any other user-level configuration files managed by chezmoi

Commit validated changes made for the user's requested work without asking for separate commit confirmation, unless the user asks to leave them uncommitted. Tell the user when you commit, including the commit hash and a concise description of its scope.

## Dotfiles Repository Location

- **Live location**: `~/.local/share/chezmoi`
- **Alias**: `~/Projects/dotfiles`
- Managed by chezmoi; do not edit files here directly

## Committing Changes

Keep each commit scoped to the intended work. The repository may already contain unrelated staged or unstaged changes from earlier `chezmoi add` operations; their presence does not authorize including them.

- Inspect `git status --short`, `git diff`, and `git diff --cached` before editing or syncing to establish which changes already exist.
- Sync only the live files changed for this task. Review the resulting source diff against that baseline; `chezmoi add` can also capture pre-existing edits in the same file.
- Stage explicit source paths only when their entire diff belongs to the task. If a file mixes intended and unrelated changes, stage only the intended hunks.
- Do not use blanket staging or commit shortcuts such as `git add -A`, `git add .`, or `git commit -a`.
- Review the complete staged diff before committing. A plain `git commit` includes all staged changes, even if you just staged specific paths. If unrelated changes are already staged, use an isolated temporary index for the task's files or hunks so the user's existing index and working tree are preserved.
- Write a commit message that describes exactly the included changes. After committing, verify the commit contents and remaining status, and report the commit to the user.

For a task whose files contain only intended changes and whose index has no unrelated staged changes:

```bash
cd ~/.local/share/chezmoi
git status --short
git diff --cached
git add -- <source-path-for-this-task>
git diff --cached
git commit -m "Descriptive message about what changed"
git show --stat --oneline HEAD
git status --short
```

Follow the chezmoi repository's own git workflow for pushing changes.
