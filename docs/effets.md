# Effets : référence pour les IA

> `refs/` et `lab/` reproduisent mal l'apparence. Pour le visuel, voir [reperes-video.md](reperes-video.md).

Planches dans `refs/` et courbes dans `refs/effets.json`, générées par `python3 tools/render_refs.py`
à partir de `lab/index.html`. C'est une **simulation** des réglages, pas une capture de Roblox.
Les réglages viennent du modèle de référence (voir [analyse-modele.md](analyse-modele.md)).

| Effet | Cible | Réglages | Planche |
|---|---|---|---|
| Ressort | icônes, boutons du kit | survol 1,06 ; maintien 1,12 / 0,82 ; clic 1,16 / 0,78, vitesse -3,8 / 5,8 ; raideur 300, amortissement 20 (36 à la sortie) | `refs/jelly.png` |
| Éclat | icônes (au clic) | 9 copies, distance 0,65 à 1,3 fois le bouton, 0,45 à 0,65 s, Quart Out, fondu sur la 2e moitié | `refs/jelly.png` |
| Pop + arc-en-ciel | carrés vierges | clic 1,18, vitesse -1,8 ; raideur 260, amortissement 22 ; teinte HSV((t*2)%1, 0.32, 1) pendant 0,65 s | `refs/pop.png` |
| Lueur | icônes et carrés à textures | copie à transparence 0,72, bande à 20°, 1 s Sine InOut, pause 2 s | `refs/gleam.png` |
| Reflet | boutons larges | bande à 18-28°, 0,85 à 1,3 s Sine InOut, pause 1,5 à 3,5 s | `refs/shine.png` |
| Halo | tous | `UIShadow`, flou 20 px, transparence 0,5 | toutes |
| Son | survol et clic | hauteur 1,2 volume 0,08 ; hauteur 0,98-1,02 volume 0,28 ; seulement avec les textures installées ou `Theme.SoundId` | |

## Écarts connus
- Boutons dessinés : la face s'écrase. Boutons à textures : les images sont en `ScaleType.Fit`, elles
  rétrécissent ou grossissent sans se déformer (déduit des propriétés, à vérifier en Play).
- Le kit ajoute le ressort aux boutons larges à textures ; le modèle n'y met que le reflet.
- Pas d'écrasement au maintien au clavier ou à la manette.
