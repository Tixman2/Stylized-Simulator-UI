---
name: stylized-simulator-ui
description: Construire une interface Roblox de simulateur au style stud (HUD, boutons, fenêtres, textures, reflets, éclats) avec le module StudUI. À utiliser quand l'utilisateur demande une UI stud, simulator ou cartoon à studs dans Roblox.
---

# UI stud de simulateur

1. Lire `docs/regles-ui.md`, `docs/reperes-video.md` et `docs/effets.md`. Pour l'apparence, demander à l'utilisateur
   des captures de la vidéo. Ne pas imiter `refs/` ni `lab/` : approximations pour les mouvements seulement.
2. Créer le ModuleScript `ReplicatedStorage.StudUI` avec le contenu de `src/StudUI.luau`.
3. Textures : voir ci-dessous. Sans elles, utiliser les boutons dessinés (`StudUI.Button`, `StudUI.Window`).
4. Partir de `examples/assets_demo.client.luau` (textures) ou `examples/hud_demo.client.luau` (dessiné).
5. Tester dans Studio (Play, émulateur mobile, console, capture) avant d'annoncer que c'est fini.
6. Ne pas ajouter au dépôt les images, identifiants, modèles, code ou sons d'un tiers sans autorisation.

## Installer les textures
Avec le serveur MCP de Roblox Studio : exécuter le contenu de `tools/install_assets.luau` en mode édition
(`execute_luau`). Si le téléchargement est refusé : insérer l'asset `117492036145545` (`insert_asset`),
relancer le script, puis supprimer la copie insérée.

Sans accès à Studio : donner le script à l'utilisateur pour la barre de commande. Ne pas prétendre
avoir installé les textures.

## Noms disponibles
- `Icons/` : AURA CHAT CLICKER CODES DOWN EXIT GEMS GIFT LIKE MINUS MONEY PET PLAYER PLUS POTION REBIRTH SETTINGS SHOP SKIP STAR TP UP VIP WHEELSPIN
- `Squares/` : BLUE GREEN PURPLE YELLOW RED RAINBOW WHITE
- `Wides/` : CYAN PURPLE YELLOW RED PINK WHITE RAINBOW GREEN
- `Windows/` : BLUE GREEN PURPLE RED WHITE YELLOW

```lua
StudUI.AssetButton(parent, { Asset = "Icons/SHOP", OnClick = openShop })
StudUI.AssetButton(parent, { Asset = "Wides/GREEN", Text = "BUY" })
local window = StudUI.AssetWindow(gui, "SHOP", "RED")
```
