--!strict
-- LocalScript dans StarterPlayerScripts. Nécessite StudUI et les textures (tools/install_assets.luau).
-- Disposition : menu en bas, monnaie en haut à droite, boutique en grille 3x2.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudUI = require(ReplicatedStorage:WaitForChild("StudUI")) :: any
ReplicatedStorage:WaitForChild("StudAssets")

local gui = StudUI.ScreenGui(Players.LocalPlayer:WaitForChild("PlayerGui"), "ShopHUD")
local center = Vector2.new(0.5, 0.5)

local ITEMS = {
	{ icon = "POTION", price = 100 },
	{ icon = "PET", price = 250 },
	{ icon = "STAR", price = 400 },
	{ icon = "AURA", price = 600 },
	{ icon = "VIP", price = 900 },
	{ icon = "GIFT", price = 1200 },
}

local shop: any = nil
local function toggleShop()
	if shop and shop.Root.Parent then
		shop.Close()
		return
	end
	shop = StudUI.AssetWindow(gui, "BOUTIQUE", "RED", Vector2.new(620, 458))
	for index, item in ITEMS do
		local x = 0.18 + (index - 1) % 3 * 0.32
		local row = (index - 1) // 3
		StudUI.AssetButton(shop.Body, {
			Asset = "Icons/" .. item.icon,
			AnchorPoint = center,
			Position = UDim2.fromScale(x, 0.19 + row * 0.47),
			Size = Vector2.new(72, 72),
		})
		StudUI.AssetButton(shop.Body, {
			Asset = "Wides/GREEN",
			Text = tostring(item.price),
			AnchorPoint = center,
			Position = UDim2.fromScale(x, 0.42 + row * 0.47),
			Size = Vector2.new(124, 51),
			OnClick = function()
				-- L'achat et le prix doivent être décidés par le serveur.
				print("Achat demandé :", item.icon)
			end,
		})
	end
end

local bottom = StudUI.Anchor(gui, Vector2.new(0.5, 1), Vector2.new(380, 105))
for index, name in { "SHOP", "PET", "REBIRTH", "SETTINGS" } do
	StudUI.AssetButton(bottom, {
		Asset = "Icons/" .. name,
		AnchorPoint = center,
		Position = UDim2.fromOffset(55 + (index - 1) * 90, 50),
		OnClick = if name == "SHOP" then toggleShop else nil,
	})
end

local money = StudUI.Anchor(gui, Vector2.new(1, 0), Vector2.new(270, 90))
StudUI.AssetButton(money, {
	Asset = "Icons/GEMS",
	AnchorPoint = center,
	Position = UDim2.fromOffset(45, 45),
	Size = Vector2.new(62, 62),
})
StudUI.AssetButton(money, {
	Asset = "Wides/CYAN",
	Text = "1 250",
	AnchorPoint = center,
	Position = UDim2.fromOffset(172, 45),
	Size = Vector2.new(170, 70),
})

toggleShop()
