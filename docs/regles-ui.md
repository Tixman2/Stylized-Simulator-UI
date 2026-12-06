# Règles UI

## Style
- Coins droits, contour sombre fin, dégradé trois tons, studs carrés, texte blanc à contour noir.
- Une couleur par fonction : rouge pour fermer ou acheter en avant, vert pour confirmer, une teinte par fenêtre.
- Élément principal plus grand que ses voisins (onglet central 190x76 contre 158x62).

## Mise en page
- Résolution de référence 1280x720, un `UIScale` par ancre (`StudUI.Anchor`).
- `ScreenInsets = CoreUISafeInsets`.
- Pas de `UIScale` partagé entre mise à l'échelle et animation.
- Couper les connexions aux objets qui survivent à l'interface.

## Performance
- Les studs dessinés coûtent 3 instances chacun : un bouton large en demande plus de 100, un bandeau plus de 400.
  Pour un vrai jeu, fournir `Theme.StudImage` (tuile à vous) avant de multiplier les écrans.
- Détruire une fenêtre fermée plutôt que la cacher : ses reflets s'arrêtent.

## Avant de dire « fini »
- Play dans Studio, console sans erreur.
- Émulateur : petit téléphone en paysage, tablette, 1080p. Tactile et souris.
- Tout achat validé côté serveur.
