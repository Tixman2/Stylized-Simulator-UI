---
name: stylized-simulator-ui
description: Build a stud-style Roblox simulator UI (HUD, buttons, windows, textures, shine, bursts) with the StudUI module. Use when the user asks for a stud, simulator or cartoon stud UI in Roblox.
---

# Stud simulator UI

## Main rule: same textures, different structure
**Always the same** (unless the user asks otherwise):
- the installed textures, through `StudUI.AssetButton` and `StudUI.AssetWindow`;
- the kit's effects, the FredokaOne font, white text with a black outline.

**On-screen text in English**, unless the user asks for another language.

**Always designed for the user's game**:
- the layout, the number and size of buttons;
- the menus and how they are organized (grid, list, tabs, bottom or side bar);
- the texts, and the icons and colors chosen for what each button does.

**Never copy a layout** from the video, `refs/screens/` (8 mock-ups) or `examples/`, unless the user
explicitly asks for a copy. They show the style and how to call the functions, not screens to rebuild.
Asked for "a shop" when `refs/screens/0_shop.png` and `examples/shop_demo.client.luau` exist? Build a different shop.

### Before writing any UI code
Write a short brief and show it to the user:
1. What the screen is for, in the user's game.
2. The layout: where the window sits, how items are arranged (grid, list, carousel, tabs, sidebar...).
3. **Differences**: at least 3 concrete layout differences from the closest screen in `refs/screens/`
   and from `examples/` (e.g. tabs on the side instead of the top, list instead of grid, currency at the bottom).
If you cannot name 3 differences, redesign before coding.

1. Read `docs/ui-rules.md`, `docs/screens.md`, `docs/effects.md`. For the look: `refs/screens/` and `assets/`.
   `lab/` and `refs/*.png` only approximate the motion.
2. Create the ModuleScripts `ReplicatedStorage.StudUI` and `ReplicatedStorage.StudWidgets` from `src/`.
   Prefer small HUD pieces (counters, timers, badges, toasts, popups) over big windows: a simulator HUD is mostly small pieces.
3. Install the textures (below). If that is impossible, tell the user; use the drawn buttons
   (`StudUI.Button`, `StudUI.Window`) only with their agreement.
4. Build **every visible surface** from kit pieces (below). Never a flat colored Frame as a panel, never a
   texture stretched to another aspect ratio, never a whole button texture tiled as a pattern.
5. Read `examples/` only to learn the function calls. Do not reuse their layout, sizes, positions or item lists.
6. Test in Studio (Play, mobile emulator, output, screenshot) before saying it is done.
7. Third-party files allowed: those in `assets/` and `vendor/` (see `assets/CREDITS.md`). Nothing else without permission.

## Install the textures
With the Roblox Studio MCP server: run the content of `tools/install_assets.luau` in edit mode
(`execute_luau`). If the download is refused: insert asset `117492036145545` (`insert_asset`),
run the script again, then delete the inserted copy.

Without access to Studio: give the script to the user for the command bar. Never claim
the textures are installed.

## Available names
- `Icons/`: AURA CHAT CLICKER CODES DOWN EXIT GEMS GIFT LIKE MINUS MONEY PET PLAYER PLUS POTION REBIRTH SETTINGS SHOP SKIP STAR TP UP VIP WHEELSPIN
- `Squares/`: BLUE GREEN PURPLE YELLOW RED RAINBOW WHITE (each has its own click motion, see `docs/effects.md`)
- `Wides/`: CYAN PURPLE YELLOW RED PINK WHITE RAINBOW GREEN
- `Windows/`: BLUE GREEN PURPLE RED WHITE YELLOW

```lua
StudUI.AssetButton(parent, { Asset = "Icons/SHOP", OnClick = openShop })
StudUI.AssetButton(parent, { Asset = "Wides/GREEN", Text = "BUY" })
StudUI.AssetButton(parent, { Asset = "Squares/PURPLE", Icon = "PET" }) -- colored square + standalone icon
local window = StudUI.AssetWindow(gui, "SHOP", "RED", nil, "SHOP") -- last argument: title icon
```

## Kit pieces
| Need | Function |
|---|---|
| Clickable icon, square or wide button | `StudUI.AssetButton` |
| Window with title, icon and close button | `StudUI.AssetWindow` |
| Background, card, list row, any size | `StudUI.Panel` (palette `Dark` for quiet backgrounds) |
| Progress bar, health, XP, timer | `StudUI.Bar` |
| Currency or stat display | `StudUI.Counter` |
| Non-clickable texture: banner, label, slot | `StudUI.Static` |
| Text | `StudUI.Label` |
| Notification sliding in from the edge | `StudWidgets.Toast` |
| Red count on a button corner | `StudWidgets.Badge` |
| "+25" rising from a click | `StudWidgets.Popup` |
| Boost with countdown | `StudWidgets.Timer` |
| ON / OFF switch | `StudWidgets.Toggle` |
| Hover hint | `StudWidgets.Tooltip` |

```lua
StudUI.Preload() -- once, before building the UI
local cash = StudUI.Counter(anchor, { Asset = "Wides/GREEN", Icon = "MONEY", Text = "0", Size = Vector2.new(200, 82) })
cash.Set("1,250")
local xp = StudUI.Bar(anchor, { Palette = "Purple", Size = Vector2.new(400, 30), Value = 0.4, Text = "40 / 100" })
xp.Set(0.55, "55 / 100")
local card = StudUI.Panel(window.Body, { Size = Vector2.new(300, 64), Palette = "Dark" }) -- children go in `card`
StudUI.Static(card, { Asset = "Squares/YELLOW", Icon = "STAR", Size = Vector2.new(52, 52) })
```

Keep texture sizes close to their ratio: icons and squares about 1:1.1, wides about 2.2:1, windows about 1.33:1.

## Stud tiles
Panels, bars and drawn buttons get their studs from `assets/tiles/studs.png` once it is uploaded and
`StudUI.Theme.StudImage` is set (see `assets/tiles/README.md`). Without it, every stud is 3 instances:
ask the user for the asset id instead of shipping thousands of instances. One tile per surface; never use
`lattice.png` on panels or bars.
