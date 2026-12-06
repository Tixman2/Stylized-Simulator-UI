# Contexte du projet

## Important
- Kit d'UI Roblox style stud de simulateur : `src/StudUI.luau`, démo `examples/hud_demo.client.luau`.
- Référence : `docs/analyse-modele.md` (prioritaire) et `docs/analyse-video.md`.
- État : code **jamais exécuté** dans Roblox Studio. Premier travail : le tester et corriger.
- Règle : toujours les mêmes textures et effets, jamais la même structure sauf demande explicite (voir `SKILL.md`). Textes de l'UI en anglais.
- Images tierces autorisées : `assets/textures/` (LFT_Productions, accord du 6/12/2026) et `assets/icons/` (@gvesster). Voir `assets/CREDITS.md`. Textures : `tools/install_assets.luau` (jamais testé).
- IA : `SKILL.md` et `docs/effets.md`. Labo : `lab/index.html`, références : `python3 tools/render_refs.py`.

## Un peu important
- Le labo est une simulation JavaScript : garder ses réglages identiques à `StudUI.Theme`.
- Ne pas committer le `.rbxm` ni ses scripts (accord limité aux images).
- Studs dessinés coûteux en instances : prévoir `Theme.StudImage`.
