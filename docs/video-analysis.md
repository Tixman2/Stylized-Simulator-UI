# Reference video analysis

Reference: "I Made a FREE STUD UI PACK for Roblox!" https://www.youtube.com/watch?v=LqMGUPWTJfc
Logo visible in the scene: "LFT Productions".

**Method**: 1280x720 file, 60 fps, 78.4 s, 4701 frames extracted. 157 thumbnails (2 fps) reviewed across the whole video;
sizes, colors, shine and hover measured on the original frames. Not every frame was viewed one by one.
The soundtrack was not analyzed. Values come from a compressed video: within ±2 px and ±8 color levels.

## Timeline
| Time | Content |
|---|---|
| 0 to 17 s | Full HUD with a "SETTING'S" window |
| 17.5 to 39.8 s | Sheet: 24 icon buttons, 7 blank squares, 8 blank wide buttons |
| 39.8 to 40.7 s | Editing transition (blurred zoom), not a UI animation |
| 40.5 to 51 s | 6 blank windows: red, green, cyan, orange, white, purple |
| 51 s to the end | Preview of a weapon and its effects: not UI |

Letter-by-letter subtitles and the big hand cursor are editing overlays.

## Measurements (px at 1280x720)
| Element | Size |
|---|---|
| Square button | 63 to 64, horizontal step 73, vertical 81 (HUD) or 91 (sheet) |
| Blank wide button | 187 x 74 |
| Settings buttons | about 192 x 76, 2 columns, step 255 x 94 |
| Top tabs | 158x62, 190x76 (center, larger), 157x63 |
| Settings window | header about 560 x 106, body inset about 20 |
| Blank window | header 420 x 79, body 389 x 228 (inset 16) |
| Counter | about 188 x 72 |

## Style
- Square corners, thin dark outline (about 2 px).
- Raised **square** studs (hollow + light L-shaped edge, alternating), about 9 px, step about 17 px.
- Light diagonal stripes on top.
- Rounded white uppercase text with a thick black outline.
- Soft colored glow around HUD elements (`UIShadow` in the model).
- Translucent black window body.

## Gradients (top, middle, bottom)
| Name | Colors |
|---|---|
| Cyan | #29FAF6 #16C4F7 #1488EC |
| Aqua (wide) | #1DBEF0 #17F1E6 #1DFFCA |
| Lime | #C7FF21 #BFFF11 #CAFF18 |
| Green (wide) | #3EFF14 #81FF0F #ACFF12 |
| Purple | #D400ED #AD00F1 #7900E9 |
| Orange | #F8F320 #F5B40F #E76410 |
| Yellow (wide) | #FAFF1A #F8E711 #F4B812 |
| Red | #DA0010 #A70005 #5E0006 |
| Pink (wide) | #E1001F #E6006A #E30099 |
| White | #F3F3F3 #B9B9B9 #676968 |
| Rainbow | #E34BDA #E3FF1F #48FFC4 |

## Animations
| Effect | Measurement |
|---|---|
| Shine on wide buttons | left to right, median 16 frames (0.27 s) visible, 12 to 22 (full duration in the model: 0.85 to 1.3 s) |
| Time between shines | median 206 frames (3.4 s), 152 to 286, offset between buttons |
| Growth | square from 64 to 70-75 px. Corrected by the model: hover 1.06-1.07; more than that is the click bounce |
| Icon burst | the icon squashes, then small copies fly out in a circle (9 per click in the model) |

Trigger confirmed by the model: the click.

## Model
See [model-analysis.md](model-analysis.md).
