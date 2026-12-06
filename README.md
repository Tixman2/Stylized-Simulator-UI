# Stylized Simulator UI

Roblox (Luau) kit and Claude Code skill for stud-style simulator interfaces.

> **Status:** installer, buttons, windows, counters, bars and panels tested in Roblox Studio on 2026-12-06.
> Not tested yet: phones, gamepad, published games.

![Small HUD pieces in Roblox Studio](refs/screens/studio_widgets.jpg)

> **AI agents: read [`SKILL.md`](SKILL.md) first.** Same textures and effects, but **never copy a layout**
> from `refs/screens/` or `examples/`. Every new screen needs its own structure.

## Contents
| Path | What it is |
|---|---|
| `src/StudUI.luau` | Buttons, windows, panels, bars, counters, springs, shine, bursts, glow, scaling |
| `src/StudWidgets.luau` | Small HUD pieces: toast, badge, popup, timer, toggle, tooltip |
| `assets/tiles/` | Seamless stud tiles for panels and bars of any size (see its README) |
| `tools/install_assets.luau` | Installs the STUDUI textures from Roblox into `ReplicatedStorage.StudAssets` |
| `examples/shop_demo.client.luau` | Shop with tabs, rarity cards and gem prices |
| `examples/widgets_demo.client.luau` | Small HUD pieces together (tested in Studio) |
| `examples/index_demo.client.luau` | Pet index: rarity filters, scrolling grid, locked cards, bar, counters (tested in Studio) |
| `examples/assets_demo.client.luau` | Small HUD with the textures |
| `examples/hud_demo.client.luau` | HUD drawn in code, no textures |
| `assets/textures/` | STUDUI textures by LFT_Productions, published with permission |
| `assets/icons/` | 24 icons from the [Free Icon Pack](https://gvesster.itch.io/free-icon-pack) by @gvesster |
| `vendor/lft_productions/` | Original effect scripts by LFT_Productions, published with permission |
| `refs/screens/`, `docs/screens.md` | 8 mock-ups: shop, HUD, pets, rebirth, settings, daily rewards, codes, spin |
| `docs/effects.md`, `refs/*.png` | Effect settings and motion curves |
| `lab/index.html` | Try the effects in a browser |
| `tools/download_refs.py` | Downloads the model's images to your machine from your `.rbxm` |
| `docs/` | Video and model analysis, UI rules, sources |
| `SKILL.md` | Full instructions for AI agents |
| `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/`, `.cursor/`, `.windsurfrules` | The same rule, in the file each AI tool loads by itself |

## Install in Studio
1. ModuleScripts `StudUI` and `StudWidgets` in `ReplicatedStorage`: paste `src/StudUI.luau` and `src/StudWidgets.luau`.
2. Command bar: paste `tools/install_assets.luau`, press Enter. Check `ReplicatedStorage.StudAssets`.
3. LocalScript in `StarterPlayer > StarterPlayerScripts`: paste `examples/shop_demo.client.luau`.
4. Play.

The installer downloads the [STUDUI model](https://create.roblox.com/store/asset/117492036145545/STUDUI)
and only reads its properties (images, sizes, glows, sound id). If the model is removed or reorganized, it fails.

## Example
```lua
local StudUI = require(game.ReplicatedStorage.StudUI)
local gui = StudUI.ScreenGui(game.Players.LocalPlayer.PlayerGui, "HUD")
local window = StudUI.AssetWindow(gui, "SHOP", "PURPLE", nil, "SHOP")
StudUI.AssetButton(window.Body, {
	Asset = "Wides/GREEN", Text = "BUY",
	Position = UDim2.fromOffset(250, 160),
	OnClick = function() print("validate on the server") end,
})
```

## Limits
- Untested in Studio; the installer depends on the public model staying as it is.
- Textures are 420 px thumbnails returned by Roblox, not the original files.
- Drawn studs use many instances: set `StudUI.Theme.StudImage` to a tile you own.

## Credits
Style, textures and effects: LFT_Productions, from the video
[I Made a FREE STUD UI PACK for Roblox!](https://www.youtube.com/watch?v=LqMGUPWTJfc). Icons: @gvesster.
Details and permissions: [`assets/CREDITS.md`](assets/CREDITS.md). Not affiliated with either author.
