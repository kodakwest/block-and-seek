# Codex Engineering Spec — Block & Seek Sprint 1: Core Loop

## Game: Block & Seek
**Platform:** Roblox Studio (Rojo 7.6.1 project)
**Phase:** Prototype / Sprint 1
**Engineer:** Codex

## Goal
Implement the core hide-and-seek gameplay loop in Luau: round state machine, player management, tag mechanic, procedural map generation, and basic HUD.

## Project Location
`/mnt/s/Projects/block-and-seek/block-and-seek/`

## Build Command
```bash
cd /mnt/s/Projects/block-and-seek/block-and-seek && ~/.local/bin/rojo build -o block-and-seek.rbxlx
```

## Context Files (read these first)
1. `GDD.md` — Full game design document with all constants, states, and constraints
2. `AGENTS.md` — Design conventions and project structure
3. `default.project.json` — Rojo manifest defining the project tree

## User Stories

### Story 1: Round State Machine
As the game server, I want a state machine that cycles through LOBBY → COUNTDOWN → SEEKING → ROUND_END so the round lifecycle is deterministic and enforceable.

**Acceptance Criteria:**
- [ ] ModuleScript `RoundManager.luau` in `src/server/` with full state machine
- [ ] States: LOBBY, COUNTDOWN, SEEKING, ROUND_END
- [ ] Each transition has a pre-condition check (no illegal transitions)
- [ ] On LOBBY: wait for 2+ players. Auto-transition to COUNTDOWN after 5s.
- [ ] On COUNTDOWN: start 30s HIDE_TIME timer. Freeze seeker character. Allow hiders to move.
- [ ] On SEEKING: release seeker. Start 120s SEEK_TIME timer. Enable tag detection.
- [ ] On ROUND_END: stop all movement. Display results for 10s INTERMISSION_TIME. Return to LOBBY.
- [ ] Use RunService.Heartbeat for the game loop, not while-wait loops
- [ ] Broadcast state changes via RemoteEvent to all clients

### Story 2: Player Manager
As the game server, I want to track players, select seekers, and manage jail so the round has clear roles and consequences.

**Acceptance Criteria:**
- [ ] ModuleScript `PlayerManager.luau` in `src/server/`
- [ ] Track all players in a dictionary: `{player: {role: "Seeker"|"Hider", status: "Alive"|"Tagged"|"Jailed", score: number}}`
- [ ] On COUNTDOWN entry: randomly select 1 player as Seeker. All others are Hiders.
- [ ] Seeker role: visible to all players via HUD
- [ ] Seeker selection: round-robin through all players (nobody gets It twice in a row until everyone has been It once)
- [ ] Tagged hiders: status → "Tagged", teleport to jail zone, disable movement
- [ ] Players who disconnect mid-round: removed from round state. If Seeker DCs, auto-select new Seeker from remaining hiders.
- [ ] Track scores per player across rounds within a session (no Datastore — in-memory only)

### Story 3: Tag Service
As the Seeker, I want to tag hiders by proximity so the core action of the game works.

**Acceptance Criteria:**
- [ ] ModuleScript `TagService.luau` in `src/server/`
- [ ] Server-authoritative: run tag check on Heartbeat (every ~0.1s)
- [ ] Tag distance: 5 studs (TAG_DISTANCE constant)
- [ ] Only Seekers can tag. Only Hiders can be tagged.
- [ ] Only alive Hiders can be tagged (no double-tag)
- [ ] On tag detection: fire TagPlayer(seeker, hider) → PlayerManager marks as tagged
- [ ] Visual feedback: client receives RemoteEvent, plays brief highlight effect on tagged player
- [ ] If multiple Seekers (future mode) or multiple Hiders in range, first registered tag wins per player per round

### Story 4: Procedural Map Builder
As the game, I want a new block-based map generated each round so hiding locations stay fresh.

**Acceptance Criteria:**
- [ ] ModuleScript `MapBuilder.luau` in `src/server/`
- [ ] Generate map on LOBBY → COUNTDOWN transition
- [ ] Map size: 100x100 studs (MAP_SIZE constant)
- [ ] Floor: anchored flat baseplate with green/grassy material
- [ ] Generate 8-15 hiding spot clusters (NUM_HIDING_SPOTS):
  - Wall segments: 10x5 stud walls, 3-5 per map
  - Block stacks: 3-5 stacked blocks (4x4x4 each), 2-4 per map
  - Tunnel/gap structures: 8x4 raised platform with 4-stud gap underneath, 2-3 per map
  - Elevated platforms: 6x6 platform at 6-stud height with ramps, 1-2 per map
