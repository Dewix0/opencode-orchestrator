# OpenCode Orchestrator

A universal multi-model orchestration plugin and skill pack for **Antigravity**, **Codex CLI**, **Codex app**, and **DeepSeek Harness (`dsh`)**.

It lets your primary agent route coding, frontend UI design, Roblox/Luau game development, root-cause debugging, architecture council, adversarial testing, and cross-model code reviews through **OpenCode CLI** (`opencode run`) using any models and reasoning effort levels you configure — with an optional **`combined` mode** that pairs external OpenCode models with your host's native subagents and tools.

---

## What's Inside

### Core Skills
- **`opencode-setup`** — Inspects `opencode models`, checks whether OpenAI/ChatGPT/Codex models are connected (and guides setup if not), asks which models and effort ranges (`low` / `medium` / `high` / `max`) you want to use, and saves your personal profile to `~/.config/opencode-orchestrator/config.json`.
- **`opencode-orchestrate`** — Always asks you in one compact step before dispatching:
  1. Which model/effort preset (or custom mapping) to use for each role.
  2. Whether to enable **`combined` mode** (native host subagents alongside `opencode run`).
  3. Whether to isolate parallel file edits in git worktrees (`-w`).
- **`opencode-review`** — Runs an independent, strict read-only cross-model code review on `git diff`, a branch, or specific files.

### Specialized Skills
- **`opencode-design`** — Anti-slop 2-phase UI/frontend workflow (design tokens & direction → build → art-director critique & polish) with your chosen model, plus optional browser/DevTools verification in `combined` mode.
- **`opencode-roblox`** — Roblox & Luau game development (`--!strict`, `game:GetService`, server-side RemoteEvent anti-exploit validation, Rojo/Wally layout, responsive Roblox UI, and optional live Roblox Studio MCP in `combined` mode).
- **`opencode-debug`** — Fresh-eyes read-only root-cause debugging with ranked hypotheses (`file:line`) and a minimal fix plan.
- **`opencode-council`** — Parallel read-only architecture proposals from 2+ models, synthesized into consensus, trade-offs, and a single recommended plan.
- **`opencode-test`** — Adversarial unit/integration test generation by an independent model to catch edge cases and regressions.

---

## Smart Host-Native Dispatch

To avoid redundant CLI hops, subtasks assigned to the host's own model family are dispatched **natively** by default (unless you explicitly ask to force `opencode run`):

- **Codex CLI / Codex app**: OpenAI / Codex models (`openai/*`, `codex-lb/*`, `gpt-*`) run via native Codex subagents; non-Codex models (e.g., DeepSeek) run via `opencode run`.
- **DeepSeek Harness (`dsh`)**: DeepSeek models (`deepseek/*`) run via native `dsh` subagents; non-DeepSeek models (e.g., OpenAI / Codex) run via `opencode run`.
- **Antigravity**: Gemini / MCP / browser tasks run via native `invoke_subagent` (in `combined` mode); external models run via `opencode run`.

### Automatic Provider Fallback

Each model in `~/.config/opencode-orchestrator/config.json` can define a `fallback` list (plus a global `defaultFallback`). If `opencode run` hits `server_is_overloaded`, `429`/`502`/`503`, quota exhaustion, or a timeout, the orchestrator automatically walks the fallback chain — e.g. switching from an overloaded OpenAI/Codex gateway to `deepseek/deepseek-flash#max` or `"native"` host subagents — and reports the switch.

---

## Prerequisites

1. **OpenCode CLI** installed and available in `$PATH`:
   ```bash
   brew install anomalyco/tap/opencode
   opencode --version
   ```
2. At least one model provider configured in OpenCode (`opencode models`).

### Connecting ChatGPT / OpenAI / Codex Models in OpenCode

If you don't see OpenAI/Codex models in `opencode models` yet:

- **Option A — Official OpenAI / Codex account:**
  ```bash
  opencode auth login
  ```
  Or export `OPENAI_API_KEY` in your shell.

- **Option B — Custom OpenAI-compatible gateway** (in `~/.config/opencode/opencode.jsonc`):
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

---

## Installation

Clone the repository and run `install.sh`:

```bash
git clone https://github.com/Dewix0/opencode-orchestrator.git
cd opencode-orchestrator
./install.sh --all
```

### Target Flags
- `--all` — Install for Antigravity (`~/.gemini/config/plugins/opencode-orchestrator`) and `~/.agents/skills/*` (shared by Codex CLI, Codex app, and DeepSeek Harness).
- `--antigravity` — Install only the Antigravity plugin.
- `--codex` — Install skills for Codex CLI / Codex app (`~/.agents/skills/*`).
- `--deepseek`, `--dsh` — Install skills for DeepSeek Harness (`~/.agents/skills/*`).

### Skill Selection & Mode Flags
- `--core` — Install only the 3 core skills (`setup`, `orchestrate`, `review`).
- `--skills <csv>` — Install core skills plus selected extras (`design`, `roblox`, `debug`, `council`, `test`), e.g.:
  ```bash
  ./install.sh --deepseek --skills design,debug
  ```
- `--symlink` — Symlink instead of copying (recommended if you edit the repo).
- `--uninstall` — Remove installed plugin/skill links or copies (keeps `~/.config/opencode-orchestrator/config.json`).

---

## First-Time Setup

After installing, open **Antigravity**, **Codex CLI**, **Codex app**, or **DeepSeek Harness (`dsh`)** and ask:

> `Run opencode-setup to configure my OpenCode models`

The agent will:
1. Run `opencode models` to see what you actually have configured.
2. Ask which models to include, their allowed effort levels (`low`, `medium`, `high`, `max`), and your default role presets.
3. Save your personal config to `~/.config/opencode-orchestrator/config.json` (and optionally add `variants` to `~/.config/opencode/opencode.jsonc` so `-m provider/model#effort` works seamlessly).

See [`templates/config.example.json`](templates/config.example.json) for the profile format.

---

## Краткая инструкция (RU)

1. Установи `opencode` и подключи нужные модели (`opencode auth login` или кастомный провайдер в `~/.config/opencode/opencode.jsonc`).
2. Запусти `./install.sh --all` (или `--antigravity`, `--codex`, `--deepseek` / `--dsh`; можно выбрать `--core` или `--skills design,roblox`).
3. В Antigravity, Codex или DeepSeek Harness попроси агента запустить `opencode-setup` — он сам посмотрит доступные `opencode models`, предложит выбрать модели/уровни effort и сохранит профиль в `~/.config/opencode-orchestrator/config.json`.
4. Используй нужный скилл под задачу: `opencode-orchestrate`, `opencode-review`, `opencode-design`, `opencode-roblox`, `opencode-debug`, `opencode-council`, `opencode-test`.
5. **Умный выбор способа запуска:** модели «своего» харнеса по умолчанию запускаются нативно (Codex в Codex, DeepSeek в `dsh`, Gemini в Antigravity), а остальные — через `opencode run`.
6. **Авто-fallback при перегрузке:** в `config.json` можно задать цепочку `fallback` для каждой модели и `defaultFallback` (включая `"native"`). Если провайдер отдаёт `server_is_overloaded` / `429` / `502` / таймаут, задача автоматически уходит на запасную модель или нативному субагенту.

---

## License

[MIT](LICENSE)
