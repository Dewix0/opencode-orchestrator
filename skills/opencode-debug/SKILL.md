---
name: opencode-debug
description: >-
  Run fresh-eyes root-cause debugging by sending logs, stack traces, and diffs
  to an independent OpenCode model in read-only mode.
---

# OpenCode Cross-Model Debugger

Use this skill when stuck on a bug or when you want an independent second
model to diagnose root causes before editing code.

## Host Adaptation

- **Antigravity**: Use `ask_question` for model selection. Use `invoke_subagent` for native Gemini/MCP/browser work and `opencode run` for external models.
- **Codex CLI / Codex app**: Present a short numbered list in chat. Run OpenAI/Codex models (`openai/*`, `codex-lb/*`, `gpt-*`) natively via Codex subagents by default; use `opencode run` for other providers (unless forced).
- **DeepSeek Harness (`dsh`)**: Present a short numbered list in chat. Run DeepSeek models (`deepseek/*`) natively via `dsh` subagents by default; use `opencode run` for other providers (unless forced).

## Step 1: Gather Evidence & Load Profile

1. Read `~/.config/opencode-orchestrator/config.json` (run `opencode-setup` if
   missing).
2. Collect the failing command/test output, stack trace, relevant `git diff`,
   and suspected file paths.

## Step 2: Select Debugger Model (1 Compact Step)

Ask the user which model + effort from `config.json` to use for diagnosis
(recommend the `architecture`/`review` model or a high-effort reasoning model
different from the one that wrote the code).

## Step 3: Read-Only Root-Cause Analysis

Run `opencode run`:

```bash
opencode run -m "<provider/model>#<effort>" --auto --archived "<debug_prompt>"
```

The prompt MUST include:
- Exact error/logs, reproduction steps, and attached files (`-f <file>` if
  helpful).
- **`READ-ONLY: Do not modify, create, or delete any files.`**
- Required output:
  1. **Ranked hypotheses** (most likely root cause first) with `file:line`
     evidence.
  2. **Minimal fix plan** and how to verify it.

Present the diagnosis to the user and ask whether to apply the fix.

**Fallback:** If `opencode run` fails due to provider overload/outage (`server_is_overloaded`, `429`/`502`/`503`, timeout), follow `models.<model>.fallback` (or `defaultFallback`, including `"native"`) from `config.json` and report the switch.
