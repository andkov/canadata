# Claude Code Agent Guide

This file enables Claude Code workflows in this repository without changing the default GitHub Copilot harness.

## Source Of Truth

- Default agentic harness remains in `.github/`.
- Claude-specific wrappers live in `.claude/`.
- If any Claude wrapper conflicts with a canonical `.github` skill or architecture file, `.github` wins.

## Three-Orchestra Routing

Use the existing three-orchestra model as documented in `.github/agent-architecture.md`.

- Pipeline Orchestra: pipeline discovery, Ferry, Ellis, validation, diagrams.
- Composing Orchestra: EDA/Report/Data Primer scaffolding and iterative report development.
- Publishing Orchestra: frontend contract design, assembly, rendering, and fidelity checks.

## Claude Command Layer

Claude slash commands are implemented in `.claude/commands/` and are derivative wrappers over canonical skills in `.github/skills/<command>/SKILL.md`.

| Claude Command | Canonical Skill | Orchestra |
| --- | --- | --- |
| `/composing-new` | `.github/skills/composing-new/SKILL.md` | Composing |
| `/pipeline-bootstrap` | `.github/skills/pipeline-bootstrap/SKILL.md` | Pipeline |
| `/pipeline-ellis` | `.github/skills/pipeline-ellis/SKILL.md` | Pipeline |
| `/pipeline-validate` | `.github/skills/pipeline-validate/SKILL.md` | Pipeline |
| `/pipeline-audit` | `.github/skills/pipeline-audit/SKILL.md` | Pipeline |
| `/pipeline-diagram` | `.github/skills/pipeline-diagram/SKILL.md` | Pipeline |
| `/publishing-new` | `.github/skills/publishing-new/SKILL.md` | Publishing |
| `/publishing-validate` | `.github/skills/publishing-validate/SKILL.md` | Publishing |
| `/talk-new` | `.github/skills/talk-new/SKILL.md` | Composing |

## Compatibility Boundary

- This file and `.claude/` are for Claude Code mode only.
- Existing Copilot workflows use `.github/skills/`, `.github/instructions/`, and persona tasks.
- Keep shared logic in `.github/`; put only Claude-specific invocation details in `.claude/`.
