--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Types = require(ReplicatedStorage.Shared.Types)

type PlayerData = Types.PlayerData
type PlayerRole = Types.PlayerRole
type PlayerStatus = Types.PlayerStatus
type Winner = Types.Winner
type MapData = Types.MapData

type Callbacks = {
	onSeekerLost: (() -> ())?,
	onHidersCleared: (() -> ())?,
	onPlayerCountTooLow: (() -> ())?,
	onDataChanged: (() -> ())?,
}

local PlayerManager = {}

local playerData: { [Player]: PlayerData } = {}
local seekerCycle: { Player } = {}
local callbacks: Callbacks = {}
local mapData: MapData? = nil
local roundActive = false
local lastSeeker: Player? = nil

local function getCharacterRoot(player: Player): BasePart?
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

local function getHumanoid(player: Player): Humanoid?
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		return humanoid
	end
	return nil
end

local function setMovement(player: Player, enabled: boolean, walkSpeed: number?)
	local humanoid = getHumanoid(player)
	if humanoid then
		humanoid.WalkSpeed = if enabled then (walkSpeed or Constants.DEFAULT_WALK_SPEED) else 0
		humanoid.JumpPower = if enabled then Constants.DEFAULT_JUMP_POWER else 0
		humanoid.AutoRotate = enabled
	end

	local root = getCharacterRoot(player)
	if root then
		root.Anchored = not enabled
	end
end

local function teleportPlayer(player: Player, cframe: CFrame)
	local character = player.Character
	if not character then
		return
	end
	character:PivotTo(cframe)
end

local function notifyChanged()
	if callbacks.onDataChanged then
		callbacks.onDataChanged()
	end
end

local function refreshCycle()
	local currentPlayers = Players:GetPlayers()
	local currentSet: { [Player]: boolean } = {}
	for _, player in currentPlayers do
		currentSet[player] = true
	end

	for index = #seekerCycle, 1, -1 do
		if not currentSet[seekerCycle[index]] then
			table.remove(seekerCycle, index)
		end
	end
end

