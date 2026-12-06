--!strict
-- StudUI : interface "stud" de simulateur pour Roblox. Client uniquement.
-- Valeurs tirées d'une vidéo (docs/analyse-video.md) et du modèle de référence (docs/analyse-modele.md).
-- Aucun asset tiers dans ce fichier. Les textures optionnelles sont installées par tools/install_assets.luau.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local StudUI = {}

local function rgb(hex: string): Color3
	return Color3.fromHex(hex)
end

StudUI.Theme = {
	Outline = rgb("0A0814"),
	OutlineThickness = 2,
	TextStroke = 5,
	Font = Enum.Font.FredokaOne,
	Design = Vector2.new(1280, 720),
	StudPitch = 17,
	StudSize = 9,
	StudImage = "", -- "rbxassetid://..." : tuile dont vous avez les droits (bien moins d'instances)
	Stripes = true,
	ShineMinTime = 0.85,
	ShineMaxTime = 1.3,
	ShineMinWait = 1.5,
	ShineMaxWait = 3.5,
	HoverScale = 1.06,
	HeldScale = Vector2.new(1.12, 0.82), -- écrasement tant que le bouton est enfoncé
	Stiffness = 300,
	Damping = 20,
	ExitDamping = 36, -- retour sans rebond quand la souris sort
	Glow = true,
	SoundId = "", -- sinon : son relevé par l'installateur, s'il y en a un
	-- Profil "Pop" (carrés vierges) : gonflement puis flash arc-en-ciel
	Pop = {
		HoverScale = 1.07,
		HeldScale = Vector2.new(1.08, 0.88),
		Stiffness = 260,
		Damping = 22,
		ExitDamping = 36,
		ClickScale = Vector2.new(1.18, 1.18),
		ClickSpeed = Vector2.new(-1.8, -1.8),
		Flash = 0.65,
	},
}

-- Haut, milieu, bas de chaque dégradé.
StudUI.Palettes = {
	Cyan = { "29FAF6", "16C4F7", "1488EC" },
	Aqua = { "1DBEF0", "17F1E6", "1DFFCA" },
	Lime = { "C7FF21", "BFFF11", "CAFF18" },
	Green = { "3EFF14", "81FF0F", "ACFF12" },
	Purple = { "D400ED", "AD00F1", "7900E9" },
	Orange = { "F8F320", "F5B40F", "E76410" },
	Yellow = { "FAFF1A", "F8E711", "F4B812" },
	Red = { "DA0010", "A70005", "5E0006" },
	Pink = { "E1001F", "E6006A", "E30099" },
	White = { "F3F3F3", "B9B9B9", "676968" },
	Rainbow = { "E34BDA", "E3FF1F", "48FFC4" },
} :: { [string]: { string } }

-- Couleur du halo de chaque palette.
StudUI.Glows = {
	Cyan = "55AAFF", Aqua = "55AAFF", Lime = "55FF00", Green = "55FF00", Purple = "FF00FF",
	Orange = "FFAA00", Yellow = "FF5500", Red = "FF0000", Pink = "FF55FF", White = "FFFFFF", Rainbow = "FF55FF",
} :: { [string]: string }

local function make(className: string, props: { [string]: any }, parent: Instance?): any
	local object = Instance.new(className) :: any
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function outline(parent: GuiObject)
	make("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Miter,
		Color = StudUI.Theme.Outline,
		Thickness = StudUI.Theme.OutlineThickness,
	}, parent)
end

function StudUI.ScreenGui(parent: Instance, name: string): ScreenGui
	return make("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	}, parent)
end

-- Conteneur plein écran en 1280x720, mis à l'échelle et ancré. anchor : (0,0.5) = bord gauche, etc.
function StudUI.Anchor(gui: ScreenGui, anchor: Vector2, size: Vector2): Frame
	local root: Frame = make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = anchor,
		Position = UDim2.fromScale(anchor.X, anchor.Y),
		Size = UDim2.fromOffset(size.X, size.Y),
	}, gui)
	StudUI.BindScale(root)
	return root
