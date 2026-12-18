---
name: opencode-setup
description: >-
  Inspect available OpenCode models, guide connecting OpenAI/Codex or custom
  OpenAI-compatible providers, configure model pools and allowed reasoning
  effort ranges, and save the user's opencode-orchestrator profile.
---

# OpenCode Orchestrator Setup

Use this skill when the user wants to install, configure, or update their
`opencode-orchestrator` model pool, effort ranges, or role presets, or when
`~/.config/opencode-orchestrator/config.json` does not exist yet.

## Host Adaptation

- **Antigravity**: Use `ask_question` for interactive choices whenever
  possible.
- **Codex CLI / Codex app / DeepSeek Harness (`dsh`)**: Present concise
  numbered options in chat and wait for the user's reply.

## Step 1: Locate OpenCode and Discover Models

Run a single shell check to verify `opencode` is installed and list available
models:

```bash
OPENCODE_BIN="$(command -v opencode || true)"
echo "OPENCODE_BIN=$OPENCODE_BIN"
"$OPENCODE_BIN" --version
"$OPENCODE_BIN" models
```

- If `OPENCODE_BIN` is empty, stop and tell the user to install OpenCode first
  (e.g., `brew install anomalyco/tap/opencode` or from https://opencode.ai)
  before continuing.

## Step 2: Check for OpenAI / ChatGPT / Codex Models

Inspect the output of `opencode models`:

- Look for `openai/*` or custom OpenAI-compatible providers (such as `codex-lb/*`,
  `chatgpt/*`, or similar).
- **If no OpenAI/ChatGPT/Codex models appear**, recommend connecting an
  account before proceeding (and let the user choose whether to connect now or
  continue with currently available models):
  1. **Official OpenAI / Codex account**: run `opencode auth login` and select
     OpenAI / ChatGPT Codex, or set `OPENAI_API_KEY`.
  2. **Custom OpenAI-compatible gateway**: add a provider entry in
     `~/.config/opencode/opencode.jsonc`:
     ```jsonc
     {
       "$schema": "https://opencode.ai/config.json",
       "providers": {
         "custom-openai": {
           "canonical": "openai",
           "name": "Custom OpenAI",
           "settings": {
             "baseURL": "https://your-gateway.example.com/v1",
             "apiKey": "{env:CUSTOM_OPENAI_API_KEY}"
           },
           "discovery": {
             "format": "openai",
             "path": "/v1/models"
           }
         }
       }
     }
     ```
- If the user connects a new provider now, re-run `opencode models` to refresh
  the list.

## Step 3: Interactive Model & Effort Selection

Present the discovered models from `opencode models` and ask the user:

1. **Which models to include in the orchestrator pool** (multi-select).
2. **Allowed effort range (`low`, `medium`, `high`, `max`) and default effort**
   for each selected model, plus its primary role(s):
   - `architecture` / `design` / `review`
   - `coding` / `general`
   - `frontend` / `ui` / `layout`
3. **Fallback order (on overload / outage)**: ask which fallback targets to
   use when a provider is overloaded (`server_is_overloaded`, 429/502/503,
   timeout) — e.g., another configured OpenCode model (`provider/model#effort`)
   and/or `"native"` (the host's own subagent), plus a global
   `defaultFallback` (recommended: `["native"]`).
4. **Default preset**: confirm the role-to-model mapping to save as the
   `"default"` preset, and whether `combined` mode (native host subagents
   alongside `opencode run`) should be enabled by default.

Keep the interview compact (combine into 1–2 question batches).

## Step 4: Save Profile & Configure OpenCode Variants

1. Write `~/.config/opencode-orchestrator/config.json` matching this structure:
   ```json
   {
     "version": 1,
     "opencodeBin": "opencode",
     "combinedDefault": false,
     "defaultFallback": ["native"],
     "models": {
       "<provider/model>": {
         "label": "<Display Name>",
         "efforts": ["low", "high", "max"],
         "defaultEffort": "high",
         "roles": ["coding", "general"],
         "fallback": ["<other-provider/model>#<effort>", "native"]
       }
     },
     "presets": {
       "default": {
         "name": "Default",
         "assignments": {
           "architecture": { "model": "<provider/model>", "effort": "medium" },
           "coding": { "model": "<provider/model>", "effort": "high" },
           "frontend": { "model": "<provider/model>", "effort": "medium" },
           "review": { "model": "<provider/model>", "effort": "medium" }
         }
       }
     }
   }
   ```
2. **Ensure `#effort` variants work in OpenCode**:
   - Check `~/.config/opencode/opencode.jsonc`. For any custom provider models in
     the user's pool that do not already define `variants`, offer to add
     `variants` for each configured effort level (e.g., `low`, `medium`, `high`,
     `max` with `{"settings": {"reasoningEffort": "<effort>"}}`) so
     `opencode run -m <provider/model>#<effort>` works out of the box.
   - Preserve existing file permissions (such as `0600` if `opencode.jsonc`
     contains an API key).
3. Run a quick smoke check (`opencode run -m <model>#<defaultEffort> --archived "ok"`)
   if the user wants to verify connectivity, and summarize the saved profile.
