-- LocalScript in StarterPlayerScripts. Needs StudUI, StudWidgets and the textures (tools/install_assets.luau).
-- API example only: do not reuse this layout for a new screen (see SKILL.md).
-- Small HUD pieces: counters, tooltip, boost timers, badges, toggles, click popups and toasts.
-- Tested in Roblox Studio on 2026-12-06. Demo data: replace it with your game's data.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudUI = require(ReplicatedStorage:WaitForChild("StudUI"))
local W = require(ReplicatedStorage:WaitForChild("StudWidgets"))
ReplicatedStorage:WaitForChild("StudAssets")

local AUTOPLAY = false -- true: clicks by itself every 0.45 s so you can watch the effects
local C = Vector2.new(0.5, 0.5)
local gui = StudUI.ScreenGui(Players.LocalPlayer:WaitForChild("PlayerGui"), "StudWidgets")
gui.DisplayOrder = 10

local function fmt(n: number): string
	return if n >= 1000 then string.format("%d,%03d", n // 1000, n % 1000) else tostring(n)
end

-- currencies, top left, with a small "+" to buy gems
local cashValue, gemValue = 1250, 48
local top = StudUI.Anchor(gui, Vector2.new(0, 0), Vector2.new(300, 170))
local cash = StudUI.Counter(top, { Asset = "Wides/GREEN", Icon = "MONEY", Text = fmt(cashValue), Size = Vector2.new(196, 80), Position = UDim2.fromOffset(12, 10) })
local gems = StudUI.Counter(top, { Asset = "Wides/CYAN", Icon = "GEMS", Text = fmt(gemValue), Size = Vector2.new(160, 66), Position = UDim2.fromOffset(12, 92) })
local plus = StudUI.AssetButton(top, { Asset = "Icons/PLUS", AnchorPoint = C, Position = UDim2.fromOffset(204, 125), Size = Vector2.new(44, 48) })
W.Tooltip(plus, "BUY GEMS")

-- active boosts, top center
local boosts = StudUI.Anchor(gui, Vector2.new(0.5, 0), Vector2.new(260, 100))
W.Timer(boosts, { Icon = "POTION", Square = "GREEN", Seconds = 90, AnchorPoint = C, Position = UDim2.fromOffset(50, 40) })
W.Timer(boosts, { Icon = "STAR", Square = "YELLOW", Seconds = 45, AnchorPoint = C, Position = UDim2.fromOffset(130, 40) })
W.Timer(boosts, {
	Icon = "SKIP",
	Square = "BLUE",
	Seconds = 12,
	AnchorPoint = C,
	Position = UDim2.fromOffset(210, 40),
	OnEnd = function()
		W.Toast(gui, { Icon = "SKIP", Text = "ENDED", Asset = "Wides/RED" })
	end,
})

-- menu, right edge, with badges and tooltips
local menu = StudUI.Anchor(gui, Vector2.new(1, 0.5), Vector2.new(110, 270))
local badges = {}
for i, item in { { "SHOP", 0 }, { "GIFT", 2 }, { "SETTINGS", 0 } } do
	local button = StudUI.AssetButton(menu, {
		Asset = "Icons/" .. item[1],
		AnchorPoint = C,
		Position = UDim2.fromOffset(50, 45 + (i - 1) * 88),
		Size = Vector2.new(70, 74),
	})
	badges[item[1]] = W.Badge(button, item[2])
	W.Tooltip(button, item[1])
end

-- two quick settings, bottom left
local settings = StudUI.Anchor(gui, Vector2.new(0, 1), Vector2.new(250, 130))
local card = StudUI.Panel(settings, { Size = Vector2.new(226, 112), Position = UDim2.fromOffset(12, 6), Palette = "Dark" })
for i, name in { "MUSIC", "SOUNDS" } do
	local label = StudUI.Label(card, name, 22)
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.fromOffset(12, 30 + (i - 1) * 52)
	label.Size = UDim2.fromOffset(100, 28)
	label.TextXAlignment = Enum.TextXAlignment.Left
	W.Toggle(card, { Value = i == 1, AnchorPoint = C, Position = UDim2.fromOffset(165, 30 + (i - 1) * 52), Size = Vector2.new(96, 40) })
end

-- big click button, bottom right
local tap = StudUI.Anchor(gui, Vector2.new(1, 1), Vector2.new(200, 200))
local clicks = 0
local clicker
local function click()
	clicks += 1
	cashValue += 25 -- in a real game the server decides the reward
	cash.Set(fmt(cashValue))
	W.Popup(gui, clicker, { Icon = "MONEY", Text = "+25" })
	if clicks % 6 == 0 then
		gemValue += 10
		gems.Set(fmt(gemValue))
		W.Toast(gui, { Icon = "GEMS", Text = "+10", Asset = "Wides/CYAN" })
		badges.SHOP(clicks // 6)
	end
end
clicker = StudUI.AssetButton(tap, {
	Asset = "Squares/YELLOW",
	Icon = "CLICKER",
	AnchorPoint = C,
	Position = UDim2.fromOffset(96, 96),
	Size = Vector2.new(140, 150),
	OnClick = click,
})

task.delay(1, function()
	W.Toast(gui, { Icon = "GIFT", Text = "DAILY!", Asset = "Wides/PURPLE" })
end)
if AUTOPLAY then
	task.spawn(function()
		while gui.Parent do
			task.wait(0.45)
			click()
		end
	end)
end
