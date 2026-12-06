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

local hovered, held = false, false
local x, y, vx, vy = 1, 1, 0, 0
local connections = {}
local lastClick = -math.huge
local baseColor=button.ImageColor3
local colorUntil=0
button.AutoButtonColor = false
button.Active = true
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
 colorUntil=lastClick+.65
 x,y=1.18,1.18
 vx,vy=-1.8,-1.8
 sound(rng:NextNumber(.98,1.02),.28)

end)
connect(RunService.RenderStepped,function(dt)
 if not button.Parent then return end
 if os.clock()<colorUntil then
  button.ImageColor3=Color3.fromHSV((os.clock()*2)%1,.32,1)
 else button.ImageColor3=baseColor end
 local targetX=held and 1.08 or (hovered and 1.07 or 1)
 local targetY=held and .88 or (hovered and 1.07 or 1)
 -- Small substeps keep the spring consistent on slow frames.
 local remaining=math.min(dt,.1)
 while remaining>0 do
  local h=math.min(remaining,1/120)
  -- Hover exit is critically damped; clicks retain their jelly rebound.
  local damping = (not hovered and not held) and 36 or 22
  vx+=(260*(targetX-x)-damping*vx)*h
  vy+=(260*(targetY-y)-damping*vy)*h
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
 gleam:Destroy()
 if button.Parent then button.ImageColor3=baseColor button.Size=baseSize button.Position=basePosition button.Rotation=baseRotation end
end)
