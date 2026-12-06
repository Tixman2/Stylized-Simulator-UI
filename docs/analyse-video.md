# Analyse de la vidéo de référence

Référence : « I Made a FREE STUD UI PACK for Roblox! » https://www.youtube.com/watch?v=LqMGUPWTJfc
Logo visible dans la scène : « LFT Productions ».

**Méthode** : fichier 1280x720, 60 i/s, 78,4 s, 4701 images extraites. 157 vignettes (2 i/s) regardées sur toute la durée ;
tailles, couleurs, reflets et survol mesurés sur les images d'origine. Toutes les images n'ont pas été regardées une par une.
La bande son n'a pas été analysée. Les valeurs viennent d'une vidéo compressée : à ±2 px et ±8 niveaux près.

## Déroulé
| Temps | Contenu |
|---|---|
| 0 à 17 s | HUD complet avec fenêtre « SETTING'S » |
| 17,5 à 39,8 s | Planche : 24 boutons à icône, 7 carrés vierges, 8 boutons larges vierges |
| 39,8 à 40,7 s | Transition de montage (zoom flou), pas une animation d'UI |
| 40,5 à 51 s | 6 fenêtres vierges : rouge, vert, cyan, orange, blanc, violet |
| 51 s à la fin | Aperçu d'une arme et de ses effets : hors UI |

Sous-titres tapés lettre par lettre et grosse main-curseur : ajouts de montage.

## Mesures (en px à 1280x720)
| Élément | Taille |
|---|---|
| Bouton carré | 63 à 64, pas horizontal 73, vertical 81 (HUD) ou 91 (planche) |
| Bouton large vierge | 187 x 74 |
| Boutons de réglages | environ 192 x 76, 2 colonnes, pas 255 x 94 |
| Onglets du haut | 158x62, 190x76 (central, plus grand), 157x63 |
| Fenêtre de réglages | bandeau environ 560 x 106, corps en retrait d'environ 20 |
| Fenêtre vierge | bandeau 420 x 79, corps 389 x 228 (retrait 16) |
| Compteur | environ 188 x 72 |

## Style
- Coins droits, contour sombre fin (environ 2 px).
- Studs **carrés** en relief (creux + arête claire en L, orientation alternée), environ 9 px, pas d'environ 17 px.
- Rayures diagonales claires en surimpression.
- Texte blanc arrondi, contour noir épais, majuscules.
- Halo coloré diffus autour des éléments du HUD (non reproduit dans le kit).
- Corps de fenêtre noir translucide.

## Dégradés (haut, milieu, bas)
| Nom | Couleurs |
|---|---|
| Cyan | #29FAF6 #16C4F7 #1488EC |
| Aqua (large) | #1DBEF0 #17F1E6 #1DFFCA |
| Lime | #C7FF21 #BFFF11 #CAFF18 |
| Green (large) | #3EFF14 #81FF0F #ACFF12 |
| Purple | #D400ED #AD00F1 #7900E9 |
| Orange | #F8F320 #F5B40F #E76410 |
| Yellow (large) | #FAFF1A #F8E711 #F4B812 |
| Red | #DA0010 #A70005 #5E0006 |
| Pink (large) | #E1001F #E6006A #E30099 |
| White | #F3F3F3 #B9B9B9 #676968 |
| Rainbow | #E34BDA #E3FF1F #48FFC4 |

## Animations
| Effet | Mesure |
|---|---|
| Reflet sur bouton large | gauche vers droite, médiane 16 images (0,27 s), de 12 à 22 |
| Intervalle entre reflets | médiane 206 images (3,4 s), de 152 à 286, décalé d'un bouton à l'autre |
| Agrandissement (survol probable) | carré de 64 à 70-75 px, soit +10 à +17 % |
| Éclat d'icône | l'icône se contracte, puis environ 8 copies miniatures partent en cercle ; 2e vague environ 0,23 s après |

Le déclencheur de l'éclat (clic, minuterie) n'est pas déterminable avec certitude. Le kit le lance au clic.

## Icônes vues (non copiées)
Roue, flèche haut, engrenage, patte, sac, capsule, flamme, curseur, cœur, code, flèche bas, main VIP,
bulle, avance rapide, avatar, gemme, croix, cadeau, plus, billet, potion, étoile, moins, bouton rond.

## Modèle STUDUI
https://create.roblox.com/store/asset/117492036145545/STUDUI : **non inspecté**. Pour le faire : sur PC, l'insérer dans
Studio, clic droit puis « Save to File » en `.rbxmx`. Lire ses scripts avant de les exécuter.
