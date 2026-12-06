# Contexte du projet

## Important
- Kit d'UI Roblox style stud de simulateur : `src/StudUI.luau`, démo `examples/hud_demo.client.luau`.
- Référence : `docs/analyse-modele.md` (prioritaire) et `docs/analyse-video.md`.
- État : code **jamais exécuté** dans Roblox Studio. Premier travail : le tester et corriger.
- Règle : toujours les mêmes textures et effets, jamais la même structure sauf demande explicite (voir `SKILL.md`). Textes de l'UI en anglais.
- Seul asset tiers autorisé : `assets/icons/` (Free Icon Pack de @gvesster, voir `CREDITS.md`). Fonds à studs du modèle : jamais. Textures : `tools/install_assets.luau` (jamais testé).
- IA : `SKILL.md` et `docs/effets.md`. Labo : `lab/index.html`, références : `python3 tools/render_refs.py`.

## Un peu important
- Le labo est une simulation JavaScript : garder ses réglages identiques à `StudUI.Theme`.
- Ne jamais committer le `.rbxm`, son code ou ses identifiants d'images.
- Studs dessinés coûteux en instances : prévoir `Theme.StudImage`.
