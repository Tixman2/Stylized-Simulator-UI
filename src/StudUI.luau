--!strict
-- StudUI: stud-style simulator UI for Roblox. Client only.
-- Values come from the reference video (docs/video-analysis.md) and model (docs/model-analysis.md).
-- Textures are installed in ReplicatedStorage.StudAssets by tools/install_assets.luau.
-- AI AGENTS: same textures and effects, NEVER the same layout as refs/screens/ or examples/.
-- Show the user a plan with 3 layout differences before writing UI code. Rules: SKILL.md in the repository.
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
	StudPitch = 22,
	StudSize = 12,
	StudImage = "", -- "rbxassetid://..." of a seamless stud tile (white/grey on transparent): far fewer instances
	StudsPerTile = 4, -- studs across one tile image (assets/tiles/studs.png: 4)
	Stripes = true,
	ShineMinTime = 0.85,
	ShineMaxTime = 1.3,
	ShineMinWait = 1.5,
	ShineMaxWait = 3.5,
	Glow = true,
	SoundId = "", -- empty: use the sound found by the installer, if any
}

-- Spring motion of a button. Scales are relative to the resting size.
export type Motion = {
	Hover: Vector2,
	Held: Vector2, -- squash while pressed
	Stiffness: number,
	Damping: number,
	ExitDamping: number, -- return without bounce when the pointer leaves
	Click: Vector2, -- scale applied on click, then the spring brings it back
	ClickSpeed: Vector2,
	Rainbow: number?, -- seconds of rainbow tint after a click
	Fade: number?, -- seconds of a short transparency flash after a click
	Echo: Vector2?, -- second, smaller bounce 0.16 s after the click
}

local HELD = Vector2.new(1.08, 0.88)

-- "Jelly": icon buttons and drawn buttons. One motion per blank square color.
StudUI.Motions = {
	Jelly = {
		Hover = Vector2.new(1.06, 1.06), Held = Vector2.new(1.12, 0.82), Stiffness = 300, Damping = 20,
		ExitDamping = 36, Click = Vector2.new(1.16, 0.78), ClickSpeed = Vector2.new(-3.8, 5.8),
	},
	BLUE = { -- wide squash
		Hover = Vector2.new(1.08, 1.02), Held = HELD, Stiffness = 220, Damping = 22, ExitDamping = 36,
		Click = Vector2.new(1.25, 0.9), ClickSpeed = Vector2.new(-2.4, 1.5),
	},
	GREEN = { -- tall stretch
		Hover = Vector2.new(1.03, 1.09), Held = HELD, Stiffness = 270, Damping = 19, ExitDamping = 36,
		Click = Vector2.new(0.85, 1.24), ClickSpeed = Vector2.new(2.5, -3.4),
	},
	YELLOW = { -- quick double pop
		Hover = Vector2.new(1.08, 1.08), Held = HELD, Stiffness = 420, Damping = 24, ExitDamping = 41,
		Click = Vector2.new(1.13, 1.13), ClickSpeed = Vector2.new(1.5, 1.5), Echo = Vector2.new(1.09, 1.09),
	},
	PURPLE = { -- slow shrink and swell
		Hover = Vector2.new(1.05, 1.05), Held = HELD, Stiffness = 145, Damping = 18, ExitDamping = 36,
		Click = Vector2.new(0.9, 0.9), ClickSpeed = Vector2.new(1.8, 1.8),
	},
	RAINBOW = { -- swell and rainbow flash
		Hover = Vector2.new(1.07, 1.07), Held = HELD, Stiffness = 260, Damping = 22, ExitDamping = 36,
		Click = Vector2.new(1.18, 1.18), ClickSpeed = Vector2.new(-1.8, -1.8), Rainbow = 0.65,
	},
	RED = { -- hard squash
		Hover = Vector2.new(1.04, 1.04), Held = HELD, Stiffness = 480, Damping = 26, ExitDamping = 43.8,
		Click = Vector2.new(1.25, 0.7), ClickSpeed = Vector2.new(-4, 5),
	},
	WHITE = { -- soft pop and fade flash
		Hover = Vector2.new(1.035, 1.035), Held = HELD, Stiffness = 380, Damping = 30, ExitDamping = 39,
		Click = Vector2.new(1.1, 1.1), ClickSpeed = Vector2.new(-1, -1), Fade = 0.22,
	},
} :: { [string]: Motion }

