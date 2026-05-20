--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Types = require(ReplicatedStorage.Shared.Types)

local MapBuilder = require(script.Parent.MapBuilder)
local PlayerManager = require(script.Parent.PlayerManager)
local TagService = require(script.Parent.TagService)

type RoundState = Types.RoundState
type Winner = Types.Winner
type HudPayload = Types.HudPayload

local RoundManager = {}

local remotes: Folder
local roundStateChanged: RemoteEvent
local hudUpdate: RemoteEvent
local playerControl: RemoteEvent

local currentState: RoundState = "LOBBY"
local timer = 0
local winner: Winner = "None"
local started = false
local transitionLocked = false
local lastHudSecond = -1

local stateLabels: { [RoundState]: string } = {
	LOBBY = "Waiting for players",
	COUNTDOWN = "Hide Phase",
	SEEKING = "Seek Phase",
	ROUND_END = "Round Over",
}

local function ensureRemote(name: string): RemoteEvent
	local existing = remotes:FindFirstChild(name)
	if existing and existing:IsA("RemoteEvent") then
		return existing
	end

	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = remotes
	return remote
end

local function ensureRemotes(): Folder
	local existing = ReplicatedStorage:FindFirstChild("Remotes")
	if existing and existing:IsA("Folder") then
		return existing
	end

	local folder = Instance.new("Folder")
	folder.Name = "Remotes"
	folder.Parent = ReplicatedStorage
	return folder
end

local function getPlayerCount(): number
	return #Players:GetPlayers()
end

local function buildHudPayload(player: Player): HudPayload
	return {
		state = currentState,
		timer = math.max(0, math.ceil(timer)),
		role = PlayerManager.GetRole(player),
		status = PlayerManager.GetStatus(player),
		score = PlayerManager.GetScore(player),
		hidersLeft = PlayerManager.GetAliveHiderCount(),
		hidersTotal = PlayerManager.GetTotalHiderCount(),
		message = stateLabels[currentState],
		winner = winner,
	}
end

local function broadcastHud()
	lastHudSecond = math.max(0, math.ceil(timer))
	for _, player in Players:GetPlayers() do
		hudUpdate:FireClient(player, buildHudPayload(player))
	end
end

local function broadcastHudIfTimerChanged()
	local currentSecond = math.max(0, math.ceil(timer))
	if currentSecond == lastHudSecond then
		return
	end
	broadcastHud()
end

local function broadcastState()
	roundStateChanged:FireAllClients(currentState, math.max(0, math.ceil(timer)), winner)
	broadcastHud()
end

local function fireControls(mode: string)
	for _, player in Players:GetPlayers() do
		playerControl:FireClient(player, mode, PlayerManager.GetRole(player), PlayerManager.GetStatus(player))
	end
end

local function canTransition(fromState: RoundState, toState: RoundState): boolean
	if currentState ~= fromState then
		return false
	end

	if fromState == "LOBBY" and toState == "COUNTDOWN" then
		return getPlayerCount() >= Constants.MIN_PLAYERS and timer <= 0
	elseif fromState == "COUNTDOWN" and toState == "SEEKING" then
		return getPlayerCount() >= Constants.MIN_PLAYERS and #PlayerManager.GetSeekers() > 0 and timer <= 0
	elseif fromState == "SEEKING" and toState == "ROUND_END" then
		return winner == "Seeker" or winner == "Hiders" or getPlayerCount() < Constants.MIN_PLAYERS
	elseif fromState == "ROUND_END" and toState == "LOBBY" then
		return timer <= 0
	end

	return false
end

local function enterLobby()
	currentState = "LOBBY"
	timer = 0
	winner = "None"
	TagService.SetEnabled(false)
	PlayerManager.SetAllMovement(true)
	fireControls("LOBBY")
	broadcastState()
end

local function enterCountdown()
	if transitionLocked or not canTransition("LOBBY", "COUNTDOWN") then
		return
	end
	transitionLocked = true

	local mapData = MapBuilder.Generate()
	PlayerManager.SetMapData(mapData)
	local seeker = PlayerManager.AssignRoundRoles()
	if not seeker then
		transitionLocked = false
		enterLobby()
		return
	end

	PlayerManager.StartRound()
	currentState = "COUNTDOWN"
	timer = Constants.HIDE_TIME
	winner = "None"
	TagService.SetEnabled(false)
	PlayerManager.SetCountdownMovement()
	fireControls("COUNTDOWN")
	broadcastState()

	transitionLocked = false
