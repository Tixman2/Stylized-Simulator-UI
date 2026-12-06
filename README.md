# Stylized Simulator UI

Kit Roblox (Luau) et skill Claude Code pour construire des interfaces « stud » de simulateur.

> **État : v1 non testée.** Le code n'a pas encore été exécuté dans Roblox Studio.

## Contenu
| Fichier | Rôle |
|---|---|
| `src/StudUI.luau` | Surfaces à studs, boutons, reflets, éclats, fenêtres, mise à l'échelle |
| `examples/hud_demo.client.luau` | HUD complet et fenêtre de réglages |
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
- Icônes et sons non fournis. Passez vos propres images avec `Icon = "rbxassetid://..."`.
- Studs dessinés avec beaucoup d'instances : renseignez `StudUI.Theme.StudImage` avec votre tuile.

## Crédit
Style étudié d'après la vidéo [I Made a FREE STUD UI PACK for Roblox!](https://www.youtube.com/watch?v=LqMGUPWTJfc)
(logo « LFT Productions » visible). Ce dépôt est une reconstruction en code : il ne contient aucun fichier de ce pack
et n'est pas affilié à son auteur.
