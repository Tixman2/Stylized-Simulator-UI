# Stud tiles

Seamless overlays (grey on transparent) laid over a colored gradient by `StudUI.Panel`, `StudUI.Bar`
and drawn buttons. Provided by the repository owner.

| File | Size | Studs per tile | Use |
|---|---|---|---|
| `studs.png` | 894 px | 4 x 4 | **Default.** L-shaped raised studs, closest to the pack |
| `studs_alternate.png` | 230 px | 4 x 4 | Alternating studs, busier |
| `lattice.png` | 230 px | - | Not seamless and too busy once colored: avoid on panels and bars |

## Use in Roblox
1. Upload `studs.png` once (Studio: Window > Asset Manager > Import), then copy its asset id.
2. Before building the UI:
```lua
StudUI.Theme.StudImage = "rbxassetid://YOUR_ID"
StudUI.Theme.StudsPerTile = 4
StudUI.Theme.StudPitch = 22 -- size of one stud in design px
```
Without `StudImage`, the kit draws each stud with 3 instances (thousands per screen).

Rule: one tile per surface. Never stack two tiles.
