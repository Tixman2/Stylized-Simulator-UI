--!strict
-- LocalScript in StarterPlayerScripts. Needs StudUI and the textures (tools/install_assets.luau).
-- API example only: do not reuse this layout for a new screen (see SKILL.md).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudUI = require(ReplicatedStorage:WaitForChild("StudUI")) :: any
ReplicatedStorage:WaitForChild("StudAssets")

local gui = StudUI.ScreenGui(Players.LocalPlayer:WaitForChild("PlayerGui"), "StudAssetsHUD")

local top = StudUI.Anchor(gui, Vector2.new(0.5, 0), Vector2.new(560, 100))
for index, tab in { { "HOME", "Wides/GREEN" }, { "SHOP", "Wides/RED" }, { "CENTRE", "Wides/YELLOW" } } do
	StudUI.AssetButton(top, {
		Asset = tab[2],
		Text = tab[1],
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(90 + (index - 1) * 190, 50),
		Size = Vector2.new(180, 84),
	})
end

local window: any = nil
local function settings()
	if window and window.Root.Parent then
		window.Close()
		return
	end
	window = StudUI.AssetWindow(gui, "SETTINGS", "PURPLE")
	for index, name in { "MUSIC", "LIGHTING", "VFX", "PROMPTS", "SOUNDS", "CREDITS" } do
		StudUI.AssetButton(window.Body, {
			Asset = "Wides/PURPLE",
			Text = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.27 + (index - 1) % 2 * 0.46, 0.18 + (index - 1) // 2 * 0.32),
			Size = Vector2.new(190, 80),
		})
	end
end

local left = StudUI.Anchor(gui, Vector2.new(0, 0.5), Vector2.new(170, 250))
for index, name in { "SHOP", "PET", "REBIRTH", "GIFT", "CODES", "SETTINGS" } do
	StudUI.AssetButton(left, {
		Asset = "Icons/" .. name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(48 + (index - 1) % 2 * 76, 42 + (index - 1) // 2 * 82),
		OnClick = if name == "SETTINGS" then settings else nil,
	})
end
