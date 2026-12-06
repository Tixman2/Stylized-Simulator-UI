# Project context

## Important
- Roblox stud simulator UI kit: `src/StudUI.luau`. Examples in `examples/`.
- Reference: `docs/model-analysis.md` (first) and `docs/video-analysis.md`.
- Status: code **never run** in Roblox Studio. First job: test it and fix it.
- Rule: always the same textures and effects, never the same structure unless asked (see `SKILL.md`). UI text in English.
- The whole repo is in English.
- Third-party files: `assets/textures/` and `vendor/lft_productions/` (LFT_Productions, permission 2026-12-06),
  `assets/icons/` (@gvesster). See `assets/CREDITS.md`. Textures in Studio: `tools/install_assets.luau` (never run).
- For AIs: `SKILL.md`, `docs/effects.md`, `docs/screens.md`.

## Somewhat important
- The lab (`lab/index.html`) is a JavaScript simulation: keep its values equal to `StudUI.Motions`.
- Never commit the `.rbxm` file.
- Drawn studs cost many instances: plan for `Theme.StudImage`.
- The permission screenshot from LFT_Productions is still missing from `assets/CREDITS.md`.
