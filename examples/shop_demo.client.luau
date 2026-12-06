--!strict
-- LocalScript in StarterPlayerScripts. Needs StudUI and the textures (tools/install_assets.luau).
-- API example only: do not reuse this layout for a new screen (see SKILL.md).
-- Shop with tabs. Square color = rarity. Price turns red when the player lacks gems.
-- Gems and prices are examples: the server must decide every purchase.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudUI = require(ReplicatedStorage:WaitForChild("StudUI")) :: any
ReplicatedStorage:WaitForChild("StudAssets")

local GEMS = 1250 -- replace with the value sent by the server
local CENTER = Vector2.new(0.5, 0.5)

type Item = { icon: string, name: string, price: number, rarity: string }
type Tab = { name: string, color: string, items: { Item } }

-- Rarity: WHITE common, GREEN uncommon, BLUE rare, PURPLE epic, YELLOW legendary, RAINBOW mythic.
local TABS: { Tab } = {
	{ name = "BOOSTS", color = "CYAN", items = {
		{ icon = "POTION", name = "x2 GEMS", price = 150, rarity = "GREEN" },
		{ icon = "SKIP", name = "SPEED", price = 250, rarity = "GREEN" },
		{ icon = "CLICKER", name = "AUTO CLICK", price = 400, rarity = "BLUE" },
		{ icon = "STAR", name = "LUCK", price = 600, rarity = "BLUE" },
		{ icon = "MONEY", name = "x2 CASH", price = 900, rarity = "PURPLE" },
		{ icon = "TP", name = "TELEPORT", price = 1200, rarity = "PURPLE" },
		{ icon = "WHEELSPIN", name = "SPIN", price = 1800, rarity = "YELLOW" },
		{ icon = "AURA", name = "SUPER BOOST", price = 3000, rarity = "RAINBOW" },
	} },
	{ name = "PETS", color = "PURPLE", items = {
		{ icon = "PET", name = "PUPPY", price = 100, rarity = "WHITE" },
		{ icon = "PET", name = "KITTEN", price = 150, rarity = "WHITE" },
		{ icon = "PET", name = "FOX", price = 300, rarity = "GREEN" },
		{ icon = "PET", name = "TIGER", price = 450, rarity = "GREEN" },
		{ icon = "PET", name = "WOLF", price = 700, rarity = "BLUE" },
		{ icon = "PET", name = "PANDA", price = 1100, rarity = "PURPLE" },
		{ icon = "PET", name = "DRAGON", price = 2500, rarity = "YELLOW" },
		{ icon = "PET", name = "PHOENIX", price = 6000, rarity = "RAINBOW" },
	} },
	{ name = "AURAS", color = "PINK", items = {
		{ icon = "AURA", name = "SPARK", price = 200, rarity = "WHITE" },
		{ icon = "AURA", name = "EMBER", price = 400, rarity = "GREEN" },
		{ icon = "STAR", name = "STAR", price = 700, rarity = "BLUE" },
		{ icon = "LIKE", name = "HEART", price = 900, rarity = "RED" },
		{ icon = "GEMS", name = "CRYSTAL", price = 1300, rarity = "PURPLE" },
		{ icon = "AURA", name = "INFERNO", price = 2000, rarity = "YELLOW" },
		{ icon = "WHEELSPIN", name = "PRISM", price = 3500, rarity = "RAINBOW" },
		{ icon = "AURA", name = "SUN", price = 8000, rarity = "RAINBOW" },
	} },
	{ name = "VIP", color = "RAINBOW", items = {
		{ icon = "VIP", name = "PASS VIP", price = 5000, rarity = "RAINBOW" },
		{ icon = "GIFT", name = "GIFT", price = 500, rarity = "YELLOW" },
		{ icon = "GEMS", name = "GEM PACK", price = 1000, rarity = "BLUE" },
		{ icon = "MONEY", name = "CASH PACK", price = 800, rarity = "GREEN" },
	} },
}

local gui = StudUI.ScreenGui(Players.LocalPlayer:WaitForChild("PlayerGui"), "ShopHUD")

local function gemIcon(parent: Instance, position: UDim2, side: number)
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.AnchorPoint = CENTER
	image.Position = position
	image.Size = UDim2.fromOffset(side, side)
	image.ScaleType = Enum.ScaleType.Fit
	image.Image = StudUI.IconImage("GEMS")
	image.ZIndex = 4
	image.Parent = parent
