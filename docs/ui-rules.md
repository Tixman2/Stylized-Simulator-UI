# UI rules

## Style
- Square corners, thin dark outline, three-tone gradient, square studs, white text with a black outline.
- One color per job: red to close or for a featured purchase, green to confirm, one hue per window.
- The main element is larger than its neighbors (center tab 190x76 versus 158x62).

## Layout
- Design resolution 1280x720, one `UIScale` per anchor (`StudUI.Anchor`).
- `ScreenInsets = CoreUISafeInsets`.
- Never share a `UIScale` between screen scaling and animation.
- Disconnect from objects that outlive the interface.

## Performance
- Drawn studs cost 3 instances each: a wide button needs more than 100, a header more than 400.
  For a real game, set `Theme.StudImage` (your own tile) or use the textures.
- Destroy a closed window instead of hiding it: its shine loops stop.

## Before saying "done"
- Play in Studio, no errors in the output.
- Emulator: small phone in landscape, tablet, 1080p. Touch and mouse.
- Every purchase validated on the server.
