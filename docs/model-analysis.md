# Reference model analysis

https://create.roblox.com/store/asset/117492036145545/STUDUI (scripts signed "LFT_Productions").
The `.rbxm` file was decoded and read without running it. Its images and scripts are in `assets/textures/`
and `vendor/lft_productions/`, with the author's permission.

## Structure
59 `ImageButton`, 59 `LocalScript`, 34 `Decal`, 22 `UIShadow`, 12 `UIStroke`, 11 `TextLabel`, 8 `ImageLabel`, 7 `UIAspectRatioConstraint`.
One `ScreenGui` with three groups: window sheet, button sheet, assembled HUD.

## Construction
- Buttons and windows are **ready-made images** (`ScaleType.Fit`), not studs built from objects.
- Scale sizes: square 0.0514 x 0.1024; wide 0.1488 x 0.1205; settings window 0.4385 x 0.6518 (ratio 1.306).
- Font: FredokaOne. Black text outline of 5 px; titles and counter use relative thickness (0.05 and 0.066).
- Glow: `UIShadow`, blur 20 px, transparency 0.5 (0.8 to 0.9 inside the window).
- Full-screen backgrounds of the showcase sheets: black, 0.5 and 0.45. Window body: black, 0.7.

## Animations
| Setting | Icon buttons | Blank squares |
|---|---|---|
| Hover | 1.06 | 1.035 to 1.09, per color |
| Held (x, y) | 1.12 / 0.82 | 1.08 / 0.88 |
| Stiffness / damping | 300 / 20 (36 on exit) | 145 to 480, per color |
| Click | squash 1.16 / 0.78, then bounce | one effect per color, see [effects.md](effects.md) |
| Burst | 9 copies, 0.45 to 0.65 s | none |

- Wide button shine: angle 18 to 28°, duration 0.85 to 1.3 s (Sine InOut), pause 1.5 to 3.5 s.
- Square gleam: 1 s, then a 2 s pause, looping.
- A sound on pointer enter and on click.

## Safety
Search in the scripts: no `require`, `loadstring`, `getfenv`, HTTP call or remote found.
Services used: TweenService, RunService, UserInputService, Debris, ContentProvider.

## Effects in the kit
See [effects.md](effects.md), which also lists the differences.