end

function StudUI.BindScale(root: GuiObject)
	local camera = workspace.CurrentCamera
	local scale: UIScale = make("UIScale", { Name = "ScreenScale" }, root)
	local function update()
		local view = camera.ViewportSize
		local design = StudUI.Theme.Design
		scale.Scale = math.clamp(math.min(view.X / design.X, view.Y / design.Y), 0.55, 2)
	end
	local connection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
	root.Destroying:Connect(function()
		connection:Disconnect()
	end)
	update()
end

-- Studs carrés en relief : creux sombre + arête claire, orientation alternée.
local function studs(face: Frame, size: Vector2)
	local theme = StudUI.Theme
	if theme.StudImage ~= "" then
		make("ImageLabel", {
			Name = "Studs",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Image = theme.StudImage,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(theme.StudPitch * 2, theme.StudPitch * 2),
		}, face)
		return
	end
	local layer = make("Frame", { Name = "Studs", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, face)
	local columns = math.floor(size.X / theme.StudPitch)
	local rows = math.floor(size.Y / theme.StudPitch)
	local startX = -columns * theme.StudPitch / 2
	local startY = -rows * theme.StudPitch / 2
	for column = 0, columns - 1 do
		for row = 0, rows - 1 do
			local stud = make("Frame", {
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.92,
				BorderSizePixel = 0,
				Position = UDim2.new(
					0.5,
					math.floor(startX + column * theme.StudPitch + (theme.StudPitch - theme.StudSize) / 2),
					0.5,
					math.floor(startY + row * theme.StudPitch + (theme.StudPitch - theme.StudSize) / 2)
				),
				Size = UDim2.fromOffset(theme.StudSize, theme.StudSize),
			}, layer)
			local edge = make("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				LineJoinMode = Enum.LineJoinMode.Miter,
				Color = Color3.new(1, 1, 1),
				Thickness = 1,
			}, stud)
			make("UIGradient", {
				Rotation = if (column + row) % 2 == 0 then 135 else -45,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.35),
					NumberSequenceKeypoint.new(0.5, 0.85),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, edge)
		end
	end
end

local function overlay(face: GuiObject, name: string, rotation: number, points: { { number } }): UIGradient
	local frame = make("Frame", {
		Name = name,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	}, face)
	local keys = {}
	for _, point in points do
		table.insert(keys, NumberSequenceKeypoint.new(point[1], point[2]))
	end
	return make("UIGradient", { Rotation = rotation, Transparency = NumberSequence.new(keys) }, frame)
end

-- Reflet diagonal de gauche à droite ; angle, durée et pause tirés au hasard.
local function shine(face: GuiObject, inset: number?)
	local gradient = overlay(face, "Shine", 22, {
		{ 0, 1 }, { 0.34, 1 }, { 0.5, 0.38 }, { 0.66, 1 }, { 1, 1 },
	})
	gradient.Offset = Vector2.new(-1.5, 0)
	local random = Random.new()
	local frame = gradient.Parent :: Frame
	if inset then
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.5)
		frame.Size = UDim2.new(1, -inset, 1, -inset)
		make("UICorner", { CornerRadius = UDim.new(0, inset) }, frame)
	end
	task.spawn(function()
		local theme = StudUI.Theme
		task.wait(random:NextNumber(0.05, 0.9))
		while frame.Parent do
			gradient.Rotation = random:NextNumber(18, 28)
			gradient.Offset = Vector2.new(-1.5, 0)
			local time = random:NextNumber(theme.ShineMinTime, theme.ShineMaxTime)
			TweenService:Create(
				gradient,
				TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ Offset = Vector2.new(1.5, 0) }
			):Play()
			task.wait(time + random:NextNumber(theme.ShineMinWait, theme.ShineMaxWait))
		end
	end)
end

