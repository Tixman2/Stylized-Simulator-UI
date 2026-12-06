---
name: stylized-simulator-ui
description: Construire une interface Roblox de simulateur au style stud (HUD, boutons, fenêtres, textures, reflets, éclats) avec le module StudUI. À utiliser quand l'utilisateur demande une UI stud, simulator ou cartoon à studs dans Roblox.
---

# UI stud de simulateur

## Règle principale : mêmes textures, structure différente
**Toujours identique** (sauf demande contraire) :
- les textures installées, via `StudUI.AssetButton` et `StudUI.AssetWindow` ;
- les effets du kit, la police FredokaOne, le texte blanc à contour noir.

**Textes à l'écran en anglais**, sauf si l'utilisateur demande une autre langue.

**Toujours conçu pour le jeu de l'utilisateur** :
- la disposition à l'écran, le nombre et la taille des boutons ;
- les menus et leur organisation (grille, liste, onglets, barre en bas ou sur un côté) ;
- les textes, et les icônes et couleurs choisies selon la fonction de chaque bouton.

Ne pas reproduire le HUD de la vidéo (HOME / SHOP / CENTRE en haut, grille à gauche, « $ 1000 », SETTING'S),
sauf si l'utilisateur demande une copie. Avant de coder, décrire la structure proposée en quelques lignes.

1. Lire `docs/regles-ui.md`, `docs/ecrans.md` (schémas d'écrans), `docs/reperes-video.md` et `docs/effets.md`. Pour l'apparence, demander à l'utilisateur
   des captures de la vidéo. Ne pas imiter `refs/` ni `lab/` : approximations pour les mouvements seulement.
2. Créer le ModuleScript `ReplicatedStorage.StudUI` avec le contenu de `src/StudUI.luau`.
3. Installer les textures (voir ci-dessous). Si c'est impossible, le dire à l'utilisateur ; n'utiliser les
   boutons dessinés (`StudUI.Button`, `StudUI.Window`) qu'avec son accord.
4. Lire `examples/assets_demo.client.luau` (textures) ou `examples/hud_demo.client.luau` (dessiné) pour
   l'usage des fonctions, pas comme maquette.
5. Tester dans Studio (Play, émulateur mobile, console, capture) avant d'annoncer que c'est fini.
6. Ne pas ajouter au dépôt les images, identifiants, modèles, code ou sons d'un tiers sans autorisation.

## Voir les icônes (références locales)
Si l'utilisateur a son fichier `.rbxm` du modèle et que le réseau le permet :
`python3 tools/icones_locales.py chemin/studui.rbxm`, puis regarder les images de `refs_locales/`.
Ne jamais les committer ni les publier.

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
StudUI.AssetButton(parent, { Asset = "Squares/PURPLE", Icon = "PET" }) -- carré coloré + icône seule
local window = StudUI.AssetWindow(gui, "SHOP", "RED")
```
