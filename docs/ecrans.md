# Écrans de référence

Maquettes dans `refs/ecrans/`, avec les vraies textures (`assets/`, voir `assets/CREDITS.md`).
Dispositions originales, textes en anglais. Couleur d'un carré = rareté : WHITE, GREEN, BLUE, PURPLE, YELLOW, RAINBOW.
Police de remplacement : en jeu, FredokaOne.

Ce sont des **modèles de disposition** : en reprendre l'organisation pour le jeu de l'utilisateur,
pas les copier tels quels (voir la règle dans `SKILL.md`). Seule la boutique existe en code
(`examples/shop_demo.client.luau`). Barres de progression et champ de saisie n'ont pas encore
de fonction dans le kit.

| Écran | Fichier | Textures |
|---|---|---|
| Boutique | `0_shop.png` | Windows/PURPLE, Squares + icône, Wides GREEN/RED (prix), Wides CYAN (gemmes) |
| HUD de jeu | `1_hud.png` | Wides CYAN/GREEN (monnaies), Icons du menu, Squares + icône (boosts, bouton de clic), Wides/PURPLE (QUESTS) |
| Inventaire de pets | `2_pets.png` | Windows/GREEN, Squares + PET, Wides YELLOW/GREEN/RED |
| Rebirth | `3_rebirth.png` | Windows/RED, Squares BLUE/RAINBOW + MONEY, icône SKIP, Wides/RAINBOW |
| Réglages | `4_settings.png` | Windows/BLUE, Wides GREEN (ON) / RED (OFF) |
| Récompenses quotidiennes | `5_daily.png` | Windows/PURPLE, Squares + icônes, Wides/GREEN (CLAIM) |
| Codes | `6_codes.png` | Windows/BLUE, icône LIKE, Wides/GREEN (REDEEM) |
| Roue de la chance | `7_spin.png` | Windows/PURPLE, icônes WHEELSPIN et DOWN, Wides RAINBOW/GREEN |

Le titre de chaque fenêtre a son icône à gauche (`StudUI.AssetWindow(..., icon)`).