-- Lueur en boucle sur une image : copie translucide balayée en 1 s, puis 2 s de pause.
local function gleam(face: ImageLabel)
	local copy: ImageLabel = make("ImageLabel", {
		Name = "Gleam",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Image = face.Image,
		ScaleType = face.ScaleType,
		ImageTransparency = 0.72,
		ZIndex = 2,
	}, face)
	local gradient = make("UIGradient", {
		Rotation = 20,
		Offset = Vector2.new(-1.5, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.43, 1),
			NumberSequenceKeypoint.new(0.5, 0.1),
			NumberSequenceKeypoint.new(0.57, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, copy)
	local tween = TweenService:Create(
		gradient,
		TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 2),
		{ Offset = Vector2.new(1.5, 0) }
	)
	tween:Play()
	copy.Destroying:Connect(function()
		tween:Cancel()
	end)
end

local lastSound = 0
local function playSound(pitch: number, volume: number)
	if os.clock() - lastSound < 0.06 then
		return
	end
	lastSound = os.clock()
	local id = StudUI.Theme.SoundId
	if id == "" then
		local assets = ReplicatedStorage:FindFirstChild("StudAssets")
		local found = assets and assets:GetAttribute("Sound")
		if type(found) ~= "string" then
			return
		end
		id = found
	end
	local sound: Sound = make("Sound", { SoundId = id, PlaybackSpeed = pitch, Volume = volume }, SoundService)
	sound:Play()
	task.delay(2, function()
		sound:Destroy()
	end)
end

-- Halo diffus. UIShadow est récent : le pcall évite une erreur s'il n'est pas disponible.
function StudUI.Glow(target: GuiObject, color: Color3, transparency: number)
	pcall(function()
		make("UIShadow", {
			Color = color,
			Transparency = transparency,
			BlurRadius = UDim.new(0, 20),
			ZIndex = -1,
		}, target)
	end)
end

-- Habille un objet : contour fin, dégradé trois tons, rayures, studs, reflet.
function StudUI.Surface(root: GuiObject, size: Vector2, paletteName: string, animated: boolean): Frame
	local colors = StudUI.Palettes[paletteName]
	assert(colors, "StudUI: palette inconnue " .. paletteName)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	local face: Frame = make("Frame", {
		Name = "Face",
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true,
	}, root)
	outline(face)
	if StudUI.Theme.Glow then
		StudUI.Glow(face, rgb(StudUI.Glows[paletteName] or "FFFFFF"), 0.5)
	end
	make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(colors[1])),
			ColorSequenceKeypoint.new(0.5, rgb(colors[2])),
			ColorSequenceKeypoint.new(1, rgb(colors[3])),
		}),
	}, face)
	if StudUI.Theme.Stripes then
		overlay(face, "Stripes", 35, {
			{ 0, 1 }, { 0.2, 1 }, { 0.201, 0.86 }, { 0.32, 0.86 }, { 0.321, 1 },
			{ 0.55, 1 }, { 0.551, 0.86 }, { 0.67, 0.86 }, { 0.671, 1 }, { 1, 1 },
		})
	end
	studs(face, size)
	if animated then
		shine(face)
	end
	return face
end

-- Texte blanc à contour noir épais, ajusté à la place disponible.
function StudUI.Label(parent: Instance, text: string, maxSize: number): TextLabel
	local label: TextLabel = make("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.866, 0.76),
		Font = StudUI.Theme.Font,
		Text = text,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		ZIndex = 3,
	}, parent)
	make("UITextSizeConstraint", { MaxTextSize = maxSize }, label)
	make("UIStroke", { Color = StudUI.Theme.Outline, Thickness = StudUI.Theme.TextStroke }, label)
	return label
end

