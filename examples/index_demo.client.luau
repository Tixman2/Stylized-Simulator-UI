-- LocalScript in StarterPlayerScripts. Needs StudUI and the textures (tools/install_assets.luau).
-- API example only: do not reuse this layout for a new screen (see SKILL.md).
-- Pet INDEX screen, tested in Roblox Studio on 2026-12-06. Demo data: replace it with your game's data.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudUI = require(ReplicatedStorage:WaitForChild("StudUI"))
ReplicatedStorage:WaitForChild("StudAssets")

-- StudUI.Theme.StudImage = "rbxassetid://..." -- assets/tiles/studs.png once uploaded (see assets/tiles/README.md)

local C = Vector2.new(0.5, 0.5)
local gui = StudUI.ScreenGui(Players.LocalPlayer:WaitForChild("PlayerGui"), "StudUIIndex")
gui.DisplayOrder = 10

local RARITIES = {
	{ key = "COMMON", wide = "WHITE", square = "WHITE", color = Color3.fromRGB(230, 230, 230) },
	{ key = "UNCOMMON", wide = "GREEN", square = "GREEN", color = Color3.fromRGB(120, 255, 60) },
	{ key = "RARE", wide = "CYAN", square = "BLUE", color = Color3.fromRGB(70, 200, 255) },
	{ key = "EPIC", wide = "PURPLE", square = "PURPLE", color = Color3.fromRGB(220, 90, 255) },
	{ key = "LEGENDARY", wide = "YELLOW", square = "YELLOW", color = Color3.fromRGB(255, 200, 40) },
	{ key = "MYTHIC", wide = "RAINBOW", square = "RAINBOW", color = Color3.fromRGB(255, 120, 220) },
}
local BY_KEY = {}
for _, r in RARITIES do
	BY_KEY[r.key] = r
end

local PETS = {
	{ name = "PUPPY", icon = "PET", rarity = "COMMON", found = true, cash = 1.2 },
	{ name = "LUCKY BUG", icon = "STAR", rarity = "COMMON", found = true, cash = 1.3 },
	{ name = "PIGGY BANK", icon = "MONEY", rarity = "COMMON", found = true, cash = 1.5 },
	{ name = "HEART BUNNY", icon = "LIKE", rarity = "UNCOMMON", found = true, cash = 1.8 },
	{ name = "POTION SLIME", icon = "POTION", rarity = "UNCOMMON", found = true, cash = 2.0 },
	{ name = "GIFT MIMIC", icon = "GIFT", rarity = "UNCOMMON", found = false, cash = 2.2 },
	{ name = "GEM CRAB", icon = "GEMS", rarity = "RARE", found = true, cash = 2.6 },
	{ name = "COSMIC CAT", icon = "STAR", rarity = "RARE", found = true, cash = 3.0 },
	{ name = "TURBO HARE", icon = "SKIP", rarity = "RARE", found = false, cash = 3.2 },
	{ name = "FIRE FOX", icon = "AURA", rarity = "EPIC", found = true, cash = 4.0 },
	{ name = "SPIN OWL", icon = "WHEELSPIN", rarity = "EPIC", found = false, cash = 4.5 },
	{ name = "KING CLICK", icon = "CLICKER", rarity = "LEGENDARY", found = true, cash = 6.0 },
	{ name = "VIP DRAKE", icon = "VIP", rarity = "LEGENDARY", found = false, cash = 7.5 },
	{ name = "PHOENIX", icon = "AURA", rarity = "MYTHIC", found = false, cash = 12 },
	{ name = "STAR TITAN", icon = "STAR", rarity = "MYTHIC", found = false, cash = 15 },
}

-- HUD: currencies at the top left, menu on the right edge
local wallet = StudUI.Anchor(gui, Vector2.new(0, 0), Vector2.new(240, 170))
StudUI.Counter(wallet, { Asset = "Wides/GREEN", Icon = "MONEY", Text = "48,250", Size = Vector2.new(200, 82), Position = UDim2.fromOffset(14, 10) })
StudUI.Counter(wallet, { Asset = "Wides/CYAN", Icon = "GEMS", Text = "320", Size = Vector2.new(170, 70), Position = UDim2.fromOffset(14, 92) })

local toggleIndex -- set below
local menu = StudUI.Anchor(gui, Vector2.new(1, 0.5), Vector2.new(126, 340))
for i, name in { "PET", "SHOP", "GIFT", "SETTINGS" } do
	StudUI.AssetButton(menu, {
		Asset = "Icons/" .. name,
		AnchorPoint = C,
		Position = UDim2.fromOffset(52, 45 + (i - 1) * 84),
		Size = Vector2.new(76, 80),
		OnClick = if name == "PET" then function()
			toggleIndex()
		end else nil,
	})
end

