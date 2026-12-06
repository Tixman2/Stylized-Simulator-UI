# Reference screens

Mock-ups in `refs/screens/`, with the real textures (`assets/`, see `assets/CREDITS.md`).
Original layouts, English text. Square color = rarity: WHITE, GREEN, BLUE, PURPLE, YELLOW, RAINBOW.
Stand-in font: FredokaOne in game. `overview.jpg` shows them side by side.

These show the **style**, not layouts to copy. A new screen must differ from all of them (see `SKILL.md`). Only the shop exists in code (`examples/shop_demo.client.luau`).
Progress bars and text inputs have no function in the kit yet.

| Screen | File | Textures |
|---|---|---|
| Shop | `0_shop.png` | Windows/PURPLE, Squares + icon, Wides GREEN/RED (prices), Wides CYAN (gems) |
| Game HUD | `1_hud.png` | Wides CYAN/GREEN (currencies), menu Icons, Squares + icon (boosts, click button), Wides/PURPLE (QUESTS) |
| Pet inventory | `2_pets.png` | Windows/GREEN, Squares + PET, Wides YELLOW/GREEN/RED |
| Rebirth | `3_rebirth.png` | Windows/RED, Squares BLUE/RAINBOW + MONEY, SKIP icon, Wides/RAINBOW |
| Settings | `4_settings.png` | Windows/BLUE, Wides GREEN (ON) / RED (OFF) |
| Daily rewards | `5_daily.png` | Windows/PURPLE, Squares + icons, Wides/GREEN (CLAIM) |
| Codes | `6_codes.png` | Windows/BLUE, LIKE icon, Wides/GREEN (REDEEM) |
| Lucky spin | `7_spin.png` | Windows/PURPLE, WHEELSPIN and DOWN icons, Wides RAINBOW/GREEN |

`studio_widgets.jpg` is a real capture of `examples/widgets_demo.client.luau`.
`studio_index.jpg` is a real capture from Roblox Studio of `examples/index_demo.client.luau` (drawn studs, before the tile).

Each window title has its icon on the left (`StudUI.AssetWindow(..., icon)`).
