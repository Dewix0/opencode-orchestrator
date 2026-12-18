---
name: opencode-council
description: >-
  Consult two or more OpenCode models in parallel (and optionally the host model
  in combined mode) to compare architecture plans, trade-offs, and risks before
  implementing.
---

# OpenCode Architecture Council

Use this skill before major features or refactors when you want multiple
models to propose and critique architectural approaches in parallel.

## Host Adaptation

- **Antigravity**: Use `ask_question`; in `combined` mode, include a native
  `invoke_subagent` (`pro` or `inherit`) perspective alongside OpenCode models.
- **Codex CLI / Codex app / DeepSeek Harness (`dsh`)**: Present short numbered
  choices in chat; in `combined` mode, include the host's own analysis
  alongside `opencode run` responses.

## Step 1: Load Profile & Confirm Council Members (1 Compact Step)

Read `~/.config/opencode-orchestrator/config.json` (run `opencode-setup` if
missing). Ask the user:
1. Which **2 or more models + effort** from `config.json` to include in the
   council.
2. Whether to enable **`combined` mode** (add the host model's perspective).

## Step 2: Run Parallel Read-Only Proposals

Dispatch each selected OpenCode model in parallel with identical problem
context and constraints:

```bash
opencode run -m "<provider/model>#<effort>" --auto --archived "<council_prompt>"
```

Every prompt MUST enforce:
- **`READ-ONLY: Do not modify, create, or delete any files.`**
- Required output: proposed architecture, affected files, key trade-offs,
  failure modes/risks, and verification plan.

## Step 3: Synthesize Decision

Present a concise comparison:
- **Consensus** (where models agree)
- **Divergences & Trade-offs** (where they disagree and why)
- **Recommended Plan** (single actionable path)

Ask the user to confirm before moving to implementation.
