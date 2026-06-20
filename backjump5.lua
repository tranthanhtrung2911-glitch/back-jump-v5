local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- ===== GUI =====
local gui = Instance.new("ScreenGui")
gui.Name = "BackJumpUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 140) -- nhỏ hơn
frame.Position = UDim2.new(0.5, -120, 0.5, -70)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.BackgroundTransparency = 0.15
frame.Active = true
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0,0,0)
stroke.Thickness = 3
stroke.Parent = frame

-- TITLE
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,25)
title.BackgroundTransparency = 1
title.Text = "BACK JUMP BY DTEX"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.Parent = frame
Instance.new("UIStroke", title).Thickness = 2

-- STATUS
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1,0,0,20)
status.Position = UDim2.new(0,0,0,30)
status.BackgroundTransparency = 1
status.Text = "OFF"
status.TextColor3 = Color3.new(1,1,1)
status.Font = Enum.Font.GothamBold
status.TextScaled = true
status.Parent = frame

-- BUTTON
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0.8,0,0,35)
btn.Position = UDim2.new(0.1,0,0,60)
btn.Text = "BACKJUMP"
btn.BackgroundColor3 = Color3.fromRGB(0,120,255)
btn.TextColor3 = Color3.new(1,1,1)
btn.Font = Enum.Font.GothamBold
btn.TextScaled = true
btn.Parent = frame

Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)

-- CLOSE
local close = Instance.new("TextButton")
close.Size = UDim2.new(0,25,0,25)
close.Position = UDim2.new(1,-30,0,5)
close.Text = "X"
close.BackgroundColor3 = Color3.fromRGB(255,60,60)
close.TextColor3 = Color3.new(1,1,1)
close.Font = Enum.Font.GothamBold
close.TextScaled = true
close.Parent = frame

Instance.new("UICorner", close).CornerRadius = UDim.new(0,6)

-- ===== DRAG (FIXED) =====
local dragging = false
local dragStart
local startPos

frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

-- ===== BACKJUMP FIX LOGIC =====
local enabled = false
local canBackJump = true

local function getChar()
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	return hum, hrp
end

-- chuẩn ground check thật
RunService.RenderStepped:Connect(function()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	if hum.FloorMaterial ~= Enum.Material.Air then
		canBackJump = true
	end
end)

btn.MouseButton1Click:Connect(function()
	enabled = not enabled

	if enabled then
		status.Text = "ON"
		btn.BackgroundColor3 = Color3.fromRGB(0,200,0)
	else
		status.Text = "OFF"
		btn.BackgroundColor3 = Color3.fromRGB(0,120,255)
	end
end)

close.MouseButton1Click:Connect(function()
	gui:Destroy()
end)

UIS.JumpRequest:Connect(function()
	if not enabled then return end

	local hum, hrp = getChar()
	if not hum or not hrp then return end

	-- ❗ CHỈ CHO BACKJUMP KHI ĐANG CHẠM ĐẤT
	if not canBackJump then
		return
	end

	canBackJump = false

	hrp.AssemblyLinearVelocity =
		(-hrp.CFrame.LookVector * 70) +
		Vector3.new(0, 45, 0)
end)
