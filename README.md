# Stylized Simulator UI

Kit Roblox (Luau) et skill Claude Code pour construire des interfaces « stud » de simulateur.

> **État : v1 non testée.** Le code n'a pas encore été exécuté dans Roblox Studio.

## Contenu
| Fichier | Rôle |
|---|---|
| `src/StudUI.luau` | Surfaces à studs, boutons, reflets, éclats, fenêtres, mise à l'échelle |
| `examples/hud_demo.client.luau` | HUD dessiné en code et fenêtre de réglages |
| `tools/install_assets.luau` | Installe les textures du modèle STUDUI depuis Roblox |
| `examples/assets_demo.client.luau` | HUD avec ces textures |
| `lab/index.html` | Labo : essayer les effets dans un navigateur |
| `tools/icones_locales.py` | Télécharge chez vous les images du modèle, comme références |
| `assets/textures/` | Textures du pack STUDUI de LFT_Productions, publiées avec son accord |
| `assets/icons/` | 24 icônes du [Free Icon Pack](https://gvesster.itch.io/free-icon-pack) de @gvesster |
| `docs/ecrans.md`, `refs/ecrans/` | 8 maquettes : boutique, HUD, pets, rebirth, settings, daily, codes, spin |
| `docs/reperes-video.md` | Références visuelles : moments clés de la vidéo |
| `docs/effets.md`, `refs/` | Réglages et courbes des effets (planches approximatives) |
| `docs/analyse-video.md` | Mesures : tailles, couleurs, animations |
| `docs/analyse-modele.md` | Valeurs réelles lues dans le modèle |
| `docs/regles-ui.md` | Règles de style, de mise en page et de performance |
| `docs/references.md` | Sources |
| `SKILL.md` | Instructions pour Claude Code |

Les réglages d'animation (ressort, reflet, éclat, halo) reprennent les valeurs du modèle de LFT_Productions, réécrites dans le code de ce dépôt.

## Installation dans Studio
1. ModuleScript `StudUI` dans `ReplicatedStorage` : coller `src/StudUI.luau`.
2. LocalScript dans `StarterPlayer > StarterPlayerScripts` : coller `examples/hud_demo.client.luau`.
3. Play.

## Textures
1. Dans Studio, ouvrir la barre de commande, coller `tools/install_assets.luau`, valider.
2. Vérifier le dossier `ReplicatedStorage.StudAssets`.
3. Utiliser `examples/assets_demo.client.luau` à la place de la démo dessinée.

Le script télécharge le [modèle STUDUI](https://create.roblox.com/store/asset/117492036145545/STUDUI) de LFT_Productions
et n'en lit que les propriétés (images, tailles, halos, identifiant du son). Les images restent les siennes :
respectez ses conditions et créditez-le. Si le modèle est retiré ou réorganisé, l'installation échoue.

## Exemple
```lua
local StudUI = require(game.ReplicatedStorage.StudUI)
local gui = StudUI.ScreenGui(game.Players.LocalPlayer.PlayerGui, "HUD")
local window = StudUI.Window(gui, "SHOP", "Orange")
StudUI.Button(window.Body, {
	Text = "BUY", Palette = "Green", Size = Vector2.new(192, 76),
	Position = UDim2.fromOffset(164, 110),
	OnClick = function() print("à valider côté serveur") end,
})
```

## Limites
- Images tierces : voir `assets/CREDITS.md`. Aucun son. Boutons dessinés : vos images avec `Icon = "rbxassetid://..."`.
- Studs dessinés avec beaucoup d'instances : renseignez `StudUI.Theme.StudImage` avec votre tuile.

## Crédit
Style étudié d'après la vidéo [I Made a FREE STUD UI PACK for Roblox!](https://www.youtube.com/watch?v=LqMGUPWTJfc)
(logo « LFT Productions » visible). Ce dépôt est une reconstruction en code : il ne contient aucun fichier de ce pack (l'installateur le télécharge depuis Roblox)
et n'est pas affilié à son auteur.