local function chooseSeeker(players: { Player }): Player?
	refreshCycle()

	local inCycle: { [Player]: boolean } = {}
	for _, player in seekerCycle do
		inCycle[player] = true
	end

	local candidates = {}
	for _, player in players do
		if not inCycle[player] and (player ~= lastSeeker or #players == 1) then
			table.insert(candidates, player)
		end
	end

	if #candidates == 0 then
		seekerCycle = {}
		for _, player in players do
			if player ~= lastSeeker or #players == 1 then
				table.insert(candidates, player)
			end
		end
	end

	if #candidates == 0 then
		return nil
	end

	local seeker = candidates[math.random(1, #candidates)]
	table.insert(seekerCycle, seeker)
	lastSeeker = seeker
	return seeker
end

local function ensureData(player: Player): PlayerData
	local existing = playerData[player]
	if existing then
		return existing
	end

	local data: PlayerData = {
		role = "Hider",
		status = "Alive",
		score = 0,
		tags = 0,
	}
	playerData[player] = data
	return data
end

local function bindPlayer(player: Player)
	ensureData(player)
	player.CharacterAdded:Connect(function()
		task.defer(function()
			PlayerManager.ApplyCharacterState(player)
		end)
	end)
end

function PlayerManager.Init(initialCallbacks: Callbacks)
	callbacks = initialCallbacks

	for _, player in Players:GetPlayers() do
		bindPlayer(player)
	end

	Players.PlayerAdded:Connect(function(player)
		bindPlayer(player)
		notifyChanged()
	end)

	Players.PlayerRemoving:Connect(function(player)
		local data = playerData[player]
		playerData[player] = nil

		if not roundActive then
			notifyChanged()
			return
		end

		if #Players:GetPlayers() - 1 < Constants.MIN_PLAYERS and callbacks.onPlayerCountTooLow then
			callbacks.onPlayerCountTooLow()
		elseif data and data.role == "Seeker" and callbacks.onSeekerLost then
			callbacks.onSeekerLost()
		elseif PlayerManager.GetAliveHiderCount() == 0 and callbacks.onHidersCleared then
			callbacks.onHidersCleared()
		end

		notifyChanged()
	end)
end

function PlayerManager.SetMapData(newMapData: MapData)
	mapData = newMapData
end

function PlayerManager.GetPlayerData(player: Player): PlayerData?
	return playerData[player]
end

function PlayerManager.GetAllData(): { [Player]: PlayerData }
	return playerData
end

function PlayerManager.GetScore(player: Player): number
	local data = ensureData(player)
	return data.score
end

function PlayerManager.GetRole(player: Player): PlayerRole?
	local data = playerData[player]
	return if data then data.role else nil
end

function PlayerManager.GetStatus(player: Player): PlayerStatus?
	local data = playerData[player]
	return if data then data.status else nil
end

function PlayerManager.GetAliveHiderCount(): number
	local count = 0
	for _, data in playerData do
		if data.role == "Hider" and data.status == "Alive" then
			count += 1
		end
	end
	return count
end

function PlayerManager.GetTotalHiderCount(): number
	local count = 0
	for _, data in playerData do
		if data.role == "Hider" then
			count += 1
		end
	end
	return count
end

function PlayerManager.GetSeekers(): { Player }
	local seekers = {}
	for player, data in playerData do
		if data.role == "Seeker" and data.status == "Alive" then
			table.insert(seekers, player)
		end
	end
	return seekers
end

function PlayerManager.GetAliveHiders(): { Player }
	local hiders = {}
	for player, data in playerData do
		if data.role == "Hider" and data.status == "Alive" then
			table.insert(hiders, player)
		end
	end
	return hiders
end

function PlayerManager.AssignRoundRoles(): Player?
	local players = Players:GetPlayers()
	if #players < Constants.MIN_PLAYERS then
		return nil
	end

	local seeker = chooseSeeker(players)
	if not seeker then
		return nil
	end

	for index, player in players do
		local data = ensureData(player)
		data.role = if player == seeker then "Seeker" else "Hider"
		data.status = "Alive"
		data.tags = 0

		if mapData and mapData.spawnCFrames[index] then
			teleportPlayer(player, mapData.spawnCFrames[index])
		end
	end

	notifyChanged()
	return seeker
end

function PlayerManager.SelectReplacementSeeker(): Player?
	local candidates = PlayerManager.GetAliveHiders()
	if #candidates == 0 then
		return nil
	end

	local seeker = chooseSeeker(candidates)
	if not seeker then
		seeker = candidates[1]
	end

	local data = ensureData(seeker)
	data.role = "Seeker"
	data.status = "Alive"
	data.tags = 0
	setMovement(seeker, true, Constants.SEEKER_WALK_SPEED)
	notifyChanged()
	return seeker
end

function PlayerManager.StartRound()
	roundActive = true
end

function PlayerManager.EndRound(winner: Winner)
	roundActive = false

	local aliveHiders = PlayerManager.GetAliveHiders()
	if winner == "Seeker" then
		for _, seeker in PlayerManager.GetSeekers() do
			ensureData(seeker).score += Constants.WIN_BONUS_SEEKER
		end
	elseif winner == "Hiders" then
		for _, hider in aliveHiders do
			local data = ensureData(hider)
			data.score += Constants.WIN_BONUS_HIDER + Constants.SURVIVAL_BONUS
		end
	end

	if #aliveHiders == 1 then
		ensureData(aliveHiders[1]).score += Constants.LAST_HIDER_BONUS
	end

	PlayerManager.SetAllMovement(false)
	notifyChanged()
end

function PlayerManager.SetCountdownMovement()
	for player, data in playerData do
		if data.role == "Seeker" then
			setMovement(player, false)
		else
			setMovement(player, true, Constants.HIDER_WALK_SPEED)
		end
	end
end

function PlayerManager.SetSeekingMovement()
	for player, data in playerData do
		if data.status == "Alive" then
			local speed = if data.role == "Seeker" then Constants.SEEKER_WALK_SPEED else Constants.HIDER_WALK_SPEED
			setMovement(player, true, speed)
		else
			setMovement(player, false)
		end
	end
end

function PlayerManager.SetAllMovement(enabled: boolean)
	for player, data in playerData do
		if enabled then
			local speed = if data.role == "Seeker" then Constants.SEEKER_WALK_SPEED else Constants.HIDER_WALK_SPEED
			setMovement(player, true, speed)
		elseif data.status == "Alive" then
			local speed = if data.role == "Seeker" then Constants.SEEKER_WALK_SPEED else Constants.HIDER_WALK_SPEED
			setMovement(player, enabled, speed)
		else
			setMovement(player, false)
		end
	end
end

function PlayerManager.TagPlayer(seeker: Player, hider: Player): boolean
	local seekerData = playerData[seeker]
	local hiderData = playerData[hider]
	if not seekerData or not hiderData then
		return false
	end
	if seekerData.role ~= "Seeker" or seekerData.status ~= "Alive" then
		return false
	end
	if hiderData.role ~= "Hider" or hiderData.status ~= "Alive" then
		return false
	end

	hiderData.status = "Tagged"
	seekerData.score += Constants.POINTS_PER_TAG
	seekerData.tags += 1

	if PlayerManager.GetAliveHiderCount() == 0 then
		seekerData.score += Constants.LAST_HIDER_BONUS
	end

	if mapData then
		teleportPlayer(hider, mapData.jailCFrame)
	end
	hiderData.status = "Jailed"
	setMovement(hider, false)

	if PlayerManager.GetAliveHiderCount() == 0 and callbacks.onHidersCleared then
		callbacks.onHidersCleared()
	end

	notifyChanged()
	return true
end

function PlayerManager.ApplyCharacterState(player: Player)
	local data = playerData[player]
	if not data then
		return
	end

	if not roundActive then
		setMovement(player, true, Constants.DEFAULT_WALK_SPEED)
		return
	end

	if data.status == "Jailed" then
		if mapData then
			teleportPlayer(player, mapData.jailCFrame)
		end
		setMovement(player, false)
	elseif data.role == "Seeker" then
		setMovement(player, true, Constants.SEEKER_WALK_SPEED)
	else
		setMovement(player, true, Constants.HIDER_WALK_SPEED)
	end
end

return PlayerManager
