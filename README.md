# OpenCode Orchestrator

A universal multi-model orchestration plugin and skill pack for **Antigravity**, **Codex CLI**, and **Codex app**.

It lets your primary agent route coding, architecture/design, frontend UI, and cross-model code review subtasks through **OpenCode CLI** (`opencode run`) using any models and reasoning effort levels you configure — with an optional **`combined` mode** that pairs external OpenCode models with your host's native subagents.

---

## What's Inside

- **`opencode-setup`** — Inspects `opencode models`, checks whether OpenAI/ChatGPT/Codex models are connected (and guides setup if not), asks which models and effort ranges (`low` / `medium` / `high` / `max`) you want to use, and saves your personal profile to `~/.config/opencode-orchestrator/config.json`.
- **`opencode-orchestrate`** — Always asks you in one compact step before dispatching:
  1. Which model/effort preset (or custom mapping) to use for each role.
  2. Whether to enable **`combined` mode** (native host subagents alongside `opencode run`).
  3. Whether to isolate parallel file edits in git worktrees (`-w`).
- **`opencode-review`** — Runs an independent, strict read-only cross-model code review on `git diff`, a branch, or specific files.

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
git clone https://github.com/<your-username>/opencode-orchestrator.git
cd opencode-orchestrator
./install.sh --all
```

Flags:
- `--all` — Install for both Antigravity (`~/.gemini/config/plugins/opencode-orchestrator`) and Codex CLI / Codex app (`~/.agents/skills/opencode-*`).
- `--antigravity` — Install only the Antigravity plugin.
- `--codex` — Install only the Codex skills.
- `--symlink` — Symlink instead of copying (recommended if you edit the repo).
- `--uninstall` — Remove installed plugin/skill links or copies (keeps `~/.config/opencode-orchestrator/config.json`).

---

## First-Time Setup

After installing, open **Antigravity**, **Codex CLI**, or **Codex app** and ask:

> `Run opencode-setup to configure my OpenCode models`

The agent will:
1. Run `opencode models` to see what you actually have configured.
2. Ask which models to include, their allowed effort levels (`low`, `medium`, `high`, `max`), and your default role presets.
3. Save your personal config to `~/.config/opencode-orchestrator/config.json` (and optionally add `variants` to `~/.config/opencode/opencode.jsonc` so `-m provider/model#effort` works seamlessly).

See [`templates/config.example.json`](templates/config.example.json) for the profile format.

---

## Краткая инструкция (RU)

1. Установи `opencode` и подключи нужные модели (`opencode auth login` или кастомный провайдер в `~/.config/opencode/opencode.jsonc`).
2. Запусти `./install.sh --all` (или `./install.sh --all --symlink` для разработки).
3. В Antigravity или Codex попроси агента запустить `opencode-setup` — он сам посмотрит доступные `opencode models`, предложит выбрать модели/уровни effort и сохранит профиль в `~/.config/opencode-orchestrator/config.json`.
4. Для задач используй `opencode-orchestrate`, для быстрого независимого ревью изменений — `opencode-review`.

---

## License

[MIT](LICENSE)
