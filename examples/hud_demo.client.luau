--!strict
-- LocalScript in StarterPlayerScripts. StudUI: ModuleScript in ReplicatedStorage.
-- API example only: do not reuse this layout for a new screen (see SKILL.md).
-- Buttons drawn in code, no textures needed. Layout close to the reference video (HUD + settings window).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudUI = require(ReplicatedStorage:WaitForChild("StudUI")) :: any

local gui = StudUI.ScreenGui(Players.LocalPlayer:WaitForChild("PlayerGui"), "StudHUD")

-- Top bar
local top = StudUI.Anchor(gui, Vector2.new(0.5, 0), Vector2.new(540, 90))
local function tab(text: string, x: number, y: number, size: Vector2, palette: string)
	StudUI.Button(top, {
		Text = text,
		Palette = palette,
		Size = size,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x, y),
	})
end
tab("HOME", 81, 43, Vector2.new(158, 62), "Green")
tab("SHOP", 269, 48, Vector2.new(190, 76), "Red")
tab("CENTRE", 459, 43, Vector2.new(157, 62), "Yellow")

local window: any = nil
local function toggleSettings()
	if window and window.Root.Parent then
		window.Close()
		window = nil
		return
	end
	window = StudUI.Window(gui, "SETTINGS", "Purple")
	local names = { "MUSIC", "LIGHTING", "VFX", "PROMPTS", "SOUNDS", "CREDITS" }
	for index, name in names do
		local column = (index - 1) % 2
		local row = (index - 1) // 2
		StudUI.Button(window.Body, {
			Text = name,
			Palette = "Purple",
			Size = Vector2.new(192, 76),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(133 + column * 254, 60 + row * 94),
			TextSize = 46,
		})
	end
end

-- Left column: 2x3 grid + counter
local left = StudUI.Anchor(gui, Vector2.new(0, 0.5), Vector2.new(220, 320))
local grid = { "Cyan", "Cyan", "Lime", "Red", "Orange", "Rainbow" }
local glyphs = { "◎", "▲", "➤", "▣", "#", "★" }
for index, palette in grid do
	StudUI.Button(left, {
		Text = glyphs[index], -- or Icon = "rbxassetid://..." (your images)
		Palette = palette,
		Size = Vector2.new(64, 64),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(48 + (index - 1) % 2 * 73, 32 + (index - 1) // 2 * 81),
	})
end
StudUI.Button(left, { Text = "$ 1000", Palette = "Aqua", Size = Vector2.new(188, 72), Position = UDim2.fromOffset(15, 244) })

-- Right column
local right = StudUI.Anchor(gui, Vector2.new(1, 0.5), Vector2.new(100, 240))
for index, palette in { "Rainbow", "Purple", "Orange" } do
	StudUI.Button(right, {
		Text = ({ "●", "⚙", "★" })[index],
		Palette = palette,
		Size = Vector2.new(64, 64),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(52, 32 + (index - 1) * 81),
		OnClick = if palette == "Purple" then toggleSettings else nil,
	})
end

toggleSettings()
