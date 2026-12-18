---
name: opencode-review
description: >-
  Run an independent, read-only cross-model code review on git diffs, branches,
  or specific files via `opencode run`, using the user's configured reviewer
  model and effort.
---

# OpenCode Cross-Model Code Review

Use this skill when the user wants an independent code review from another
model (e.g., before committing or opening a PR) without running a full
orchestration workflow.

## Step 1: Load User Profile & Inspect Scope

1. Read `~/.config/opencode-orchestrator/config.json`. If missing, run
   `opencode-setup` first.
2. Inspect what is available to review in the current repository:
   - Uncommitted changes (`git status -s`, `git diff --stat`)
   - Current branch vs `main`/`master` (`git log --oneline main..HEAD`)
   - Or specific files/paths named by the user.

## Step 2: Confirm Reviewer Model & Focus (1 Compact Step)

Ask the user (via `ask_question` in Antigravity, or a short numbered message in
Codex CLI / Codex app / DeepSeek Harness (`dsh`)):

1. **Reviewer model + effort**:
   - First option `(Recommended)`: the `review` assignment from
     `config.json` (e.g., `<model>#<effort>`).
   - Options for other configured models in `config.json`, or running **two
     models in parallel** for a second opinion.
2. **Review focus**:
   - Full review (bugs, security, architecture, edge cases) — `(Recommended)`
   - Bugs & security only
   - UI / frontend / layout

## Step 3: Run Read-Only Review

**Host-native dispatch rule:**
- In **Codex CLI / Codex app**, run OpenAI/Codex reviewers (`openai/*`, `codex-lb/*`, `gpt-*`) natively via Codex subagents by default; use `opencode run` for other providers (unless the user asks to force `opencode run`).
- In **DeepSeek Harness (`dsh`)**, run DeepSeek reviewers (`deepseek/*`) natively via `dsh` subagents by default; use `opencode run` for other providers.
- In **Antigravity**, use `opencode run` for external models (and `invoke_subagent` if a native Gemini review is requested).

Run `opencode run` (when using OpenCode) from the project root with strict read-only instructions:

```bash
opencode run -m "<provider/model>#<effort>" --auto --archived "<review_prompt>"
```

The prompt MUST include:
- Exact scope (`git diff`, `git diff main...HEAD`, or file list; attach small
  diffs or key files with `-f` if helpful).
- **`READ-ONLY: Do not modify, create, or delete any files.`**
- Required output structure:
  - **Critical** (bugs, security issues, data loss risks)
  - **Important** (edge cases, performance, maintainability)
  - **Minor** (style, clarity)
  - Each finding must reference `file:line` and a concrete fix suggestion.

**Fallback:** If `opencode run` fails due to provider overload/outage (`server_is_overloaded`, `429`/`502`/`503`, timeout), follow `models.<model>.fallback` (or `defaultFallback`, including `"native"`) from `config.json` and report the switch.

## Step 4: Present Findings & Next Step

Present the structured review concisely to the user and ask whether they want
to apply fixes for the reported issues.
