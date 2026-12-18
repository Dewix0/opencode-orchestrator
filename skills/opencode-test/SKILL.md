---
name: opencode-test
description: >-
  Generate adversarial unit and integration tests using an independent OpenCode
  model to uncover edge cases and regressions.
---

# OpenCode Adversarial Test Generator

Use this skill to have an independent model write edge-case and regression
tests for recently written code or a target module.

## Host Adaptation

- **Antigravity**: Use `ask_question` for model and scope selection. Use `invoke_subagent` for native Gemini/MCP/browser work and `opencode run` for external models.
- **Codex CLI / Codex app**: Present a short numbered list in chat. Run OpenAI/Codex models (`openai/*`, `codex-lb/*`, `gpt-*`) natively via Codex subagents by default; use `opencode run` for other providers (unless forced).
- **DeepSeek Harness (`dsh`)**: Present a short numbered list in chat. Run DeepSeek models (`deepseek/*`) natively via `dsh` subagents by default; use `opencode run` for other providers (unless forced).

## Step 1: Load Profile & Detect Test Stack

1. Read `~/.config/opencode-orchestrator/config.json` (run `opencode-setup` if
   missing).
2. Detect the project's test framework and runner (`package.json`, `pytest.ini`,
   `pyproject.toml`, `go.mod`, `Cargo.toml`, etc.) and target files / `git diff`.

## Step 2: Confirm Test Generator Model (1 Compact Step)

Ask the user which model + effort from `config.json` should write the tests
(recommend a model different from the one that wrote the implementation).

## Step 3: Generate & Run Tests

Dispatch via `opencode run`:

```bash
opencode run -m "<provider/model>#<effort>" --auto --archived "<test_prompt>"
```

Instruct the model to:
- Match existing test conventions and helpers in the repository.
- Target boundary values, invalid inputs, concurrency/async races, error
  paths, and state transitions.
- Avoid mocking away the core behavior under test.

After `opencode run` finishes, run the test suite yourself and report:
- Which new tests passed
- Any real bugs or edge-case failures uncovered by the new tests.

**Fallback:** If `opencode run` fails due to provider overload/outage (`server_is_overloaded`, `429`/`502`/`503`, timeout), follow `models.<model>.fallback` (or `defaultFallback`, including `"native"`) from `config.json` and report the switch.
