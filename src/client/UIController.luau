--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)

type HudPayload = Types.HudPayload

local UIController = {}

local player = Players.LocalPlayer
local gui: ScreenGui
local timerLabel: TextLabel
local roleLabel: TextLabel
local hidersLabel: TextLabel
local statusLabel: TextLabel
local scoreLabel: TextLabel

local function makeTextLabel(name: string, parent: Instance, size: UDim2, position: UDim2, textSize: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundColor3 = color
	label.BackgroundTransparency = 0.08
	label.BorderSizePixel = 0
	label.Size = size
	label.Position = position
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.6
	label.TextScaled = false
	label.TextSize = textSize
	label.TextWrapped = true
	label.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = label

	return label
end

local function formatTimer(seconds: number): string
	local minutes = math.floor(seconds / 60)
	local remaining = seconds % 60
	return string.format("%d:%02d", minutes, remaining)
end

local function setupGui()
	gui = Instance.new("ScreenGui")
	gui.Name = "BlockAndSeekHUD"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	timerLabel = makeTextLabel("Timer", gui, UDim2.fromOffset(180, 58), UDim2.new(0.5, -90, 0, 18), 36, Color3.fromRGB(255, 143, 83))
	roleLabel = makeTextLabel("RoleIndicator", gui, UDim2.fromOffset(280, 56), UDim2.new(0.5, -140, 0, 84), 26, Color3.fromRGB(74, 151, 255))
	statusLabel = makeTextLabel("RoundStatus", gui, UDim2.fromOffset(220, 40), UDim2.new(0.5, -110, 0, 146), 20, Color3.fromRGB(255, 194, 87))
	hidersLabel = makeTextLabel("RemainingHiders", gui, UDim2.fromOffset(210, 40), UDim2.new(0, 18, 0, 18), 20, Color3.fromRGB(68, 176, 127))
	scoreLabel = makeTextLabel("Score", gui, UDim2.fromOffset(170, 40), UDim2.new(1, -188, 0, 18), 20, Color3.fromRGB(116, 205, 255))
end

local function update(payload: HudPayload)
	timerLabel.Text = formatTimer(payload.timer)
	hidersLabel.Text = `Hiders left: {payload.hidersLeft}/{payload.hidersTotal}`
	scoreLabel.Text = `Score: {payload.score}`
	statusLabel.Text = payload.message or payload.state

	if payload.state == "LOBBY" then
		roleLabel.Text = "WAITING FOR PLAYERS"
		roleLabel.BackgroundColor3 = Color3.fromRGB(255, 194, 87)
	elseif payload.state == "ROUND_END" then
		roleLabel.Text = if payload.winner == "Seeker" then "SEEKER WINS!" elseif payload.winner == "Hiders" then "HIDERS WIN!" else "ROUND ENDED"
		roleLabel.BackgroundColor3 = Color3.fromRGB(255, 143, 83)
	elseif payload.role == "Seeker" then
		roleLabel.Text = "YOU ARE THE SEEKER!"
		roleLabel.TextSize = 24
		roleLabel.BackgroundColor3 = Color3.fromRGB(230, 74, 74)
	else
		roleLabel.Text = "HIDER"
		roleLabel.TextSize = 28
		roleLabel.BackgroundColor3 = Color3.fromRGB(74, 151, 255)
	end
end

function UIController.Start()
	setupGui()

	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local hudUpdate = remotes:WaitForChild("HUDUpdate") :: RemoteEvent
	hudUpdate.OnClientEvent:Connect(function(payload: HudPayload)
		update(payload)
	end)
end

return UIController
