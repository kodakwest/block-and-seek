--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Types = require(ReplicatedStorage.Shared.Types)

type PlayerRole = Types.PlayerRole
type PlayerStatus = Types.PlayerStatus

local PlayerController = {}

local player = Players.LocalPlayer
local flashGui: ScreenGui? = nil

local function getRoot(): BasePart?
	local character = player.Character
	if not character then
		return nil
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function setLocalAnchored(anchored: boolean)
	local root = getRoot()
	if root then
		root.Anchored = anchored
	end
end

local function resetCamera()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	camera.CameraType = Enum.CameraType.Custom
	camera.CameraSubject = player.Character and player.Character:FindFirstChildOfClass("Humanoid") or nil
end

local function lockCameraToSpawn()
	local camera = Workspace.CurrentCamera
	local root = getRoot()
	if not camera or not root then
		return
	end

	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.new(root.Position + Vector3.new(0, 16, 18), root.Position)
end

local function overviewCamera()
	local camera = Workspace.CurrentCamera
	local root = getRoot()
	if not camera or not root then
		return
	end

	camera.CameraType = Enum.CameraType.Scriptable
	local target = CFrame.new(root.Position + Vector3.new(0, 46, 42), root.Position)
	TweenService:Create(camera, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = target }):Play()
end

local function ensureFlashGui(): Frame
	if not flashGui then
		flashGui = Instance.new("ScreenGui")
		flashGui.Name = "TagFlash"
		flashGui.IgnoreGuiInset = true
		flashGui.ResetOnSpawn = false
		flashGui.Parent = player:WaitForChild("PlayerGui")
	end

	local frame = flashGui:FindFirstChild("Flash")
	if frame and frame:IsA("Frame") then
		return frame
	end

	local newFrame = Instance.new("Frame")
	newFrame.Name = "Flash"
	newFrame.Size = UDim2.fromScale(1, 1)
	newFrame.BackgroundColor3 = Color3.fromRGB(255, 82, 82)
	newFrame.BackgroundTransparency = 1
	newFrame.BorderSizePixel = 0
	newFrame.Parent = flashGui
	return newFrame
end

local function playTagFlash()
	local frame = ensureFlashGui()
	frame.BackgroundTransparency = 0.35
	TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
end

local function applyControlMode(mode: string, role: PlayerRole?, status: PlayerStatus?)
	if mode == "COUNTDOWN" and role == "Seeker" then
		setLocalAnchored(true)
		lockCameraToSpawn()
	elseif mode == "ROUND_END" then
		setLocalAnchored(true)
		overviewCamera()
	elseif status == "Jailed" then
		setLocalAnchored(true)
		resetCamera()
	else
		setLocalAnchored(false)
		resetCamera()
	end
end

function PlayerController.Start()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local playerControl = remotes:WaitForChild("PlayerControl") :: RemoteEvent
	local tagFeedback = remotes:WaitForChild("TagFeedback") :: RemoteEvent

	playerControl.OnClientEvent:Connect(function(mode: string, role: PlayerRole?, status: PlayerStatus?)
		applyControlMode(mode, role, status)
	end)

	tagFeedback.OnClientEvent:Connect(function(_seekerUserId: number, hiderUserId: number)
		if hiderUserId == player.UserId then
			playTagFlash()
		end
	end)

	player.CharacterAdded:Connect(function()
		task.defer(resetCamera)
	end)
end

return PlayerController
