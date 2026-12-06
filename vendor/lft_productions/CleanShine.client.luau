-- Subtle shine with independent randomized timing.
local TweenService=game:GetService("TweenService")
local button=script.Parent
local rng=Random.new()
local alive=true
local activeTween
local shine=Instance.new("Frame")
shine.Name="SweepingShine"
shine.AnchorPoint=Vector2.new(.5,.5)
shine.Position=UDim2.fromScale(.5,.5)
shine.Size=UDim2.new(1,-8,1,-8)
shine.BackgroundColor3=Color3.new(1,1,1)
shine.BackgroundTransparency=.38
shine.BorderSizePixel=0
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,8)
corner.Parent=shine
shine.Active=false
shine.Selectable=false
shine.ZIndex=button.ZIndex+1
shine.Visible=false
shine.Parent=button
local gradient=Instance.new("UIGradient")
gradient.Rotation=22
gradient.Offset=Vector2.new(-1.5,0)
gradient.Transparency=NumberSequence.new({
 NumberSequenceKeypoint.new(0,1),
 NumberSequenceKeypoint.new(.34,1),
 NumberSequenceKeypoint.new(.5,0),
 NumberSequenceKeypoint.new(.66,1),
 NumberSequenceKeypoint.new(1,1)
})
gradient.Parent=shine
script.Destroying:Connect(function()
 alive=false
 if activeTween then activeTween:Cancel() end
 shine:Destroy()
end)
task.wait(rng:NextNumber(.05,.9))
while alive and button.Parent do
 local screen=button:FindFirstAncestorOfClass("ScreenGui")
 if button.Visible and screen and screen.Enabled then
  gradient.Rotation=rng:NextNumber(18,28)
  gradient.Offset=Vector2.new(-1.5,0)
  shine.Visible=true
  activeTween=TweenService:Create(gradient,
   TweenInfo.new(rng:NextNumber(.85,1.3),Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),
   {Offset=Vector2.new(1.5,0)})
  activeTween:Play()
  activeTween.Completed:Wait()
  if not alive then break end
  shine.Visible=false
 end
 task.wait(rng:NextNumber(1.5,3.5))
end
