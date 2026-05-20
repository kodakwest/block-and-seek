--!strict

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Types = require(ReplicatedStorage.Shared.Types)

local MAP_TAG = "MapPart"
local STRUCTURE_TAG = "HidingStructure"

local MapBuilder = {}

local rng = Random.new()
local warmColors = {
	Color3.fromRGB(255, 194, 87),
	Color3.fromRGB(255, 143, 83),
	Color3.fromRGB(116, 205, 255),
	Color3.fromRGB(137, 219, 116),
	Color3.fromRGB(242, 214, 116),
}

local function tagPart(part: Instance, isStructure: boolean?)
	CollectionService:AddTag(part, MAP_TAG)
	if isStructure then
		CollectionService:AddTag(part, STRUCTURE_TAG)
	end
end

local function makePart(name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material, parent: Instance, isStructure: boolean?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = true
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	tagPart(part, isStructure)
	return part
end

local function getFolder(): Folder
	local existing = Workspace:FindFirstChild("GeneratedMap")
	if existing and existing:IsA("Folder") then
		return existing
	end

	local folder = Instance.new("Folder")
	folder.Name = "GeneratedMap"
	folder.Parent = Workspace
	return folder
end

local function getRandomColor(): Color3
	return warmColors[rng:NextInteger(1, #warmColors)]
end

local function isClear(position: Vector3, occupied: { Vector3 }, clearance: number): boolean
	for _, other in occupied do
		if (Vector3.new(position.X, 0, position.Z) - Vector3.new(other.X, 0, other.Z)).Magnitude < clearance then
			return false
		end
	end
	return true
end

local function randomArenaPosition(occupied: { Vector3 }, clearance: number): Vector3
	local half = Constants.MAP_SIZE / 2 - 12
	for _ = 1, 80 do
		local position = Vector3.new(rng:NextNumber(-half, half), 0, rng:NextNumber(-half, half))
		if isClear(position, occupied, clearance) then
			table.insert(occupied, position)
			return position
		end
	end

	local fallback = Vector3.new(rng:NextNumber(-half, half), 0, rng:NextNumber(-half, half))
	table.insert(occupied, fallback)
	return fallback
end

local function addWallCluster(parent: Instance, center: Vector3)
	local count = rng:NextInteger(3, 5)
	for index = 1, count do
		local horizontal = rng:NextInteger(1, 2) == 1
		local offset = Vector3.new((index - math.ceil(count / 2)) * 6, 2.5, rng:NextNumber(-4, 4))
		local size = horizontal and Vector3.new(10, 5, 2) or Vector3.new(2, 5, 10)
		makePart("WallSegment", size, CFrame.new(center + offset), getRandomColor(), Enum.Material.SmoothPlastic, parent, true)
	end
end

local function addBlockStack(parent: Instance, center: Vector3)
	local count = rng:NextInteger(3, 5)
	for index = 1, count do
		local offset = Vector3.new(rng:NextNumber(-3, 3), 2 + ((index - 1) * 4), rng:NextNumber(-3, 3))
		makePart("BlockStack", Vector3.new(4, 4, 4), CFrame.new(center + offset), getRandomColor(), Enum.Material.Plastic, parent, true)
	end
end

local function addTunnel(parent: Instance, center: Vector3)
	makePart("TunnelPlatform", Vector3.new(8, 1, 8), CFrame.new(center + Vector3.new(0, 4.5, 0)), getRandomColor(), Enum.Material.WoodPlanks, parent, true)
	makePart("TunnelLeg", Vector3.new(1, 4, 1), CFrame.new(center + Vector3.new(-3.5, 2, -3.5)), getRandomColor(), Enum.Material.WoodPlanks, parent, true)
	makePart("TunnelLeg", Vector3.new(1, 4, 1), CFrame.new(center + Vector3.new(3.5, 2, -3.5)), getRandomColor(), Enum.Material.WoodPlanks, parent, true)
	makePart("TunnelLeg", Vector3.new(1, 4, 1), CFrame.new(center + Vector3.new(-3.5, 2, 3.5)), getRandomColor(), Enum.Material.WoodPlanks, parent, true)
	makePart("TunnelLeg", Vector3.new(1, 4, 1), CFrame.new(center + Vector3.new(3.5, 2, 3.5)), getRandomColor(), Enum.Material.WoodPlanks, parent, true)
end

local function addElevatedPlatform(parent: Instance, center: Vector3)
	makePart("ElevatedPlatform", Vector3.new(6, 1, 6), CFrame.new(center + Vector3.new(0, 6, 0)), getRandomColor(), Enum.Material.WoodPlanks, parent, true)
	makePart("Ramp", Vector3.new(8, 1, 4), CFrame.new(center + Vector3.new(0, 3, 6)) * CFrame.Angles(math.rad(28), 0, 0), Color3.fromRGB(184, 119, 66), Enum.Material.WoodPlanks, parent, true)
end

local function createJail(parent: Instance): CFrame
	local jailCenter = Constants.JAIL_POSITION
	local jailSize = Constants.JAIL_SIZE
	local floorY = jailCenter.Y - (jailSize.Y / 2)

	makePart("JailFloor", Vector3.new(jailSize.X, 1, jailSize.Z), CFrame.new(jailCenter.X, floorY, jailCenter.Z), Color3.fromRGB(255, 231, 144), Enum.Material.SmoothPlastic, parent, false)

	local wallColor = Color3.fromRGB(165, 220, 255)
	local walls = {
		{ Vector3.new(jailSize.X, jailSize.Y, 1), Vector3.new(0, 0, jailSize.Z / 2) },
		{ Vector3.new(jailSize.X, jailSize.Y, 1), Vector3.new(0, 0, -jailSize.Z / 2) },
		{ Vector3.new(1, jailSize.Y, jailSize.Z), Vector3.new(jailSize.X / 2, 0, 0) },
		{ Vector3.new(1, jailSize.Y, jailSize.Z), Vector3.new(-jailSize.X / 2, 0, 0) },
	}

	for _, wall in walls do
		local part = makePart("JailGlass", wall[1] :: Vector3, CFrame.new(jailCenter + (wall[2] :: Vector3)), wallColor, Enum.Material.Glass, parent, false)
		part.Transparency = 0.35
	end

	return CFrame.new(jailCenter + Vector3.new(0, 1, 0))
end

local function createSpawns(parent: Instance): { CFrame }
	local spawnCFrames = {}
	local half = Constants.MAP_SIZE / 2 - 8
	local positions = {
		Vector3.new(0, 3, half),
		Vector3.new(half, 3, 0),
		Vector3.new(0, 3, -half),
		Vector3.new(-half, 3, 0),
		Vector3.new(half, 3, half),
		Vector3.new(-half, 3, half),
		Vector3.new(half, 3, -half),
		Vector3.new(-half, 3, -half),
		Vector3.new(half / 2, 3, half),
		Vector3.new(-half / 2, 3, -half),
	}

	for index, position in positions do
		local spawn = Instance.new("SpawnLocation")
		spawn.Name = `RoundSpawn{index}`
		spawn.Anchored = true
		spawn.CanCollide = true
		spawn.Neutral = true
		spawn.Enabled = true
		spawn.Size = Vector3.new(6, 1, 6)
		spawn.CFrame = CFrame.new(position)
		spawn.Color = Color3.fromRGB(116, 205, 255)
		spawn.Material = Enum.Material.SmoothPlastic
		spawn.Parent = parent
		tagPart(spawn, false)
		table.insert(spawnCFrames, CFrame.new(position + Vector3.new(0, 3, 0)))
	end

	return spawnCFrames
end

function MapBuilder.Clear()
	for _, instance in CollectionService:GetTagged(MAP_TAG) do
		instance:Destroy()
	end
end

function MapBuilder.Generate(): Types.MapData
	MapBuilder.Clear()

	local folder = getFolder()
	folder:ClearAllChildren()

	makePart("ArenaFloor", Vector3.new(Constants.MAP_SIZE, 1, Constants.MAP_SIZE), CFrame.new(0, -0.5, 0), Color3.fromRGB(116, 194, 83), Enum.Material.Grass, folder, false)

	local spawnCFrames = createSpawns(folder)
	local jailCFrame = createJail(folder)

	local occupied = {}
	for _, spawnCFrame in spawnCFrames do
		table.insert(occupied, spawnCFrame.Position)
	end
	table.insert(occupied, Constants.JAIL_POSITION)

	local wallClusters = rng:NextInteger(3, 5)
	local blockStacks = rng:NextInteger(2, 4)
	local tunnels = rng:NextInteger(2, 3)
	local platforms = rng:NextInteger(1, 2)
	local total = wallClusters + blockStacks + tunnels + platforms
	local target = rng:NextInteger(Constants.NUM_HIDING_SPOTS_MIN, Constants.NUM_HIDING_SPOTS_MAX)
	local extraStacks = math.max(0, target - total)

	for _ = 1, wallClusters do
		addWallCluster(folder, randomArenaPosition(occupied, Constants.SPAWN_CLEARANCE + 10))
	end
	for _ = 1, blockStacks + extraStacks do
		addBlockStack(folder, randomArenaPosition(occupied, Constants.SPAWN_CLEARANCE + 8))
	end
	for _ = 1, tunnels do
		addTunnel(folder, randomArenaPosition(occupied, Constants.SPAWN_CLEARANCE + 8))
	end
	for _ = 1, platforms do
		addElevatedPlatform(folder, randomArenaPosition(occupied, Constants.SPAWN_CLEARANCE + 10))
	end

	return {
		spawnCFrames = spawnCFrames,
		jailCFrame = jailCFrame,
	}
end

return MapBuilder
