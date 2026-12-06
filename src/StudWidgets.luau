--!strict
-- StudWidgets: small HUD pieces built on StudUI (same textures, font and effects).
-- ModuleScript next to StudUI in ReplicatedStorage. Client only.
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local StudUI = require(script.Parent:WaitForChild("StudUI")) :: any

local Widgets = {}
local C = Vector2.new(0.5, 0.5)

local function tween(object: Instance, time: number, props: { [string]: any }, style: Enum.EasingStyle?, direction: Enum.EasingDirection?)
	local t = TweenService:Create(object, TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

-- 1. Toast: a wide texture with an icon slides in from the right edge, stays, then leaves. Toasts stack.
local stacks: { [ScreenGui]: Frame } = {}
function Widgets.Toast(gui: ScreenGui, options: { Icon: string, Text: string, Asset: string?, Duration: number? })
	local stack = stacks[gui]
	if not stack or not stack.Parent then
		stack = StudUI.Anchor(gui, Vector2.new(1, 0), Vector2.new(260, 400))
		stack.Name = "Toasts"
		stack.Position = UDim2.new(1, 0, 0, 120)
		local list = Instance.new("UIListLayout")
		list.Padding = UDim.new(0, 8)
		list.HorizontalAlignment = Enum.HorizontalAlignment.Right
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Parent = stack
		stacks[gui] = stack
	end
	local slot = Instance.new("Frame")
	slot.BackgroundTransparency = 1
	slot.Size = UDim2.fromOffset(230, 80)
	slot.LayoutOrder = math.floor(os.clock() * 1000) % 1000000000
	slot.Parent = stack
	local counter = StudUI.Counter(slot, {
		Asset = options.Asset or "Wides/GREEN",
		Icon = options.Icon,
		Text = options.Text,
		Size = Vector2.new(196, 80),
		Position = UDim2.fromOffset(260, 0),
	})
	tween(counter.Root, 0.35, { Position = UDim2.fromOffset(20, 0) }, Enum.EasingStyle.Back)
	task.delay(options.Duration or 2.2, function()
		tween(counter.Root, 0.3, { Position = UDim2.fromOffset(260, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.wait(0.32)
		tween(slot, 0.15, { Size = UDim2.fromOffset(230, 0) })
		task.wait(0.16)
		slot:Destroy()
	end)
end

-- 2. Badge: small red counter on the corner of a button. Returns set(count); hidden at 0.
function Widgets.Badge(target: GuiObject, count: number?): (number) -> ()
	local badge = StudUI.Static(target, {
		Asset = "Squares/RED",
		Size = Vector2.new(30, 30),
		AnchorPoint = C,
		Position = UDim2.new(1, -4, 0, 6),
	})
	badge.Name = "Badge"
	badge.ZIndex = 8
	local label = StudUI.Label(badge, "", 20)
	label.ZIndex = 9
	label.Size = UDim2.fromScale(0.9, 0.8)
	local function set(n: number)
		badge.Visible = n > 0
		local text = if n > 99 then "99+" else tostring(n)
		if label.Text ~= text then
			label.Text = text
			badge.Size = UDim2.fromOffset(40, 40)
			tween(badge, 0.3, { Size = UDim2.fromOffset(30, 30) }, Enum.EasingStyle.Back)
		end
	end
	set(count or 0)
	return set
end

-- 3. Popup: "+25" with its icon rising from a point and fading. at: a GuiObject (its center) or a screen position.
function Widgets.Popup(gui: ScreenGui, at: GuiObject | Vector2, options: { Icon: string?, Text: string, Color: Color3? })
	local point = if typeof(at) == "Vector2" then at else (at :: GuiObject).AbsolutePosition + (at :: GuiObject).AbsoluteSize / 2
	point -= gui.AbsolutePosition -- screen space to this gui's space (safe-area insets)
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = C
	holder.Position = UDim2.fromOffset(point.X + math.random(-14, 14), point.Y)
	holder.Size = UDim2.fromOffset(150, 46)
	holder.ZIndex = 20
	holder.Parent = gui
	local scale = Instance.new("UIScale")
	scale.Scale = 0.3
	scale.Parent = holder
	local label = StudUI.Label(holder, options.Text, 40)
	label.ZIndex = 21
	label.TextColor3 = options.Color or Color3.fromRGB(255, 240, 80)
	label.Size = UDim2.fromScale(if options.Icon then 0.66 else 1, 1)
	label.Position = UDim2.fromScale(if options.Icon then 0.62 else 0.5, 0.5)
	local icon: ImageLabel? = nil
	if options.Icon then
		icon = Instance.new("ImageLabel")
		icon.BackgroundTransparency = 1
		icon.Image = StudUI.IconImage(options.Icon)
		icon.ScaleType = Enum.ScaleType.Fit
		icon.AnchorPoint = C
		icon.Position = UDim2.fromScale(0.16, 0.5)
		icon.Size = UDim2.fromOffset(40, 40)
		icon.ZIndex = 21
		icon.Parent = holder
	end
	tween(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	tween(holder, 0.9, { Position = UDim2.fromOffset(point.X, point.Y - 80) }, Enum.EasingStyle.Quad)
	task.delay(0.45, function()
		tween(label, 0.45, { TextTransparency = 1 })
		local stroke = label:FindFirstChildOfClass("UIStroke")
		if stroke then
			tween(stroke, 0.45, { Transparency = 1 })
		end
		if icon then
			tween(icon, 0.45, { ImageTransparency = 1 })
		end
	end)
	task.delay(0.95, function()
		holder:Destroy()
	end)
end

-- 4. Timer: a square with an icon and a countdown under it. Blinks in the last 5 s, then calls OnEnd.
export type Timer = { Root: ImageLabel, Add: (seconds: number) -> (), Stop: () -> () }
function Widgets.Timer(parent: Instance, options: {
	Icon: string,
	Square: string?,
	Seconds: number,
	Size: Vector2?,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	OnEnd: (() -> ())?,
}): Timer
	local size = options.Size or Vector2.new(62, 62)
	local square = StudUI.Static(parent, {
		Asset = "Squares/" .. (options.Square or "BLUE"),
		Icon = options.Icon,
		Size = size,
		Position = options.Position,
		AnchorPoint = options.AnchorPoint,
	})
	local label = StudUI.Label(square, "", 20)
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.new(0.5, 0, 1, -2)
	label.Size = UDim2.new(1.3, 0, 0, 22)
	label.ZIndex = 6
	local ends = os.clock() + options.Seconds
	local connection: RBXScriptConnection? = nil
	local function stop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end
	connection = RunService.Heartbeat:Connect(function()
		local left = math.max(0, ends - os.clock())
		label.Text = string.format("%02d:%02d", left // 60, math.floor(left % 60))
		square.ImageTransparency = if left < 5 and math.floor(left * 4) % 2 == 0 then 0.45 else 0
		if left <= 0 then
			stop()
			if options.OnEnd then
				options.OnEnd()
			end
			tween(square, 0.25, { Size = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			task.delay(0.3, function()
				square:Destroy()
			end)
		end
	end)
	square.Destroying:Connect(stop)
	return {
		Root = square,
		Add = function(seconds: number)
			ends = math.max(ends, os.clock()) + seconds
		end,
		Stop = stop,
	}
end

-- 5. Toggle: wide button, green ON / red OFF. Returns the button and a setter.
function Widgets.Toggle(parent: Instance, options: {
	Value: boolean,
	Size: Vector2?,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	OnChange: ((boolean) -> ())?,
}): (TextButton, (boolean) -> ())
	local value = options.Value
	local button: TextButton
	local function apply()
		local face = button:FindFirstChildOfClass("ImageLabel") :: ImageLabel
		local template = StudUI.Asset(if value then "Wides/GREEN" else "Wides/RED")
		face.Image = template.Image
		local gleamCopy = face:FindFirstChild("Gleam") :: ImageLabel?
		if gleamCopy then
			gleamCopy.Image = template.Image
		end
		local shadow = face:FindFirstChildOfClass("UIShadow") :: any
		if shadow and typeof(template:GetAttribute("Glow")) == "Color3" then
			shadow.Color = template:GetAttribute("Glow")
		end
		local label = face:FindFirstChild("Label") :: TextLabel?
		if label then
			label.Text = if value then "ON" else "OFF"
		end
	end
	button = StudUI.AssetButton(parent, {
		Asset = "Wides/GREEN",
		Text = "ON",
		Size = options.Size or Vector2.new(110, 46),
		Position = options.Position,
		AnchorPoint = options.AnchorPoint,
		OnClick = function()
			value = not value
			apply()
			if options.OnChange then
				options.OnChange(value)
			end
		end,
	})
	apply()
	return button, function(v: boolean)
		value = v
		apply()
	end
end

-- 6. Tooltip: small dark stud label above a target while the pointer is over it.
function Widgets.Tooltip(target: GuiObject, text: string)
	local tip: Frame? = nil
	target.MouseEnter:Connect(function()
		if tip then
			return
		end
		local width = math.max(70, #text * 11 + 24)
		local root = Instance.new("Frame")
		root.BackgroundTransparency = 1
		root.AnchorPoint = Vector2.new(0.5, 1)
		root.Position = UDim2.new(0.5, 0, 0, -6)
		root.Size = UDim2.fromOffset(width, 30)
		root.ZIndex = 30
		root.Parent = target
		local face = StudUI.Panel(root, { Size = Vector2.new(width, 30), Palette = "Dark" })
		local label = StudUI.Label(face, text, 18)
		label.ZIndex = 31
		local scale = Instance.new("UIScale")
		scale.Scale = 0.6
		scale.Parent = root
		tween(scale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
		tip = root
	end)
	target.MouseLeave:Connect(function()
		if tip then
			tip:Destroy()
			tip = nil
		end
	end)
end

return Widgets