local window
local function build()
	window = StudUI.AssetWindow(gui, "INDEX", "GREEN", Vector2.new(840, 620), "PET")
	local body = window.Body
	local BW = 699 -- body width in design px (0.832 of the window)

	local tabs = {}
	local selected = "ALL"
	local refresh

	-- left: rarity tabs (click again to show all) and collection bar
	for i, r in RARITIES do
		tabs[r.key] = StudUI.AssetButton(body, {
			Asset = "Wides/" .. r.wide,
			Text = r.key,
			TextSize = 20,
			AnchorPoint = C,
			Position = UDim2.fromOffset(74, 30 + (i - 1) * 56),
			Size = Vector2.new(128, 52),
			OnClick = function()
				selected = if selected == r.key then "ALL" else r.key
				refresh()
			end,
		})
	end
	local found = 0
	for _, p in PETS do
		if p.found then
			found += 1
		end
	end
	StudUI.Bar(body, {
		Palette = "Green",
		Size = Vector2.new(132, 30),
		AnchorPoint = C,
		Position = UDim2.fromOffset(74, 372),
		Value = found / #PETS,
		Text = found .. " / " .. #PETS,
	})
	local caption = StudUI.Label(body, "FOUND", 16)
	caption.AnchorPoint = C
	caption.Position = UDim2.fromOffset(74, 345)
	caption.Size = UDim2.fromOffset(120, 20)

	-- center: scrolling grid of cards
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Grid"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.fromOffset(150, 8)
	scroll.Size = UDim2.fromOffset(BW - 158, 290)
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = Color3.new(1, 1, 1)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.ZIndex = 3
	scroll.Parent = body
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.fromOffset(98, 112)
	layout.CellPadding = UDim2.fromOffset(8, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingLeft = UDim.new(0, 4)
	pad.Parent = scroll

	-- bottom: selected pet
	local strip = StudUI.Panel(body, { Size = Vector2.new(BW - 158, 104), Position = UDim2.fromOffset(150, 306), Palette = "Purple" })
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	holder.ZIndex = 3
	holder.Parent = strip

	local function showPet(p)
		holder:ClearAllChildren()
		local r = BY_KEY[p.rarity]
		StudUI.Static(holder, { Asset = "Squares/" .. r.square, Icon = p.icon, Size = Vector2.new(82, 82), AnchorPoint = C, Position = UDim2.fromOffset(54, 52) })
		local title = StudUI.Label(holder, p.name, 34)
		title.AnchorPoint = Vector2.new(0, 0.5)
		title.Position = UDim2.fromOffset(104, 34)
		title.Size = UDim2.fromOffset(180, 40)
		title.TextXAlignment = Enum.TextXAlignment.Left
		local rarity = StudUI.Label(holder, p.rarity, 20)
		rarity.AnchorPoint = Vector2.new(0, 0.5)
		rarity.Position = UDim2.fromOffset(104, 70)
		rarity.Size = UDim2.fromOffset(200, 24)
		rarity.TextXAlignment = Enum.TextXAlignment.Left
		rarity.TextColor3 = r.color
		StudUI.Static(holder, {
			Asset = "Wides/YELLOW",
			Text = "x" .. p.cash .. " CASH",
			TextSize = 22,
			Size = Vector2.new(112, 46),
			AnchorPoint = C,
			Position = UDim2.fromOffset(346, 52),
		})
		StudUI.AssetButton(holder, {
			Asset = "Wides/GREEN",
			Text = "EQUIP",
			AnchorPoint = C,
			Position = UDim2.fromOffset(470, 52),
			Size = Vector2.new(116, 54),
			OnClick = function()
				print("Equip requested:", p.name) -- the server must validate it
			end,
		})
	end

	local function card(p, order)
		local cell = Instance.new("Frame")
		cell.BackgroundTransparency = 1
		cell.LayoutOrder = order
		cell.Parent = scroll
		local face = StudUI.Panel(cell, { Size = Vector2.new(98, 112), Palette = "Dark" })
		local r = BY_KEY[p.rarity]
		local name = StudUI.Label(face, if p.found then p.name else "???", 14)
		name.AnchorPoint = C
		name.Position = UDim2.fromOffset(49, 96)
		name.Size = UDim2.fromOffset(92, 18)
		if p.found then
			StudUI.AssetButton(face, {
				Asset = "Squares/" .. r.square,
				Icon = p.icon,
				AnchorPoint = C,
				Position = UDim2.fromOffset(49, 46),
				Size = Vector2.new(70, 70),
				OnClick = function()
					showPet(p)
				end,
			})
		else
			local lock = StudUI.Static(face, { Asset = "Squares/WHITE", Size = Vector2.new(70, 70), AnchorPoint = C, Position = UDim2.fromOffset(49, 46) })
			lock.ImageTransparency = 0.55
			lock.ImageColor3 = Color3.fromRGB(90, 90, 110)
			StudUI.Label(lock, "?", 44).ZIndex = 4
			name.TextColor3 = Color3.fromRGB(150, 150, 170)
		end
	end

	refresh = function()
		for _, child in scroll:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		local order = 0
		for _, p in PETS do
			if selected == "ALL" or p.rarity == selected then
				order += 1
				card(p, order)
			end
		end
		for key, tab in tabs do
			local face = tab:FindFirstChildOfClass("ImageLabel")
			if face then
				face.ImageTransparency = if selected == "ALL" or selected == key then 0 else 0.45
			end
		end
	end

	refresh()
	showPet(PETS[12])
end

toggleIndex = function()
	if window and window.Root.Parent then
		window.Close()
	else
		build()
	end
end

build()
