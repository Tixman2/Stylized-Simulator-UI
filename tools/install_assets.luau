-- Installe dans ReplicatedStorage.StudAssets les textures du modèle public STUDUI (LFT_Productions) :
-- https://create.roblox.com/store/asset/117492036145545/STUDUI
-- À lancer en mode édition : barre de commande de Studio, ou outil execute_luau du MCP Studio.
-- Le modèle n'est pas ajouté au jeu : ses propriétés sont lues, puis des objets neufs sont créés.
-- Ses scripts ne sont ni copiés ni exécutés. NON TESTÉ.
local MODEL_ID = 117492036145545
local DESIGN = Vector2.new(1280, 720)
local WIDE_NAMES = { "CYAN", "PURPLE", "YELLOW", "RED", "PINK", "WHITE", "RAINBOW", "GREEN" } -- ordre de lecture

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- 1. Source : une copie déjà insérée, sinon téléchargement depuis Roblox
local source, downloaded = nil, nil
for _, place in { workspace, game:GetService("StarterGui"), ReplicatedStorage, game:GetService("ServerStorage") } do
	local found = place:FindFirstChild("Button's", true)
	if found then
		source = found:FindFirstAncestorOfClass("ScreenGui")
		if source then
			break
		end
	end
end
if not source then
	local ok, result = pcall(function()
		return game:GetObjects("rbxassetid://" .. MODEL_ID)
	end)
	assert(ok and result[1], "Téléchargement refusé : insérez STUDUI depuis la Toolbox puis relancez. " .. tostring(result))
	source, downloaded = result[1], result
end

local buttons = source:FindFirstChild("Button's", true)
local frames = source:FindFirstChild("Frames", true)
assert(buttons and frames, "Structure inattendue : le modèle a changé.")

-- 2. Couleurs des halos, par image
local glows = {}
for _, item in source:GetDescendants() do
	local parent = item.Parent
	if item.ClassName == "UIShadow" and (parent:IsA("ImageButton") or parent:IsA("ImageLabel")) then
		glows[parent.Image] = glows[parent.Image] or item.Color
	end
end

-- 3. Dossier de sortie
local old = ReplicatedStorage:FindFirstChild("StudAssets")
if old then
	assert(old:GetAttribute("InstalledByStudUI"), "Un dossier StudAssets qui n'est pas le nôtre existe déjà.")
	old:Destroy()
end
local output = Instance.new("Folder")
output.Name = "StudAssets"
output:SetAttribute("InstalledByStudUI", true)

local counts = {}
local function add(kind, name, original, size)
	local folder = output:FindFirstChild(kind)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = kind
		folder.Parent = output
	end
	local label = Instance.new("ImageLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Image = original.Image
	label.ScaleType = Enum.ScaleType.Fit
	label.Size = UDim2.fromOffset(size.X, size.Y)
	label:SetAttribute("Size", size)
	if glows[original.Image] then
		label:SetAttribute("Glow", glows[original.Image])
	end
	label.Parent = folder
	counts[kind] = (counts[kind] or 0) + 1
	return label
end

local function pixels(object)
	return Vector2.new(math.round(object.Size.X.Scale * DESIGN.X), math.round(object.Size.Y.Scale * DESIGN.Y))
end

-- 4. Boutons
local wides = {}
for _, button in buttons:GetChildren() do
	if button:IsA("ImageButton") then
		local icon = button:FindFirstChild("IconImage")
		if icon then
			local key = string.gsub(string.upper(button.Name), "'", "")
			add("Icons", key, button, pixels(button)):SetAttribute("Burst", icon.Texture)
		elseif button.Name == "ImageLabel" then
			table.insert(wides, button)
		else
			add("Squares", string.upper(button.Name), button, pixels(button))
		end
	end
end
assert(#wides == #WIDE_NAMES, "Nombre de boutons larges inattendu : le modèle a changé.")
table.sort(wides, function(a, b)
	if math.abs(a.Position.Y.Scale - b.Position.Y.Scale) > 0.01 then
		return a.Position.Y.Scale < b.Position.Y.Scale
	end
	return a.Position.X.Scale < b.Position.X.Scale
end)
for index, button in wides do
	add("Wides", WIDE_NAMES[index], button, pixels(button))
end

-- 5. Fenêtres
for _, frame in frames:GetChildren() do
	if frame:IsA("ImageLabel") then
		local width = math.round(frame.Size.X.Scale * DESIGN.X)
		local ratio = frame:FindFirstChildOfClass("UIAspectRatioConstraint")
		local height = if ratio then math.round(width / ratio.AspectRatio) else pixels(frame).Y
		local key = string.gsub(frame.Name, "FRAME$", "")
		add("Windows", key, frame, Vector2.new(width, height))
	end
end

-- 6. Son : son identifiant est lu dans le texte d'un script, sans l'exécuter
pcall(function()
	for _, item in source:GetDescendants() do
		if item:IsA("LocalScript") then
			local id = string.match(item.Source, 's%.SoundId%s*=%s*"(rbxassetid://%d+)"')
			if id then
				output:SetAttribute("Sound", id)
				break
			end
		end
	end
end)

output.Parent = ReplicatedStorage
if downloaded then
	for _, item in downloaded do
		item:Destroy()
	end
end
print(("StudAssets installé : %d icônes, %d carrés, %d larges, %d fenêtres"):format(
	counts.Icons or 0, counts.Squares or 0, counts.Wides or 0, counts.Windows or 0
))
