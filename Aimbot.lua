repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local cam = workspace.CurrentCamera

local gui = Instance.new("ScreenGui")
gui.Name = "DeltaAimbotUI"
gui.ResetOnSpawn = false
gui.Parent = lp:WaitForChild("PlayerGui")

local btn = Instance.new("TextButton")
btn.Parent = gui
btn.Size = UDim2.new(0,140,0,40)
btn.Position = UDim2.new(0.05,0,0.5,0)
btn.Text = "AIMBOT : OFF"
btn.Font = Enum.Font.GothamBold
btn.TextSize = 14
btn.TextColor3 = Color3.new(1,1,1)
btn.BackgroundColor3 = Color3.fromRGB(170,0,0)
btn.Active = true
btn.Draggable = true
Instance.new("UICorner", btn).CornerRadius = UDim.new(0,10)

local aiming = false
local maxDist = 300
local FOV_RADIUS = 150

local circle = Drawing.new("Circle")
circle.Visible = false
circle.Color = Color3.fromRGB(255,255,255)
circle.Thickness = 2
circle.Transparency = 0.1
circle.Filled = false
circle.Radius = FOV_RADIUS

local function isVisible(part)
	local origin = cam.CFrame.Position
	local direction = part.Position - origin
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Blacklist
	params.FilterDescendantsInstances = {lp.Character}
	params.IgnoreWater = true
	local result = workspace:Raycast(origin, direction, params)
	return result and result.Instance:IsDescendantOf(part.Parent)
end

local function getTarget()
	local char = lp.Character
	if not char then return nil end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return nil end

	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local nearest
	local dist = maxDist

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp then
			local c = plr.Character
			if c then
				local head = c:FindFirstChild("Head")
				local hrp = c:FindFirstChild("HumanoidRootPart")
				local hum = c:FindFirstChildOfClass("Humanoid")
				if head and hrp and hum and hum.Health > 0 then
					local pos, onScreen = cam:WorldToViewportPoint(head.Position)
					if onScreen then
						local screenDist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
						if screenDist <= FOV_RADIUS then
							local worldDist = (hrp.Position - root.Position).Magnitude
							if worldDist < dist and isVisible(head) then
								dist = worldDist
								nearest = head
							end
						end
					end
				end
			end
		end
	end

	return nearest
end

RunService.RenderStepped:Connect(function()
	local vp = cam.ViewportSize
	circle.Position = Vector2.new(vp.X * 0.5, vp.Y * 0.5)

	if not aiming then return end
	local target = getTarget()
	if target then
		cam.CFrame = CFrame.new(cam.CFrame.Position, target.Position)
	end
end)

btn.MouseButton1Click:Connect(function()
	aiming = not aiming
	circle.Visible = aiming
	if aiming then
		btn.Text = "AIMBOT : ON"
		btn.BackgroundColor3 = Color3.fromRGB(0,170,0)
	else
		btn.Text = "AIMBOT : OFF"
		btn.BackgroundColor3 = Color3.fromRGB(170,0,0)
	end
end)