-- Éclat au clic : 9 copies de l'icône projetées autour du bouton, qui tournent puis s'effacent.
function StudUI.Burst(origin: GuiObject, image: string, size: number)
	local random = Random.new()
	for index = 1, 9 do
		local angle = index / 9 * math.pi * 2 + random:NextNumber(-0.2, 0.2)
		local distance = size * random:NextNumber(0.65, 1.3)
		local side = math.clamp(size * 0.28, 14, 32) * random:NextNumber(0.7, 1.2)
		local life = random:NextNumber(0.45, 0.65)
		local particle: ImageLabel = make("ImageLabel", {
			BackgroundTransparency = 1,
			Image = image,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(side, side),
			Rotation = random:NextNumber(-25, 25),
			ZIndex = 10,
		}, origin)
		TweenService:Create(particle, TweenInfo.new(life, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, math.cos(angle) * distance, 0.5, math.sin(angle) * distance),
			Rotation = particle.Rotation + random:NextNumber(-100, 100),
		}):Play()
		task.delay(life / 2, function()
			if particle.Parent then
				TweenService:Create(particle, TweenInfo.new(life / 2), {
					ImageTransparency = 1,
					Size = UDim2.fromOffset(side * 0.35, side * 0.35),
				}):Play()
			end
		end)
		task.delay(life + 0.1, function()
			particle:Destroy()
		end)
	end
end

-- Ressort "gelée" sur la face : la zone cliquable ne bouge pas. Ne tourne que pendant le mouvement.
local function jelly(button: GuiButton, face: GuiObject, pop: boolean?)
	local theme: any = if pop then StudUI.Theme.Pop else StudUI.Theme
	local clickScale: Vector2 = if pop then theme.ClickScale else Vector2.new(1.16, 0.78)
	local clickSpeed: Vector2 = if pop then theme.ClickSpeed else Vector2.new(-3.8, 5.8)
	local tint = if face:IsA("ImageLabel") then "ImageColor3" else "BackgroundColor3"
	local flashUntil = 0
	local scale, speed = Vector2.one, Vector2.zero
	local hovered, held = false, false
	local connection: RBXScriptConnection? = nil

	local function stop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end

	local function step(delta: number)
		local rest = if hovered then theme.HoverScale else 1
		local target = if held then theme.HeldScale else Vector2.new(rest, rest)
		local damping = if hovered or held then theme.Damping else theme.ExitDamping
		local remaining = math.min(delta, 0.1)
		while remaining > 0 do
			local h = math.min(remaining, 1 / 120)
			speed += ((target - scale) * theme.Stiffness - speed * damping) * h
			scale += speed * h
			remaining -= h
		end
		local flashing = os.clock() < flashUntil
		if pop then
			(face :: any)[tint] = if flashing then Color3.fromHSV((os.clock() * 2) % 1, 0.32, 1) else Color3.new(1, 1, 1)
		end
		if not flashing and (scale - target).Magnitude < 0.001 and speed.Magnitude < 0.01 then
			scale, speed = target, Vector2.zero
			stop()
		end
		face.Size = UDim2.fromScale(scale.X, scale.Y)
	end

	local function wake()
		if not connection and button.Parent then
			connection = RunService.RenderStepped:Connect(step)
		end
	end

	local function isPress(input: InputObject): boolean
		local kind = input.UserInputType
		return kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch
	end

	button.MouseEnter:Connect(function()
		hovered = true
		playSound(1.2, 0.08)
		wake()
	end)
	button.MouseLeave:Connect(function()
		hovered, held = false, false
		wake()
	end)
	button.InputBegan:Connect(function(input)
		if isPress(input) then
			held = true
			wake()
		end
	end)
	local released = UserInputService.InputEnded:Connect(function(input)
		if held and isPress(input) then
			held = false
			if input.UserInputType == Enum.UserInputType.Touch then
				hovered = false
			end
			wake()
		end
	end)
	button.Activated:Connect(function()
		held = false
		scale, speed = clickScale, clickSpeed
		if pop then
			flashUntil = os.clock() + theme.Flash
		end
		playSound(Random.new():NextNumber(0.98, 1.02), 0.28)
		wake()
	end)
	button.Destroying:Connect(function()
		released:Disconnect()
		stop()
	end)