-- Top, middle and bottom of each gradient (drawn buttons).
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
	Dark = { "343A56", "272C44", "1C2033" }, -- panels and bar tracks
} :: { [string]: { string } }

-- Glow color of each palette.
StudUI.Glows = {
	Cyan = "55AAFF", Aqua = "55AAFF", Lime = "55FF00", Green = "55FF00", Purple = "FF00FF",
	Orange = "FFAA00", Yellow = "FF5500", Red = "FF0000", Pink = "FF55FF", White = "FFFFFF", Rainbow = "FF55FF",
	Dark = "000000",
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

-- Container laid out at 1280x720, scaled and anchored. anchor: (0, 0.5) = left edge, etc.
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

-- Raised square studs: dark hollow and light edge, alternating orientation.
local function studs(face: Frame, size: Vector2)
	local theme = StudUI.Theme
	if theme.StudImage ~= "" then
		make("ImageLabel", {
			Name = "Studs",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Image = theme.StudImage,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(theme.StudPitch * theme.StudsPerTile, theme.StudPitch * theme.StudsPerTile),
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

-- Diagonal sweep from left to right; random angle, duration and pause.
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

-- Looping gleam on an image: translucent copy swept in 1 s, then a 2 s pause.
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

-- Soft glow. UIShadow is recent: pcall avoids an error where it is not available.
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

-- Dresses an object: thin outline, three-tone gradient, stripes, studs, shine.
function StudUI.Surface(root: GuiObject, size: Vector2, paletteName: string, animated: boolean): Frame
	local colors = StudUI.Palettes[paletteName]
	assert(colors, "StudUI: unknown palette " .. paletteName)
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
	if StudUI.Theme.Glow and paletteName ~= "Dark" then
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
	if StudUI.Theme.Stripes then -- set Stripes = false if your tile already has stripes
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

-- White text with a thick black outline, scaled to the available space.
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

-- Click burst: 9 copies of the icon thrown around the button, spinning, then fading.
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

-- Spring on the face; the clickable area does not move. Runs only while something moves.
local function animate(button: GuiButton, face: GuiObject, motion: Motion)
	local image: ImageLabel? = if face:IsA("ImageLabel") then face :: ImageLabel else nil
	local baseTransparency = if image then image.ImageTransparency else 0
	local scale, speed = Vector2.one, Vector2.zero
	local hovered, held = false, false
	local rainbowUntil, fadeUntil, clicks = 0, 0, 0
	local connection: RBXScriptConnection? = nil

	local function stop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end

	local function step(delta: number)
		local target = if held then motion.Held elseif hovered then motion.Hover else Vector2.one
		local damping = if hovered or held then motion.Damping else motion.ExitDamping
		local remaining = math.min(delta, 0.1)
		while remaining > 0 do
			local h = math.min(remaining, 1 / 120)
			speed += ((target - scale) * motion.Stiffness - speed * damping) * h
			scale += speed * h
			remaining -= h
		end
		local now = os.clock()
		local busy = now < rainbowUntil or now < fadeUntil
		if image then
			if motion.Rainbow then
				image.ImageColor3 = if now < rainbowUntil then Color3.fromHSV((now * 2) % 1, 0.32, 1) else Color3.new(1, 1, 1)
			end
			if motion.Fade then
				image.ImageTransparency = baseTransparency + math.max(0, (fadeUntil - now) / motion.Fade) * 0.28
			end
		end
		if not busy and (scale - target).Magnitude < 0.001 and speed.Magnitude < 0.01 then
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
		clicks += 1
		scale, speed = motion.Click, motion.ClickSpeed
		local now = os.clock()
		if motion.Rainbow then
			rainbowUntil = now + motion.Rainbow
		end
		if motion.Fade then
			fadeUntil = now + motion.Fade
		end
		local echo = motion.Echo
		if echo then
			local token = clicks
			task.delay(0.16, function()
				if button.Parent and token == clicks then
					scale, speed = echo, Vector2.one
					wake()
				end
			end)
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
	Icon: string?, -- an image you have the rights to
	Size: Vector2,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	Palette: string,
	TextSize: number?,
	Motion: string?, -- key of StudUI.Motions, "Jelly" by default
	OnClick: (() -> ())?,
}

-- Button drawn in code (no textures needed).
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
	animate(button, face, StudUI.Motions[options.Motion or "Jelly"] or StudUI.Motions.Jelly)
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

-- Textures installed by tools/install_assets.luau. path: "Icons/SHOP", "Squares/RED", "Wides/GREEN", "Windows/PURPLE".
function StudUI.Asset(path: string): ImageLabel
	local current: Instance? = ReplicatedStorage:FindFirstChild("StudAssets")
	assert(current, "StudUI: textures missing, run tools/install_assets.luau in Studio")
	for _, name in string.split(path, "/") do
		current = (current :: Instance):FindFirstChild(name)
		assert(current, "StudUI: unknown texture " .. path)
	end
	return current :: ImageLabel
end

-- Loads every installed texture before the UI appears (otherwise icons can pop in late). Yields.
function StudUI.Preload()
	local assets = ReplicatedStorage:WaitForChild("StudAssets")
	local list: { any } = {}
	for _, item in assets:GetDescendants() do
		if item:IsA("ImageLabel") then
			table.insert(list, item.Image)
			local burst = item:GetAttribute("Burst")
			if type(burst) == "string" then
				table.insert(list, burst)
			end
		end
	end
	if StudUI.Theme.StudImage ~= "" then
		table.insert(list, StudUI.Theme.StudImage)
	end
	game:GetService("ContentProvider"):PreloadAsync(list)
end

-- Icon image alone (no background), to place on a square or next to text.
function StudUI.IconImage(name: string): string
	local image = StudUI.Asset("Icons/" .. name):GetAttribute("Burst")
	assert(type(image) == "string", "StudUI: no standalone image for " .. name)
	return image
end

export type AssetOptions = {
	Asset: string,
	Icon: string?, -- icon placed on the texture, e.g. "PET" on "Squares/PURPLE"
	Text: string?,
	Size: Vector2?,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	TextSize: number?,
	Motion: string?, -- overrides the default motion
	OnClick: (() -> ())?,
}

-- Icons: gleam, jelly, burst. Blank Squares: gleam and the motion of their color. Wides: shine and jelly.
function StudUI.AssetButton(parent: Instance, options: AssetOptions): TextButton
	local template = StudUI.Asset(options.Asset)
	local parts = string.split(options.Asset, "/")
	local kind, color = parts[1], parts[2]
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
	local motionName = options.Motion or (if kind == "Squares" and not iconImage then color else "Jelly")
	animate(button, face, StudUI.Motions[motionName] or StudUI.Motions.Jelly)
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

-- Window from the installed textures; layout measured in the reference model.
-- icon: icon shown left of the title (e.g. "SHOP").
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

-- Drawn window: 104 px stud header, translucent body inset by 20 px, red close button on the corner.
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

export type PieceOptions = {
	Size: Vector2,
	Position: UDim2?,
	AnchorPoint: Vector2?,
}

local function place(object: GuiObject, options: PieceOptions)
	object.AnchorPoint = options.AnchorPoint or Vector2.zero
	object.Position = options.Position or UDim2.new()
	object.Size = UDim2.fromOffset(options.Size.X, options.Size.Y)
end

-- Stud panel of any size, not clickable: backgrounds, cards, list rows. Palette "Dark" for quiet backgrounds.
-- Children go in the returned face. Never use flat Frames for UI surfaces: use this.
function StudUI.Panel(parent: Instance, options: PieceOptions & { Palette: string?, Shine: boolean? }): Frame
	local root: Frame = make("Frame", { Name = "Panel" })
	place(root, options)
	local face = StudUI.Surface(root, options.Size, options.Palette or "Dark", options.Shine == true)
	root.Parent = parent
	return face
end

export type StaticOptions = PieceOptions & { Asset: string, Icon: string?, Text: string?, TextSize: number? }

-- A pack texture that is not a button (labels, banners, slots): same image and glow, no hover or click.
function StudUI.Static(parent: Instance, options: StaticOptions): ImageLabel
	local template = StudUI.Asset(options.Asset)
	local image = template:Clone()
	place(image, options)
	image.ScaleType = Enum.ScaleType.Fit
	local glow = template:GetAttribute("Glow")
	if StudUI.Theme.Glow and typeof(glow) == "Color3" then
		StudUI.Glow(image, glow, 0.5)
	end
	if options.Icon then
		make("ImageLabel", {
			Name = "Icon",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.78, 0.78),
			ScaleType = Enum.ScaleType.Fit,
			Image = StudUI.IconImage(options.Icon),
			ZIndex = 3,
		}, image)
	end
	if options.Text then
		StudUI.Label(image, options.Text, options.TextSize or math.floor(options.Size.Y * 0.6))
	end
	image.Parent = parent
	return image
end

export type Counter = { Root: ImageLabel, Label: TextLabel, Set: (text: string) -> () }

-- Currency or stat display: a Wides texture, an icon at its left end, a value that pops when it changes.
function StudUI.Counter(parent: Instance, options: PieceOptions & { Asset: string, Icon: string, Text: string? }): Counter
	local image = StudUI.Static(parent, { Asset = options.Asset, Size = options.Size, Position = options.Position, AnchorPoint = options.AnchorPoint })
	local side = options.Size.Y * 0.72
	make("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, -options.Size.Y * 0.85, 0.5, 0),
		Size = UDim2.fromOffset(side, side),
		ScaleType = Enum.ScaleType.Fit,
		Image = StudUI.IconImage(options.Icon),
		ZIndex = 4,
	}, image)
	local label = StudUI.Label(image, options.Text or "0", math.floor(options.Size.Y * 0.6))
	label.Position = UDim2.new(0.5, options.Size.Y * 0.3, 0.5, 0)
	label.Size = UDim2.new(0, options.Size.Y * 1.55, 0.7, 0)
	local base = label.Size
	local function set(text: string)
		if label.Text == text then
			return
		end
		label.Text = text
		label.Size = UDim2.new(base.X.Scale, base.X.Offset * 1.15, base.Y.Scale * 1.25, base.Y.Offset)
		TweenService:Create(label, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = base }):Play()
	end
	return { Root = image, Label = label, Set = set }
