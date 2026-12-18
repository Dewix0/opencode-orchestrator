---
name: opencode-orchestrate
description: >-
  Delegate and orchestrate coding, architecture/design, frontend UI, and review
  subtasks across multiple configured OpenCode models via `opencode run`,
  always confirming model routing and optional combined native subagent mode
  with the user first.
---

# OpenCode Multi-Model Orchestrator

Use this skill to split a task across multiple models using `opencode run`
(and optionally native host subagents in `combined` mode).

## Step 1: Load User Profile

Read `~/.config/opencode-orchestrator/config.json`.
- If the file does not exist, run the **`opencode-setup`** workflow first to
  discover available `opencode models`, save the user's pool, and then continue.
- Resolve the binary with `OPENCODE_BIN="$(command -v opencode)"` (or
  `opencodeBin` from `config.json` if set).

## Step 2: Mandatory Pre-Flight Interview (Always Ask)

**NEVER skip this step.** Before dispatching any subagent, ask the user in **one
compact step**:

1. **Model routing for this task**:
   - First option `(Recommended)`: the user's saved `"default"` preset from
     `config.json`, showing each role, model, and allowed effort range.
   - Alternative options: `"Custom assignment for this task"` (user specifies
     which model/effort to use for which subtask), or `"Single model only"`.
2. **`combined` mode**:
   - Ask whether to enable **`combined` mode** (run native host subagents
     alongside `opencode run` external models).
3. **Worktree isolation** *(include when parallel file edits are likely)*:
   - Ask whether parallel OpenCode workers should run in isolated git
     worktrees (`-w`) or target strictly disjoint files in the current tree.

### Host Adaptation for Questions
- **Antigravity**: Use `ask_question` with clear, concise options.
- **Codex CLI / Codex app / DeepSeek Harness (`dsh`)**: Present a short
  numbered list in chat and wait for the user's choice.

## Step 3: Choose Effort Within Allowed Range

For each subtask, pick an effort level **strictly inside** the model's
configured `efforts` array in `config.json`:
- **Lowest configured effort** (e.g., `low` or `medium`): small localized
  edits, style tweaks, quick checks.
- **Middle configured effort** (e.g., `medium` or `high`): standard feature
  implementation, UI components/layouts, architecture design, final review.
- **Highest configured effort** (e.g., `high` or `max`): hard debugging,
  concurrency/state bugs, complex multi-file logic.

## Step 4: Dispatch Workers

### Native vs. OpenCode Dispatch (Avoid Redundant Hops)

Always check which harness is currently running and route same-provider
subtasks natively by default:

- **In Codex CLI / Codex app**: subtasks assigned to OpenAI / Codex models
  (`openai/*`, `codex-lb/*`, `gpt-*`) MUST be dispatched **natively** using
  Codex's built-in subagent mechanism by default instead of calling
  `opencode run`. Use `opencode run` only for non-Codex models (e.g.,
  `deepseek/*`, `anthropic/*`, `google/*`).
- **In DeepSeek Harness (`dsh`)**: subtasks assigned to DeepSeek models
  (`deepseek/*`) MUST be dispatched **natively** using DeepSeek Harness's
  built-in subagent mechanism by default instead of calling `opencode run`. Use
  `opencode run` only for non-DeepSeek models (e.g., `openai/*`, `codex-lb/*`,
  `anthropic/*`, `google/*`).
- **In Antigravity**: use `invoke_subagent` for Gemini / MCP / browser tasks
  (when `combined` mode is enabled), and `opencode run` for external models
  (`deepseek/*`, `openai/*`, `codex-lb/*`, etc.).
- **Override**: if the user explicitly asks to force `opencode run` even for a
  same-provider model (e.g., to use a custom gateway or `-w` worktree), honor
  that request.

### A. External Models via OpenCode CLI
Run from the target project's working directory:

```bash
opencode run -m "<provider/model>#<effort>" --auto --archived "<prompt>"
```

Useful flags:
- `-w` / `--worktree`: run in a separate git worktree (use for parallel
  editing tasks so workers do not overwrite each other).
- `--format json`: machine-readable output when parsing structured results.
- `-f <file>`: attach a relevant file to the prompt.

Prompt requirements for every `opencode run` call:
1. Clear task description, target files, and constraints.
2. Expected output format.
3. For **design, architecture, or review** subtasks: explicitly state
   **`READ-ONLY: Do not modify, create, or delete any files.`**

If a model rejects `#<effort>` because the provider lacks that variant, retry
without `#<effort>` (or run `opencode-setup` to add `variants` to
`~/.config/opencode/opencode.jsonc`) and report it clearly.

### Fallback on Provider Outage / Overload

If `opencode run` fails with an upstream/provider error (`server_is_overloaded`,
HTTP `429`/`502`/`503`/`504`, rate limit, quota exhaustion, timeout, or
unreachable endpoint):
1. Look up `models.<model>.fallback` in `~/.config/opencode-orchestrator/config.json`
   (or `defaultFallback` if unset).
2. Walk the list in order:
   - **`<provider/model>` or `<provider/model>#<effort>`**: retry via `opencode run`
     (or natively if it matches the active host harness).
   - **`"native"`**: execute the subtask natively via the active host harness
     (`invoke_subagent` in Antigravity; native subagents in Codex CLI/app or
     DeepSeek Harness `dsh`).
3. Always report the fallback clearly to the user:
   `<primary> unavailable (<reason>) -> fell back to <target>`.

### B. Native Subagents (`combined` mode only)
When `combined` mode is enabled:
- **In Antigravity**: use `invoke_subagent` (`research` for fast read-only
  codebase/doc lookups; `self` on `pro`/`inherit`/`flash` for tasks needing
  Antigravity MCP servers such as Figma, Jira, Grafana, or the browser agent).
  Note that Antigravity `invoke_subagent` accepts `Model` tiers (`inherit`,
  `pro`, `flash`, `flash_lite`), not arbitrary effort flags.
- **In Codex CLI / Codex app / DeepSeek Harness (`dsh`)**: use the host's
  native subagents/tools for tasks suited to the host or its plugins, while
  delegating other roles to `opencode run`.

## Step 5: Verify & Synthesize

1. If `-w` worktrees were used, inspect diffs/branches and integrate changes
   cleanly.
2. Run relevant tests, linters, or `git diff` checks in the main workspace.
3. If a **final review** role was selected, run it in read-only mode on the
   final `git diff` before reporting completion to the user.
