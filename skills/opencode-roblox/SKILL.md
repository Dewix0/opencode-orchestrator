---
name: opencode-roblox
description: >-
  Build, structure, and review Roblox games, Luau scripts, Rojo projects, and
  Roblox UI using configured OpenCode models and optional Roblox Studio MCP
  integration. Use ONLY for Roblox, Luau, Rojo, Wally, or Roblox Studio tasks.
---

# OpenCode Roblox & Luau Orchestrator

Use this skill **only** for Roblox game development (Luau, Rojo, Wally,
Roblox Studio, Roblox UI).

## Host Adaptation

- **Antigravity**: Use `ask_question` for routing choices. In `combined` mode, use native `invoke_subagent` / Roblox Studio MCP tools (if connected) for live `DataModel` inspection, playtest, and Output log checks while `opencode run` writes/reviews Luau files.
- **Codex CLI / Codex app**: Present a short numbered list in chat. Run OpenAI/Codex models (`openai/*`, `codex-lb/*`, `gpt-*`) natively via Codex subagents by default; use `opencode run` for other providers (unless forced). In `combined` mode, use native host tools / Roblox Studio MCP alongside `opencode run`.
- **DeepSeek Harness (`dsh`)**: Present a short numbered list in chat. Run DeepSeek models (`deepseek/*`) natively via `dsh` subagents by default; use `opencode run` for other providers (unless forced). In `combined` mode, use native host tools / Roblox Studio MCP alongside `opencode run`.

## Step 1: Load User Profile & Inspect Project

1. Read `~/.config/opencode-orchestrator/config.json`. If missing, run
   `opencode-setup` first.
2. Check the workspace for `default.project.json` (Rojo), `wally.toml`,
   `aftman.toml` / `rokit.toml`, `sourcemap.json`, and existing `src/` layout.

## Step 2: Confirm Model Routing (1 Compact Step)

Ask the user:
1. **Model routing**:
   - **Luau gameplay & server/client logic** (e.g., `coding` model from profile)
   - **Roblox UI** (e.g., `frontend` model from profile)
   - **Security & anti-exploit review** (e.g., `review` model from profile)
   - Or a single model for everything.
2. **`combined` mode**:
   - Whether to pair `opencode run` with live Roblox Studio MCP / host tools.

## Step 3: Enforce Roblox & Luau Engineering Rules

Include these non-negotiable rules in every `opencode run` prompt:

1. **Modern Strict Luau**:
   - Start modules/scripts with `--!strict` and add explicit type annotations.
   - Fetch services via `game:GetService("...")` (never `game.Workspace` or
     direct indexing).
   - Use `task.wait`, `task.spawn`, `task.defer`, `task.delay` (never legacy
     `wait()`, `spawn()`, `delay()`).
2. **Client/Server Boundary & Anti-Exploit**:
   - Place server-only logic in `ServerScriptService` / `ServerStorage`,
     shared modules in `ReplicatedStorage`, client logic in
     `StarterPlayerScripts` / `StarterCharacterScripts`.
   - **Never trust the client**: validate every `RemoteEvent` / `RemoteFunction`
     argument type, range, cooldown, ownership, and distance on the server.
   - Clean up `RBXScriptConnection`s and instances using `Trove`, `Janitor`,
     or `Maid` (or explicit `:Disconnect()` on cleanup).
3. **Rojo / Toolchain Hygiene**:
   - Respect `default.project.json` directory-to-instance mapping (`.server.luau`,
     `.client.luau`, `.luau` / `init.luau`).
   - Do not invent dependencies not present in `wally.toml` / `Packages/`.
4. **Roblox UI**:
   - Use `UDim2.fromScale` / `UDim2.fromOffset`, `AnchorPoint`,
     `UIListLayout` / `UIGridLayout`, `UIAspectRatioConstraint`, and `UIPadding`
     for responsive scaling across resolutions (or Fusion / React-Lua if the
     project uses them).

## Step 4: Dispatch & Verify

- Dispatch via `opencode run -m "<provider/model>#<effort>" --auto --archived "<prompt>"`
  (use `-w` if running parallel edits on disjoint Rojo modules).
- For security/anti-exploit review, enforce strict read-only mode
  (`READ-ONLY: Do not modify, create, or delete any files.`).
- After completion, verify `git diff` (and `rojo sourcemap` / `selene` /
  `luau-lsp` if installed in the project).
- **Fallback:** If `opencode run` fails due to provider overload/outage (`server_is_overloaded`, `429`/`502`/`503`, timeout), follow `models.<model>.fallback` (or `defaultFallback`, including `"native"`) from `config.json` and report the switch.