end

export type ButtonOptions = {
	Text: string?,
	Icon: string?, -- asset dont vous avez les droits
	Size: Vector2,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	Palette: string,
	TextSize: number?,
	Effect: string?, -- "Jelly" (défaut) ou "Pop"
	OnClick: (() -> ())?,
}

function StudUI.Button(parent: Instance, options: ButtonOptions): TextButton
	local size = options.Size
	local button: TextButton = make("TextButton", {
		Name = options.Text or "Button",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = options.AnchorPoint or Vector2.zero,
		Position = options.Position or UDim2.new(),
		Size = UDim2.fromOffset(size.X, size.Y),
	})
	local face = StudUI.Surface(button, size, options.Palette, true)
	local icon = options.Icon
	if icon then
		make("ImageLabel", {
			Name = "Icon",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8),
			ScaleType = Enum.ScaleType.Fit,
			Image = icon,
			ZIndex = 3,
		}, face)
	end
	if options.Text then
		StudUI.Label(face, options.Text, options.TextSize or math.floor(size.Y * 0.65))
	end
	jelly(button, face, options.Effect == "Pop")
	button.Activated:Connect(function()
		if icon then
			StudUI.Burst(button, icon, math.min(size.X, size.Y))
		end
		if options.OnClick then
			options.OnClick()
		end
	end)
	button.Parent = parent
	return button
end

-- Textures installées par tools/install_assets.luau. path : "Icons/SHOP", "Squares/RED", "Wides/GREEN", "Windows/PURPLE".
function StudUI.Asset(path: string): ImageLabel
	local current: Instance? = ReplicatedStorage:FindFirstChild("StudAssets")
	assert(current, "StudUI: textures absentes, lancez tools/install_assets.luau dans Studio")
	for _, name in string.split(path, "/") do
		current = (current :: Instance):FindFirstChild(name)
		assert(current, "StudUI: texture inconnue " .. path)
	end
	return current :: ImageLabel
end

-- Image seule d'une icône (sans fond), pour la poser sur un carré ou dans un texte.
function StudUI.IconImage(name: string): string
	local image = StudUI.Asset("Icons/" .. name):GetAttribute("Burst")
	assert(type(image) == "string", "StudUI: pas d'image seule pour " .. name)
	return image
end

export type AssetOptions = {
	Asset: string,
	Icon: string?, -- nom d'icône posée sur la texture, ex. "PET" sur "Squares/PURPLE"
	Text: string?,
	Size: Vector2?,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	TextSize: number?,
	OnClick: (() -> ())?,
}

-- Icons : lueur, ressort, éclat. Squares : lueur et profil Pop. Wides : reflet et ressort.
function StudUI.AssetButton(parent: Instance, options: AssetOptions): TextButton
	local template = StudUI.Asset(options.Asset)
	local kind = string.split(options.Asset, "/")[1]
	local size: Vector2 = options.Size or template:GetAttribute("Size")
	local button: TextButton = make("TextButton", {
		Name = options.Asset,
		Text = "",
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		AnchorPoint = options.AnchorPoint or Vector2.zero,
		Position = options.Position or UDim2.new(),
		Size = UDim2.fromOffset(size.X, size.Y),
	})
	local face = template:Clone()
	face.AnchorPoint = Vector2.new(0.5, 0.5)
	face.Position = UDim2.fromScale(0.5, 0.5)
	face.Size = UDim2.fromScale(1, 1)
	face.Parent = button
	local glow = template:GetAttribute("Glow")
	if StudUI.Theme.Glow and typeof(glow) == "Color3" then
		StudUI.Glow(face, glow, 0.5)
	end
	if kind == "Wides" then
		shine(face, 8)
	else
		gleam(face)
	end
	local iconImage = if options.Icon then StudUI.IconImage(options.Icon) else nil
	if iconImage then
		make("ImageLabel", {
			Name = "Icon",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.78, 0.78),
			ScaleType = Enum.ScaleType.Fit,
			Image = iconImage,
			ZIndex = 3,
		}, face)
	end
	if options.Text then
		StudUI.Label(face, options.Text, options.TextSize or math.floor(size.Y * 0.65))
	end
	jelly(button, face, kind == "Squares" and not iconImage)
	local burst = iconImage or template:GetAttribute("Burst")
	button.Activated:Connect(function()
		if type(burst) == "string" then
			StudUI.Burst(button, burst, math.min(size.X, size.Y))
		end
		if options.OnClick then
			options.OnClick()
		end
	end)
	button.Parent = parent
	return button
