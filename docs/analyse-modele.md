# Analyse du modèle de référence

https://create.roblox.com/store/asset/117492036145545/STUDUI (scripts signés « LFT_Productions »).
Fichier `.rbxm` décodé et lu sans être exécuté. Ni le fichier, ni son code, ni ses identifiants d'images ne sont dans ce dépôt.

## Structure
59 `ImageButton`, 59 `LocalScript`, 34 `Decal`, 22 `UIShadow`, 12 `UIStroke`, 11 `TextLabel`, 8 `ImageLabel`, 7 `UIAspectRatioConstraint`.
Un `ScreenGui` avec trois groupes : planche de fenêtres, planche de boutons, HUD assemblé.

## Construction
- Boutons et fenêtres sont des **images toutes faites** (`ScaleType.Fit`), pas des studs construits en objets.
- Tailles en Scale : carré 0,0514 x 0,1024 ; large 0,1488 x 0,1205 ; fenêtre de réglages 0,4385 x 0,6518 (ratio 1,306).
- Police : FredokaOne. Contour de texte noir de 5 px ; titres et compteur en épaisseur relative (0,05 et 0,066).
- Halo : `UIShadow`, flou 20 px, transparence 0,5 (0,8 à 0,9 dans la fenêtre).
- Fonds plein écran des planches de présentation : noir, 0,5 et 0,45. Corps de fenêtre : noir, 0,7.

## Animations
| Réglage | Boutons à icône | Carrés vierges |
|---|---|---|
| Survol | 1,06 | 1,07 |
| Maintien (x, y) | 1,12 / 0,82 | 1,08 / 0,88 |
| Raideur / amortissement | 300 / 20 (36 à la sortie) | 260 / 22 (36) |
| Clic | écrasement 1,16 / 0,78 puis rebond | gonflement 1,18 + flash arc-en-ciel 0,65 s |
| Éclat | 9 copies, 0,45 à 0,65 s | aucun |

- Reflet des boutons larges : angle 18 à 28°, durée 0,85 à 1,3 s (Sine InOut), pause 1,5 à 3,5 s.
- Reflet des carrés : 1 s, puis 2 s de pause, en boucle.
- Un son à l'entrée de la souris et au clic.

## Sécurité
Recherche dans les scripts : aucun `require`, `loadstring`, `getfenv`, appel HTTP ni remote repéré.
Services utilisés : TweenService, RunService, UserInputService, Debris, ContentProvider.

## Écarts du kit
Le kit applique un seul ressort (valeurs des boutons à icône) à tous les boutons, y compris les larges.
Les studs sont des objets de taille fixe : ils ne se déforment pas avec le ressort, contrairement aux images du modèle.
Il ne reprend ni les images, ni les sons, ni le flash arc-en-ciel. Manette et clavier ne déclenchent pas l'écrasement au maintien.
