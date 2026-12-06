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

Do not reproduce the video's HUD (HOME / SHOP / CENTRE at the top, grid on the left, "$ 1000", SETTING'S)
unless the user asks for a copy. Before coding, describe the proposed structure in a few lines.

1. Read `docs/ui-rules.md`, `docs/screens.md`, `docs/effects.md`. For the look: `refs/screens/` and `assets/`.
   `lab/` and `refs/*.png` only approximate the motion.
2. Create the ModuleScript `ReplicatedStorage.StudUI` with the content of `src/StudUI.luau`.
3. Install the textures (below). If that is impossible, tell the user; use the drawn buttons
   (`StudUI.Button`, `StudUI.Window`) only with their agreement.
4. Read `examples/shop_demo.client.luau`, `examples/assets_demo.client.luau` (textures) or
   `examples/hud_demo.client.luau` (drawn) for how to call the functions, not as layouts to copy.
5. Test in Studio (Play, mobile emulator, output, screenshot) before saying it is done.
6. Third-party files allowed: those in `assets/` and `vendor/` (see `assets/CREDITS.md`). Nothing else without permission.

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
