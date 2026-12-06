# LFT_Productions scripts

Original LocalScripts of the STUDUI pack, published with the author's permission (see `assets/CREDITS.md`).
Unchanged, except that they are stored as files. `src/StudUI.luau` rewrites the same effects in one module.

| File | Parent in the pack | Effect |
|---|---|---|
| `JellyIconButton.client.luau` | the 24 icon buttons | jelly spring, burst of icons, gleam, sound. Set `BurstImageId` for each button |
| `CleanShine.client.luau` | the 8 wide buttons | random diagonal shine |
| `squares/Blue.client.luau` | blank BLUE square | wide squash |
| `squares/Green.client.luau` | blank GREEN square | tall stretch |
| `squares/Yellow.client.luau` | blank YELLOW square | quick double pop |
| `squares/Purple.client.luau` | blank PURPLE square | slow shrink and swell |
| `squares/Rainbow.client.luau` | blank RAINBOW square | swell and rainbow flash |
| `squares/Red.client.luau` | blank RED square | hard squash |
| `squares/White.client.luau` | blank WHITE square | soft pop and fade flash |

Each script runs from inside its `ImageButton` (`script.Parent`).
