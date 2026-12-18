---
name: opencode-design
description: >-
  Generate and polish high-craft frontend UI and visual designs using a chosen
  OpenCode model with an anti-slop 2-phase pipeline (design tokens & direction,
  then build, critique, and polish).
---

# OpenCode Frontend & UI Design

Use this skill when designing or building UI components, landing pages,
dashboards, or layouts with a selected OpenCode model, avoiding generic AI
templates.

## Host Adaptation

- **Antigravity**: Use `ask_question` for choices. Use `invoke_subagent` for native Gemini/MCP/browser work (in `combined` mode, use the browser agent or Chrome DevTools MCP after generation to visually inspect spacing, contrast, and responsive breakpoints), and `opencode run` for external models.
- **Codex CLI / Codex app**: Present a short numbered list in chat and wait for the user's reply. Run OpenAI/Codex models (`openai/*`, `codex-lb/*`, `gpt-*`) natively via Codex subagents by default; use `opencode run` for other providers (unless forced).
- **DeepSeek Harness (`dsh`)**: Present a short numbered list in chat and wait for the user's reply. Run DeepSeek models (`deepseek/*`) natively via `dsh` subagents by default; use `opencode run` for other providers (unless forced).

## Step 1: Load User Profile

Read `~/.config/opencode-orchestrator/config.json`. If missing, run
`opencode-setup` first.

## Step 2: Confirm Design Model & Direction (1 Compact Step)

Ask the user before dispatching:

1. **Generator model + effort**:
   - First option `(Recommended)`: the `frontend` assignment from
     `config.json` (or any model the user prefers from their pool).
   - Optional: choose a **second model** for art-director **critique & polish**.
2. **Aesthetic direction**:
   - Match existing project design system `(Recommended when editing an existing app)`
   - Editorial / Crisp Minimal
   - Bento Grid / Modern SaaS
   - Bold / High-Contrast Brutalist
   - Custom direction (user describes)
3. **`combined` mode**:
   - Whether to verify the rendered UI with native host tools (e.g., browser /
     DevTools in Antigravity).

## Step 3: Phase 1 — Direction & Design Tokens

Before writing component markup, instruct the generator model (or establish in
the prompt) concrete design tokens:
- **Color palette** via CSS variables (background, surface, elevated surface,
  primary text, muted text, border, single intentional accent — **no** cliché
  purple/pink AI gradients unless explicitly requested).
- **Typography pairing**: distinct display/heading and body fonts with clear
  size/weight hierarchy (avoid generic default Inter-everywhere when building
  new standalone UIs).
- **Spacing & layout grid**: consistent rhythm, asymmetric or purposeful
  composition instead of repetitive identical 3-column card grids.

## Step 4: Phase 2 — Build, Critique & Polish

1. **Build** via `opencode run`:
   ```bash
   opencode run -m "<provider/model>#<effort>" --auto --archived "<build_prompt>"
   ```
   Require responsive states (mobile + desktop), accessible contrast, keyboard
   focus states, empty/loading/error states, and restrained motion/easing
   curves.
2. **Critique & Polish**:
   - If a second critique model was chosen, run a read-only critique pass on the
     generated diff (`READ-ONLY: Do not modify, create, or delete any files.`)
     checking visual hierarchy, spacing consistency, contrast, and responsiveness,
     then apply targeted polish.
   - If `combined` mode is enabled in Antigravity, inspect the running page via
     browser/DevTools and fix any visual regressions.
   - **Fallback:** If `opencode run` fails due to provider overload/outage (`server_is_overloaded`, `429`/`502`/`503`, timeout), follow `models.<model>.fallback` (or `defaultFallback`, including `"native"`) from `config.json` and report the switch.