end

local function priceTag(parent: Instance, item: Item, position: UDim2)
	local affordable = item.price <= GEMS
	local button = StudUI.AssetButton(parent, {
		Asset = if affordable then "Wides/GREEN" else "Wides/RED",
		AnchorPoint = CENTER,
		Position = position,
		Size = Vector2.new(110, 45),
		OnClick = function()
			print("Purchase requested:", item.name)
		end,
	})
	local face = button:FindFirstChildOfClass("ImageLabel") :: ImageLabel
	gemIcon(face, UDim2.fromScale(0.17, 0.5), 30)
	local label = StudUI.Label(face, tostring(item.price), 26)
	label.Position = UDim2.fromScale(0.6, 0.5)
	label.Size = UDim2.fromScale(0.62, 0.72)
end

local function fill(body: Frame, selected: number)
	local old = body:FindFirstChild("Content")
	if old then
		old:Destroy()
	end
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Size = UDim2.fromScale(1, 1)
	content.Parent = body

	for index, tab in TABS do
		StudUI.AssetButton(content, {
			Asset = "Wides/" .. (if index == selected then tab.color else "WHITE"),
			Text = tab.name,
			TextSize = 30,
			AnchorPoint = CENTER,
			Position = UDim2.fromOffset(84 + (index - 1) * 160, 34),
			Size = Vector2.new(134, 55),
			OnClick = function()
				if index ~= selected then
					fill(body, index)
				end
			end,
		})
	end

	for index, item in TABS[selected].items do
		local x = 84 + (index - 1) % 4 * 160
		local y = (index - 1) // 4 * 158
		StudUI.AssetButton(content, {
			Asset = "Squares/" .. item.rarity,
			Icon = item.icon,
			AnchorPoint = CENTER,
			Position = UDim2.fromOffset(x, 110 + y),
			Size = Vector2.new(78, 78),
		})
		local caption = Instance.new("Frame")
		caption.BackgroundTransparency = 1
		caption.AnchorPoint = CENTER
		caption.Position = UDim2.fromOffset(x, 161 + y)
		caption.Size = UDim2.fromOffset(150, 26)
		caption.Parent = content
		StudUI.Label(caption, item.name, 22)
		priceTag(content, item, UDim2.fromOffset(x, 194 + y))
	end
end

local shop: any = nil
local function toggleShop()
	if shop and shop.Root.Parent then
		shop.Close()
		return
	end
	shop = StudUI.AssetWindow(gui, "SHOP", "PURPLE", Vector2.new(780, 576), "SHOP")
	fill(shop.Body, 1)
end

-- Vertical menu on the left
local menu = StudUI.Anchor(gui, Vector2.new(0, 0.5), Vector2.new(120, 360))
for index, name in { "SHOP", "PET", "REBIRTH", "SETTINGS" } do
	StudUI.AssetButton(menu, {
		Asset = "Icons/" .. name,
		AnchorPoint = CENTER,
		Position = UDim2.fromOffset(60, 45 + (index - 1) * 90),
		Size = Vector2.new(74, 74),
		OnClick = if name == "SHOP" then toggleShop else nil,
	})
end

-- Gems at the top left, with a button to buy more
local wallet = StudUI.Anchor(gui, Vector2.new(0, 0), Vector2.new(290, 84))
local counter = StudUI.AssetButton(wallet, {
	Asset = "Wides/CYAN",
	AnchorPoint = CENTER,
	Position = UDim2.fromOffset(112, 42),
	Size = Vector2.new(180, 74),
})
local counterFace = counter:FindFirstChildOfClass("ImageLabel") :: ImageLabel
gemIcon(counterFace, UDim2.fromScale(0.17, 0.5), 46)
local amount = StudUI.Label(counterFace, tostring(GEMS), 44)
amount.Position = UDim2.fromScale(0.6, 0.5)
amount.Size = UDim2.fromScale(0.64, 0.74)
StudUI.AssetButton(wallet, {
	Asset = "Icons/PLUS",
	AnchorPoint = CENTER,
	Position = UDim2.fromOffset(238, 40),
	Size = Vector2.new(56, 56),
	OnClick = function()
		if not (shop and shop.Root.Parent) then
			toggleShop()
		end
		fill(shop.Body, 4)
	end,
})

toggleShop()
