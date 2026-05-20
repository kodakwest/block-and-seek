--!strict

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local TagService = {}

local playerManager = nil :: any
local tagEvent: RemoteEvent? = nil
local enabled = false
local accumulator = 0

local function getRoot(player: Player): BasePart?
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

local function checkTags()
	if not playerManager then
		return
	end

	for _, seeker in playerManager.GetSeekers() do
		local seekerRoot = getRoot(seeker)
		if not seekerRoot then
			continue
		end

		for _, hider in playerManager.GetAliveHiders() do
			local hiderRoot = getRoot(hider)
			if not hiderRoot then
				continue
			end

			if (seekerRoot.Position - hiderRoot.Position).Magnitude <= Constants.TAG_DISTANCE then
				local tagged = playerManager.TagPlayer(seeker, hider)
				if tagged and tagEvent then
					tagEvent:FireAllClients(seeker.UserId, hider.UserId)
				end
			end
		end
	end
end

function TagService.Init(manager: any, remotes: Folder)
	playerManager = manager
	tagEvent = remotes:WaitForChild("TagFeedback") :: RemoteEvent

	RunService.Heartbeat:Connect(function(deltaTime)
		if not enabled then
			return
		end

		accumulator += deltaTime
		if accumulator < Constants.TAG_CHECK_INTERVAL then
			return
		end

		accumulator = 0
		checkTags()
	end)
end

function TagService.SetEnabled(isEnabled: boolean)
	enabled = isEnabled
	accumulator = 0
end

return TagService