- [ ] All map parts are anchored, can-collide, and colored in a warm palette
- [ ] Jail zone: 20x10x20 glass-walled box at map perimeter (Coordinate: -50, 5, -50)
- [ ] Spawn points: around map perimeter, minimum 10-stud clearance from any hiding structure
- [ ] Clear previous map before generating new one (delete all parts tagged with "MapPart")
- [ ] Use CollectionService to tag all generated parts for easy cleanup
- [ ] Validate: no spawn points overlap with structures

### Story 5: Client HUD
As a player, I want to see my role, the round timer, and remaining hiders so I know the game state at a glance.

**Acceptance Criteria:**
- [ ] `UIController.luau` in `src/client/`
- [ ] ScreenGui with the following elements:
  - **Timer**: Large centered countdown at top of screen
  - **Role Indicator**: "YOU ARE THE SEEKER!" (red background, large text) or "HIDER" (blue, smaller)
  - **Remaining Hiders**: "Hiders left: 7/9" text
  - **Round Status**: "Hide Phase" / "Seek Phase" indicator
  - **Score**: Simple "Score: 400" text
- [ ] All UI updates via RemoteEvent from server (don't trust client-side timing)
- [ ] Clean, readable, child-friendly design — large text, high contrast
- [ ] No inputs on HUD (pure display)

### Story 6: Player Controller (Client)
As a player, I want responsive controls and visual feedback for game events.

**Acceptance Criteria:**
- [ ] `PlayerController.luau` in `src/client/`
- [ ] On COUNTDOWN: hiders can move normally, seeker is frozen (character.Anchored = true, camera locked to spawn point)
- [ ] On SEEKING: seeker unfrozen, all players have normal movement
- [ ] On tag: brief screen flash effect for tagged player
- [ ] On round end: all characters anchored, camera zooms out for overview
- [ ] Default Roblox character movement (no custom movement code needed for v0)

## Files to Create

```
src/server/RoundManager.luau    — State machine
src/server/PlayerManager.luau   — Player tracking, seeker selection, jail
src/server/TagService.luau      — Tag detection
src/server/MapBuilder.luau      — Procedural map
src/client/UIController.luau    — HUD
src/client/PlayerController.luau — Client controls + effects
src/shared/Constants.luau       — All game constants
src/shared/Types.luau           — Shared type definitions
```

## Constants (from GDD — must live in Constants.luau)

```luau
-- Timing
HIDE_TIME = 30
SEEK_TIME = 120
INTERMISSION_TIME = 10

-- Players
MIN_PLAYERS = 2
MAX_PLAYERS = 10

-- Tagging
TAG_DISTANCE = 5

-- Map
MAP_SIZE = 100
NUM_HIDING_SPOTS_MIN = 8
NUM_HIDING_SPOTS_MAX = 15
JAIL_POSITION = Vector3.new(-50, 5, -50)
JAIL_SIZE = Vector3.new(20, 10, 20)

-- Scoring
POINTS_PER_TAG = 100
SURVIVAL_BONUS = 500
WIN_BONUS_SEEKER = 300
WIN_BONUS_HIDER = 200
LAST_HIDER_BONUS = 200
```

## Non-Goals
- No Datastore persistence (in-memory scores only)
- No sound effects or music
- No lobby UI beyond essential status
- No player customization
- No anti-cheat
- No mobile/touch controls
- No game passes or monetization
- No multiple map themes (single block theme)

## Build & Test
1. Run `~/.local/bin/rojo build -o block-and-seek.rbxlx`
2. Open `block-and-seek.rbxlx` in Roblox Studio (on Windows)
3. Test with Studio's built-in multiplayer test (Start > Test > Run 2+ clients)
4. Verify: round starts automatically with 2+ players
5. Verify: seeker/hider roles assigned
6. Verify: tag works via proximity
7. Verify: map generates with hiding spots
8. Verify: round ends and new round starts

## Delivery
After implementing, run the build command and verify it compiles without errors. Report:
1. What was built (files created/changed)
2. Known edge cases discovered during implementation
3. Build status (pass/fail)
4. Next logical step
