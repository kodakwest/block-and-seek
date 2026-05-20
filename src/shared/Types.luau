--!strict

export type RoundState = "LOBBY" | "COUNTDOWN" | "SEEKING" | "ROUND_END"
export type PlayerRole = "Seeker" | "Hider"
export type PlayerStatus = "Alive" | "Tagged" | "Jailed"
export type Winner = "Seeker" | "Hiders" | "None"

export type PlayerData = {
	role: PlayerRole,
	status: PlayerStatus,
	score: number,
	tags: number,
}

export type HudPayload = {
	state: RoundState,
	timer: number,
	role: PlayerRole?,
	status: PlayerStatus?,
	score: number,
	hidersLeft: number,
	hidersTotal: number,
	message: string?,
	winner: Winner?,
}

export type MapData = {
	spawnCFrames: { CFrame },
	jailCFrame: CFrame,
}

return {}