end

local function enterSeeking()
	if transitionLocked or not canTransition("COUNTDOWN", "SEEKING") then
		return
	end
	transitionLocked = true

	currentState = "SEEKING"
	timer = Constants.SEEK_TIME
	winner = "None"
	PlayerManager.SetSeekingMovement()
	TagService.SetEnabled(true)
	fireControls("SEEKING")
	broadcastState()

	transitionLocked = false
end

local function enterRoundEnd(roundWinner: Winner)
	if transitionLocked or currentState ~= "SEEKING" then
		return
	end
	transitionLocked = true

	winner = roundWinner
	if not canTransition("SEEKING", "ROUND_END") then
		transitionLocked = false
		return
	end

	currentState = "ROUND_END"
	timer = Constants.INTERMISSION_TIME
	TagService.SetEnabled(false)
	PlayerManager.EndRound(winner)
	fireControls("ROUND_END")
	broadcastState()

	transitionLocked = false
end

local function updateLobby(deltaTime: number)
	if getPlayerCount() < Constants.MIN_PLAYERS then
		timer = 0
		broadcastHudIfTimerChanged()
		return
	end

	if timer <= 0 then
		timer = Constants.LOBBY_COUNTDOWN_TIME
		broadcastState()
		return
	end

	timer -= deltaTime
	if timer <= 0 then
		enterCountdown()
	end
end

local function updateCountdown(deltaTime: number)
	if getPlayerCount() < Constants.MIN_PLAYERS then
		enterLobby()
		return
	end

	timer -= deltaTime
	if timer <= 0 then
		enterSeeking()
	else
		broadcastHudIfTimerChanged()
	end
end

local function updateSeeking(deltaTime: number)
	if getPlayerCount() < Constants.MIN_PLAYERS then
		enterRoundEnd("None")
		return
	end

	if PlayerManager.GetAliveHiderCount() <= 0 then
		enterRoundEnd("Seeker")
		return
	end

	timer -= deltaTime
	if timer <= 0 then
		enterRoundEnd("Hiders")
	else
		broadcastHudIfTimerChanged()
	end
end

local function updateRoundEnd(deltaTime: number)
	timer -= deltaTime
	if timer <= 0 and canTransition("ROUND_END", "LOBBY") then
		enterLobby()
	else
		broadcastHudIfTimerChanged()
	end
end

function RoundManager.Start()
	if started then
		return
	end
	started = true

	remotes = ensureRemotes()
	roundStateChanged = ensureRemote("RoundStateChanged")
	hudUpdate = ensureRemote("HUDUpdate")
	playerControl = ensureRemote("PlayerControl")
	ensureRemote("TagFeedback")

	PlayerManager.Init({
		onSeekerLost = function()
			if currentState == "COUNTDOWN" or currentState == "SEEKING" then
				local replacement = PlayerManager.SelectReplacementSeeker()
				if not replacement then
					enterRoundEnd("Hiders")
				else
					if currentState == "COUNTDOWN" then
						PlayerManager.SetCountdownMovement()
					else
						PlayerManager.SetSeekingMovement()
					end
					fireControls(currentState)
					broadcastState()
				end
			end
		end,
		onHidersCleared = function()
			if currentState == "SEEKING" then
				enterRoundEnd("Seeker")
			end
		end,
		onPlayerCountTooLow = function()
			if currentState == "COUNTDOWN" then
				enterLobby()
			elseif currentState == "SEEKING" then
				enterRoundEnd("None")
			end
		end,
		onDataChanged = function()
			broadcastHud()
		end,
	})

	TagService.Init(PlayerManager, remotes)
	enterLobby()

	RunService.Heartbeat:Connect(function(deltaTime)
		if currentState == "LOBBY" then
			updateLobby(deltaTime)
		elseif currentState == "COUNTDOWN" then
			updateCountdown(deltaTime)
		elseif currentState == "SEEKING" then
			updateSeeking(deltaTime)
		elseif currentState == "ROUND_END" then
			updateRoundEnd(deltaTime)
		end
	end)
end

return RoundManager
