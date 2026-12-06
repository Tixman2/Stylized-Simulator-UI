--!strict
-- StudUI : interface "stud" de simulateur pour Roblox. Client uniquement.
-- Mesures relevées sur une vidéo de référence en 1280x720 (voir docs/analyse-video.md).
-- Aucun asset tiers : studs, rayures et reflets sont construits avec des Frames et des UIGradient.
local TweenService = game:GetService("TweenService")

local StudUI = {}

local function rgb(hex: string): Color3
	return Color3.fromHex(hex)
end

StudUI.Theme = {
	Outline = rgb("0A0814"),
	OutlineThickness = 2,
	TextStroke = 4,
	Font = Enum.Font.FredokaOne, -- proche de la référence, police exacte non confirmée
	Design = Vector2.new(1280, 720),
	StudPitch = 17,
	StudSize = 9,
	StudImage = "", -- "rbxassetid://..." : tuile dont vous avez les droits (bien moins d'instances)
	Stripes = true,
	ShineDuration = 0.27,
	ShineMinWait = 2.5,
	ShineMaxWait = 4.8,
	HoverScale = 1.13,
	HoverTime = 0.15,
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
	local startX = (size.X - columns * theme.StudPitch) / 2
	local startY = (size.Y - rows * theme.StudPitch) / 2
	for column = 0, columns - 1 do
		for row = 0, rows - 1 do
			local stud = make("Frame", {
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.92,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(
					math.floor(startX + column * theme.StudPitch + (theme.StudPitch - theme.StudSize) / 2),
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

local function overlay(face: Frame, name: string, rotation: number, points: { { number } }): UIGradient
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

-- Reflet diagonal de gauche à droite, à intervalle aléatoire.
local function shine(face: Frame)
	local gradient = overlay(face, "Shine", 20, {
		{ 0, 1 }, { 0.38, 1 }, { 0.5, 0.3 }, { 0.62, 1 }, { 1, 1 },
	})
	gradient.Offset = Vector2.new(-1, 0)
	local random = Random.new()
	local frame = gradient.Parent :: Frame
	task.spawn(function()
		while true do
			task.wait(random:NextNumber(StudUI.Theme.ShineMinWait, StudUI.Theme.ShineMaxWait))
			if not frame.Parent then
				return
			end
			gradient.Offset = Vector2.new(-1, 0)
			TweenService:Create(
				gradient,
				TweenInfo.new(StudUI.Theme.ShineDuration, Enum.EasingStyle.Linear),
				{ Offset = Vector2.new(1, 0) }
			):Play()
		end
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
		Size = UDim2.fromScale(1, 1),
	}, root)
	outline(face)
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
		Size = UDim2.new(1, -16, 0.85, 0),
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

-- Éclat au clic : deux vagues de 8 copies de l'icône, projetées en cercle.
function StudUI.Burst(origin: GuiObject, image: string, size: number)
	local function wave(turn: number)
		if not origin.Parent then
			return
		end
		for index = 0, 7 do
			local angle = index / 8 * math.pi * 2 + turn
			local particle: ImageLabel = make("ImageLabel", {
				BackgroundTransparency = 1,
				Image = image,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(size * 0.28, size * 0.28),
				ZIndex = 10,
			}, origin)
			local tween = TweenService:Create(
				particle,
				TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{
					Position = UDim2.new(0.5, math.cos(angle) * size * 0.9, 0.5, math.sin(angle) * size * 0.9),
					ImageTransparency = 1,
				}
			)
			tween.Completed:Once(function()
				particle:Destroy()
			end)
			tween:Play()
		end
	end
	wave(0)
	task.delay(0.23, wave, math.pi / 8)
end

export type ButtonOptions = {
	Text: string?,
	Icon: string?, -- asset dont vous avez les droits
	Size: Vector2,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	Palette: string,
	TextSize: number?,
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
	local scale: UIScale = make("UIScale", {}, button)
	local hovered = false
	local function to(value: number, time: number)
		TweenService:Create(scale, TweenInfo.new(time, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = value })
			:Play()
	end
	button.MouseEnter:Connect(function()
		hovered = true
		to(StudUI.Theme.HoverScale, StudUI.Theme.HoverTime)
	end)
	button.MouseLeave:Connect(function()
		hovered = false
		to(1, StudUI.Theme.HoverTime)
	end)
	button.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			to(0.92, 0.06)
		end
	end)
	button.InputEnded:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			to(if hovered and kind ~= Enum.UserInputType.Touch then StudUI.Theme.HoverScale else 1, StudUI.Theme.HoverTime)
		end
	end)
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

export type Window = { Root: Frame, Body: Frame, Close: () -> () }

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
		BackgroundTransparency = 0.5,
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
