-- Jelly button FX: level body, centered squash, spring rebound.
-- Made By LFT_Productions
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local button = script.Parent
if not button:IsA("ImageButton") then return end
local baseSize, basePosition = button.Size, button.Position
local baseRotation = button.Rotation
local anchor = button.AnchorPoint
local rng = Random.new()

-- Set your burst icon image asset ID here. 0 leaves the burst blank.
local BurstImageId = "rbxassetid://95879809780741"
-- Preload the icon so the first short burst can display immediately.
task.spawn(function()
 if BurstImageId == "" or BurstImageId == "rbxassetid://0" then return end
 local icon = Instance.new("ImageLabel")
 icon.Image = BurstImageId
 pcall(function() game:GetService("ContentProvider"):PreloadAsync({icon}) end)
 icon:Destroy()
end)
local hovered, held = false, false
local x, y, vx, vy = 1, 1, 0, 0
local connections = {}
local lastClick = -math.huge
button.AutoButtonColor = false
button.Active = true
local screen = button:FindFirstAncestorOfClass("ScreenGui")
local layer = Instance.new("Frame")
layer.Name = "JellyBurstLayer"
layer.Size = UDim2.fromScale(1,1)
layer.BackgroundTransparency = 1
layer.Active = false
layer.ZIndex = 100
layer.Parent = screen
local lastSound = -math.huge
local function sound(pitch, volume)
 if os.clock() - lastSound < .06 then return end
 lastSound = os.clock()
 local s = Instance.new("Sound")
 s.Name = "JellyPop"
 s.SoundId = "rbxassetid://109359226723492"
 s.Volume = volume
 s.PlaybackSpeed = pitch
 s.Parent = button
 s:Play()
 Debris:AddItem(s, 2)
end
local function burst()
 if not screen or BurstImageId == "" or BurstImageId == "rbxassetid://0" then return end
 local center = button.AbsolutePosition + button.AbsoluteSize/2 - layer.AbsolutePosition
 local small = math.min(button.AbsoluteSize.X,button.AbsoluteSize.Y)
 for i=1,9 do
  local p=Instance.new("ImageLabel")
  p.Name="FlyingButtonIcon"
  p.BackgroundTransparency=1
  p.Image=BurstImageId
  p.ImageRectOffset=Vector2.zero
  p.ImageRectSize=Vector2.zero
  p.ImageColor3=button.ImageColor3
  p.ScaleType=Enum.ScaleType.Fit
  p.AnchorPoint=Vector2.new(.5,.5)
  p.Position=UDim2.fromOffset(center.X,center.Y)
  local size=math.clamp(small*.28,14,32)*rng:NextNumber(.7,1.2)
  p.Size=UDim2.fromOffset(size,size)
  p.Rotation=rng:NextNumber(-25,25)
  p.ZIndex=100
  p.Parent=layer
  local a=(i/9)*math.pi*2+rng:NextNumber(-.2,.2)
  local distance=small*rng:NextNumber(.65,1.3)
  local life=rng:NextNumber(.45,.65)
  TweenService:Create(p,TweenInfo.new(life,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{
   Position=UDim2.fromOffset(center.X+math.cos(a)*distance,center.Y+math.sin(a)*distance),
   Rotation=p.Rotation+rng:NextNumber(-100,100)
  }):Play()
  task.delay(life*.5,function()
   if p.Parent then
    TweenService:Create(p,TweenInfo.new(life*.5),{ImageTransparency=1,Size=UDim2.fromOffset(size*.35,size*.35)}):Play()
   end
  end)
  Debris:AddItem(p,life+.1)
 end
end
local gleam=Instance.new("ImageLabel")
gleam.Name="JellyGleam"
gleam.BackgroundTransparency=1
gleam.Size=UDim2.fromScale(1,1)
gleam.Image=button.Image
gleam.ImageRectOffset=button.ImageRectOffset
gleam.ImageRectSize=button.ImageRectSize
gleam.ScaleType=button.ScaleType
gleam.SliceCenter=button.SliceCenter
gleam.SliceScale=button.SliceScale
gleam.ImageTransparency=.72
gleam.Active=false
gleam.ZIndex=button.ZIndex+1
gleam.Parent=button
local shine=Instance.new("UIGradient")
shine.Rotation=20
shine.Offset=Vector2.new(-1.5,0)
shine.Transparency=NumberSequence.new({
 NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.43,1),
 NumberSequenceKeypoint.new(.5,.1),NumberSequenceKeypoint.new(.57,1),
 NumberSequenceKeypoint.new(1,1)
})
shine.Parent=gleam
local shineTween=TweenService:Create(shine,TweenInfo.new(1,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,false,2),{Offset=Vector2.new(1.5,0)})
shineTween:Play()
local function connect(signal,fn) table.insert(connections,signal:Connect(fn)) end
connect(button.MouseEnter,function()
 hovered=true
 sound(1.2,.08)
end)
connect(button.MouseLeave,function()
 hovered=false
 if not held then vx,vy=0,0 end
end)
connect(button.SelectionGained,function() hovered=true end)
connect(button.SelectionLost,function() hovered=false held=false end)
connect(button.InputBegan,function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch
 or input.KeyCode==Enum.KeyCode.ButtonA or input.KeyCode==Enum.KeyCode.Return or input.KeyCode==Enum.KeyCode.Space then
  held=true
 end
end)
connect(Input.InputEnded,function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch
 or input.KeyCode==Enum.KeyCode.ButtonA or input.KeyCode==Enum.KeyCode.Return or input.KeyCode==Enum.KeyCode.Space then
  held=false
 end
end)
connect(Input.WindowFocusReleased,function() held=false hovered=false end)
connect(button.Activated,function()
 held=false
 if os.clock()-lastClick<.07 then return end
 lastClick=os.clock()
 x,y=1.16,.78
 vx,vy=-3.8,5.8
 sound(rng:NextNumber(.98,1.02),.28)
 burst()
end)
connect(RunService.RenderStepped,function(dt)
 if not button.Parent then return end
 local targetX=held and 1.12 or (hovered and 1.06 or 1)
 local targetY=held and .82 or (hovered and 1.06 or 1)
 -- Small substeps keep the spring consistent on slow frames.
 local remaining=math.min(dt,.1)
 while remaining>0 do
  local h=math.min(remaining,1/120)
  -- Hover exit is critically damped; clicks retain their jelly rebound.
  local damping = (not hovered and not held) and 36 or 20
  vx+=(300*(targetX-x)-damping*vx)*h
  vy+=(300*(targetY-y)-damping*vy)*h
  x+=vx*h y+=vy*h
  remaining-=h
 end
 if math.abs(x-targetX)<.0001 and math.abs(y-targetY)<.0001 and math.abs(vx)<.001 and math.abs(vy)<.001 then
  x,y=targetX,targetY
  vx,vy=0,0
 end
 button.Size=UDim2.new(baseSize.X.Scale*x,baseSize.X.Offset*x,baseSize.Y.Scale*y,baseSize.Y.Offset*y)
 button.Rotation=baseRotation
end)
script.Destroying:Connect(function()
 for _,c in connections do c:Disconnect() end
 shineTween:Cancel()
 layer:Destroy() gleam:Destroy()
 if button.Parent then button.Size=baseSize button.Position=basePosition button.Rotation=baseRotation end
end)
