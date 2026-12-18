-- FTAP FPS + Ping + Player count overlay
-- Run this alongside Resonance. It does not modify the Resonance source.
-- Drag the bar to move it. Run it again to replace the old overlay.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local env = getgenv and getgenv() or _G
if env.FTAP_FPS_PlayerCount then
	pcall(function()
		env.FTAP_FPS_PlayerCount:Destroy()
	end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "FTAP_FPS_PlayerCount"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = playerGui
env.FTAP_FPS_PlayerCount = gui

local label = Instance.new("TextLabel")
label.Name = "Watermark"
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 8)
label.Size = UDim2.fromOffset(430, 28)
label.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
label.BackgroundTransparency = 0.25
label.BorderSizePixel = 0
label.Font = Enum.Font.GothamBold
label.TextSize = 14
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.Text = "Resonance v2.9 | -- fps | -- ms | Player --/--"
label.Active = true
label.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 6)
corner.Parent = label

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(120, 140, 255)
stroke.Transparency = 0.35
stroke.Thickness = 1
stroke.Parent = label

-- Dragging
local dragging = false
local dragStart
local startPosition

label.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPosition = label.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement
		and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end

	local delta = input.Position - dragStart
	label.Position = UDim2.new(
		startPosition.X.Scale,
		startPosition.X.Offset + delta.X,
		startPosition.Y.Scale,
		startPosition.Y.Offset + delta.Y
	)
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

local frames = 0
local fps = 0
local lastFpsUpdate = os.clock()

RunService.RenderStepped:Connect(function()
	frames += 1
	local now = os.clock()
	if now - lastFpsUpdate >= 1 then
		fps = math.floor(frames / (now - lastFpsUpdate) + 0.5)
		frames = 0
		lastFpsUpdate = now
	end
end)

local pingItem = Stats.Network.ServerStatsItem["Data Ping"]

task.spawn(function()
	while gui.Parent do
		local ping = math.floor(pingItem:GetValue() + 0.5)
		label.Text = string.format(
			"Resonance v2.9 | %d fps | %d ms | Player %d/%d",
			fps,
			ping,
			#Players:GetPlayers(),
			Players.MaxPlayers
		)
		task.wait(0.5)
	end
end)