end

export type Window = { Root: Frame, Body: Frame, Close: () -> () }

-- Fenêtre avec les textures installées ; disposition relevée dans le modèle de référence.
-- icon : nom d'icône posée à gauche du titre (ex. "SHOP").
function StudUI.AssetWindow(gui: ScreenGui, title: string, color: string, size: Vector2?, icon: string?): Window
	local template = StudUI.Asset("Windows/" .. color)
	local total: Vector2 = size or template:GetAttribute("Size")
	local root = StudUI.Anchor(gui, Vector2.new(0.5, 0.5), total)
	root.Name = title
	root.ZIndex = 5
	local image = template:Clone()
	image.Size = UDim2.fromScale(1, 1)
	image.Parent = root

	local label = StudUI.Label(root, title, 72)
	label.AnchorPoint = Vector2.zero
	label.Position = UDim2.fromScale(0.022, 0.04)
	label.Size = UDim2.fromScale(0.733, 0.184)
	if icon then
		make("ImageLabel", {
			Name = "TitleIcon",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.11, 0.13),
			Size = UDim2.fromOffset(total.Y * 0.19, total.Y * 0.19),
			ScaleType = Enum.ScaleType.Fit,
			Image = StudUI.IconImage(icon),
			Rotation = -8,
			ZIndex = 3,
		}, root)
		label.Position = UDim2.fromScale(0.19, 0.04)
		label.Size = UDim2.fromScale(0.6, 0.184)
	end

	local body: Frame = make("Frame", {
		Name = "Body",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.08, 0.29),
		Size = UDim2.fromScale(0.832, 0.673),
		ZIndex = 2,
	}, root)
	outline(body)

	local function close()
		root:Destroy()
	end
	local cross = StudUI.AssetButton(root, {
		Asset = "Icons/EXIT",
		Size = Vector2.new(total.X * 0.123, total.Y * 0.164),
		Position = UDim2.fromScale(0.913, -0.02),
		OnClick = close,
	})
	cross.ZIndex = 4

	return { Root = root, Body = body, Close = close }
end

-- Bandeau à studs (104 px), corps translucide en retrait de 20 px, fermeture rouge à cheval sur le coin.
function StudUI.Window(gui: ScreenGui, title: string, paletteName: string, size: Vector2?): Window
	local total = size or Vector2.new(560, 416)
	local root = StudUI.Anchor(gui, Vector2.new(0.5, 0.5), total)
	root.Name = title
	root.ZIndex = 5

	local header = make("Frame", { Name = "Header", Size = UDim2.fromOffset(total.X, 104), ZIndex = 2 }, root)
	local face = StudUI.Surface(header, Vector2.new(total.X, 104), paletteName, false)
	StudUI.Label(face, title, 56)

	local body: Frame = make("Frame", {
		Name = "Body",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(20, 106),
		Size = UDim2.fromOffset(total.X - 40, total.Y - 106),
	}, root)
	outline(body)

	local closed = false
	local function close()
		if not closed then
			closed = true
			root:Destroy()
		end
	end
	local cross = StudUI.Button(root, {
		Text = "X",
		Size = Vector2.new(68, 68),
		Palette = "Red",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -14, 0, 18),
		OnClick = close,
	})
	cross.ZIndex = 4

	return { Root = root, Body = body, Close = close }
end

return StudUI
