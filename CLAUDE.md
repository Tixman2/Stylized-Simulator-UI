# Project context

## Mandatory rule for every AI agent
1. **Same textures and effects, never the same layout.** `refs/screens/` and `examples/` show the style
   and the function calls. Do not rebuild them, unless the user explicitly asks for a copy.
2. **Before writing UI code**, show the user a short plan: what the screen is for, its layout, and at least
   **3 concrete layout differences** from the closest screen in `refs/screens/` and from `examples/`.
3. On-screen text in English unless the user asks otherwise.
4. Full instructions: `SKILL.md`.

## Important
- Roblox stud simulator UI kit: `src/StudUI.luau`. Examples in `examples/`.
- Reference: `docs/model-analysis.md` (first) and `docs/video-analysis.md`.
- Status: tested in Roblox Studio on 2026-12-06 (installer, buttons, windows, Panel, Bar, Counter, Static).
  Drawn studs cost thousands of instances: set `Theme.StudImage` to the uploaded `assets/tiles/studs.png` (id still missing).
- The whole repo is in English.
- Third-party files: `assets/textures/` and `vendor/lft_productions/` (LFT_Productions, permission 2026-12-06),
  `assets/icons/` (@gvesster). See `assets/CREDITS.md`. Textures in Studio: `tools/install_assets.luau` (works).
- For AIs: `SKILL.md`, `docs/effects.md`, `docs/screens.md`.

## Somewhat important
- The lab (`lab/index.html`) is a JavaScript simulation: keep its values equal to `StudUI.Motions`.
- Never commit the `.rbxm` file.
- The permission screenshot from LFT_Productions is still missing from `assets/CREDITS.md`.