end

export type Bar = { Root: Frame, Fill: Frame, Label: TextLabel, Set: (value: number, text: string?) -> () }

-- Progress bar: dark stud track, colored stud fill (studs keep their size while it grows), text on top.
function StudUI.Bar(parent: Instance, options: PieceOptions & { Palette: string, Value: number?, Text: string? }): Bar
	local track = StudUI.Panel(parent, { Size = options.Size, Position = options.Position, AnchorPoint = options.AnchorPoint, Palette = "Dark" })
	local fill: Frame = make("Frame", {
		Name = "Fill",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Size = UDim2.fromScale(0, 1),
		ZIndex = 2,
	}, track)
	local inner: Frame = make("Frame", { Name = "FillSurface", Size = UDim2.fromOffset(options.Size.X, options.Size.Y) }, fill)
	StudUI.Surface(inner, options.Size, options.Palette, true)
	local label = StudUI.Label(track, options.Text or "", math.floor(options.Size.Y * 0.62))
	label.ZIndex = 4
	local function set(value: number, text: string?)
		TweenService:Create(fill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(math.clamp(value, 0, 1), 1),
		}):Play()
		if text then
			label.Text = text
		end
	end
	set(options.Value or 0, options.Text)
	return { Root = track.Parent :: Frame, Fill = fill, Label = label, Set = set }
end

return StudUI
