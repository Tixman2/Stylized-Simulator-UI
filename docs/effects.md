# Effects: reference for AIs

Values read in the reference model's scripts (`vendor/lft_productions/`) and rewritten in
`StudUI.Motions` (`src/StudUI.luau`). Sheets in `refs/` and curves in `refs/effects.json` are rendered by
`python3 tools/render_refs.py` from `lab/index.html`: a **simulation**, not a Roblox capture.
For the look, use `refs/screens/`.

## Springs (`StudUI.Motions`)
Scales are relative to the resting size. Held is 1.08 / 0.88 for every blank square.

| Motion | Used by | Hover | Click scale | Click speed | Stiffness | Damping (exit) | Extra |
|---|---|---|---|---|---|---|---|
| Jelly | icon buttons, wides, drawn buttons | 1.06 | 1.16 / 0.78 | -3.8 / 5.8 | 300 | 20 (36) | held 1.12 / 0.82 |
| BLUE | blank blue square | 1.08 / 1.02 | 1.25 / 0.9 | -2.4 / 1.5 | 220 | 22 (36) | wide squash |
| GREEN | blank green square | 1.03 / 1.09 | 0.85 / 1.24 | 2.5 / -3.4 | 270 | 19 (36) | tall stretch |
| YELLOW | blank yellow square | 1.08 | 1.13 | 1.5 | 420 | 24 (41) | second bounce to 1.09 after 0.16 s |
| PURPLE | blank purple square | 1.05 | 0.9 | 1.8 | 145 | 18 (36) | slow shrink and swell |
| RAINBOW | blank rainbow square | 1.07 | 1.18 | -1.8 | 260 | 22 (36) | tint HSV((t*2)%1, 0.32, 1) for 0.65 s |
| RED | blank red square | 1.04 | 1.25 / 0.7 | -4 / 5 | 480 | 26 (43.8) | hard squash |
| WHITE | blank white square | 1.035 | 1.1 | -1 | 380 | 30 (39) | transparency +0.28 fading over 0.22 s |

The spring is integrated in steps of at most 1/120 s, with the frame time capped at 0.1 s.

## Other effects
| Effect | Target | Settings | Sheet |
|---|---|---|---|
| Burst | icon buttons, on click | 9 copies, distance 0.65 to 1.3 x button, 0.45 to 0.65 s, Quart Out, fade over the 2nd half | `refs/jelly.png` |
| Gleam | icon buttons and squares | translucent copy (0.72), band at 20°, 1 s Sine InOut, 2 s pause | `refs/gleam.png` |
| Shine | wide buttons | band at 18-28°, 0.85 to 1.3 s Sine InOut, pause 1.5 to 3.5 s | `refs/shine.png` |
| Glow | everything | `UIShadow`, blur 20 px, transparency 0.5 | all |
| Sound | hover and click | pitch 1.2 volume 0.08; pitch 0.98-1.02 volume 0.28 | |

## Known differences from the pack
- Drawn buttons squash their face. Texture buttons use `ScaleType.Fit`: they shrink or grow without
  stretching (inferred from the properties, to check in Play).
- The kit adds the jelly spring to wide buttons; the pack only gives them the shine.
- No squash while held with a keyboard or gamepad.
- The lab only simulates Jelly and RAINBOW.
