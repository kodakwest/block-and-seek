---
title: "Block & Seek — Game Design Document"
artifact_type: RAG_Vector_Graph_Seed
source_context: Created by TARS as PM for Block & Seek POC. Roblox Studio hide and seek game. May 20, 2026.
domain: Game Development; Roblox Studio; Roblox Game Design
systems: Roblox Studio; Rojo 7.6.1; Luau; Roblox DataModel; Roblox Physics
primary_entities: Block & Seek; Hide and Seek Game; Round Manager; State Machine; Tag Mechanic; Map Generation; Player Scoring
last_updated: 2026-05-20
status: active
---

# Block & Seek — Game Design Document

> **Elevator Pitch:** Block & Seek is a Roblox multiplayer hide-and-seek game where one player is "It" and must find all hiders within a time limit. The twist: every round, the hiding map is procedurally generated from block structures, so no two rounds play the same.

---

## 1. Core Gameplay Loop

```
┌──────────────┐   ┌──────────────┐   ┌──────────────┐   ┌──────────────┐
│ Join Round   │ → │ Hide/Seek    │ → │ Tag/Evade    │ → │ Score + Next │
└──────────────┘   └──────────────┘   └──────────────┘   └──────────────┘
```

**One round (be specific):**
1. Players are in lobby. Round starts automatically with 2+ players.
2. One player is randomly selected as **The Seeker (It)**.
3. **Hide Phase (30s):** Hiders scatter and hide. Seeker is frozen with a blindfold overlay.
4. **Seek Phase (120s):** Seeker is released. Hiders run, hide, and evade. Seeker tags hiders by touching them.
5. Tagged hiders are sent to **Jail** (spectator area) or eliminated.
6. Round ends when: all hiders tagged (Seeker wins) OR time expires (Hiders win).
7. Last hider standing gets bonus points. New round, new Seeker.

---

## 2. State Machine

| From | To | Trigger | Pre-condition |
|------|----|---------|---------------|
| LOBBY | COUNTDOWN | 2+ players joined | Round timer > 0 |
| COUNTDOWN | SEEKING | Hide timer expires | Seeker still frozen |
| SEEKING | ROUND_END | All hiders tagged OR time expires | Valid winner identified |
| SEEKING | COUNTDOWN | (not applicable — no mid-round pauses) | — |
| ROUND_END | LOBBY | 10s intermission | Scores recorded |
| ANY | GAME_OVER | X rounds completed | Final scores calculated |
| GAME_OVER | LOBBY | Players vote "Play Again" | Majority vote |

**State enforcement:** Every transition MUST have a pre-condition check. No undefined states. Server-authoritative state machine in a ModuleScript.

---

## 3. Game Modes (v0 scope: Single Round Mode)

| Mode | Description | Player Count | Priority |
|------|-------------|-------------|----------|
| **Single Round** | One round of hide & seek, then game over | 2-10 | v0 MVP |
| Multi-round | Best of 3/5/7 rounds with persistent score | 2-10 | v1 |
| Free for All | Everyone is seeker, last to tag wins | 4-10 | v2 |

---

## 4. Technical Architecture

### Rojo Project Layout

```
default.project.json          # Rojo project manifest
src/
├── server/
│   ├── RoundManager.luau     # State machine, round lifecycle
│   ├── PlayerManager.luau    # Player tracking, seeker selection, jail
│   ├── TagService.luau       # Server-authoritative tag detection
│   └── MapBuilder.luau       # Procedural map generation
├── client/
│   ├── UIController.luau     # HUD, round status, timer display
│   └── PlayerController.luau # Local input, camera effects, tag feedback
└── shared/
    ├── Constants.luau        # Game config values, timing, scoring
    └── Types.luau            # Shared type definitions
```

### Roblox Services Used

| Service | Purpose |
|---------|---------|
| Players | Tracking joins/leaves, character management |
| ReplicatedStorage | Shared modules, remote events/functions |
| ServerScriptService | Server-side game logic |
| StarterPlayerScripts | Client-side controllers |
| RunService | Heartbeat-driven game loop |
| CollectionService | Tagging game objects (hiding spots, jail zones) |

### Networking Pattern

- **Server-authoritative**: All game state on server. Client only sends movement/input.
- **RemoteEvents**: Round state changes, tag events, score updates
- **RemoteFunctions**: Client requests (if needed)
- **FilteringEnabled**: ON (enforced by Roblox, but explicit in project.json)

---

## 5. MVP Scope (v0)

### Required for v0
- [x] Project structure with Rojo
- [ ] Round state machine (LOBBY → COUNTDOWN → SEEKING → ROUND_END)
- [ ] Random seeker selection each round
- [ ] Hide phase with countdown timer
- [ ] Seek phase with seek/release mechanic
- [ ] Tag detection (proximity-based, server-authoritative)
- [ ] Jail system for tagged hiders
- [ ] Round win/lose conditions
- [ ] Basic HUD (timer, role indicator, remaining hiders)
- [ ] Procedurally generated map (block structures, hiding spots)
- [ ] Score: Seeker wins = points per tag, Hider wins = survival bonus
- [ ] Auto-restart: round ends → 10s intermission → new round with new seeker

### Explicitly v1 (Non-Goals)
- Sound effects / background music
- Game passes / monetization
- Leaderboard persistence (Datastore)
- Lobby UI / matchmaking
- Player customization
- Multiple maps
- Anti-cheat
- Mobile/touch controls

---

## 6. Edge Cases (MVP Critical)

| # | Edge Case | Trigger | Handling |
|---|-----------|---------|----------|
| 1 | Player disconnects mid-round | Network drop | Remove from round. If seeker leaves, auto-select new seeker. If all hiders DC, end round. |
| 2 | Only 1 player in server | Last player leaves | Return to LOBBY, wait for more players |
| 3 | Seeker never tags anyone | Time expires in SEEKING | Hiders win. All surviving hiders get survival bonus. |
| 4 | Player reconnects during round | Network blip | Check if still alive in round state. If tagged, put back in jail. If not tagged, rejoin. |
| 5 | Stuck in geometry | Player clipped inside block | /unstuck command or kill zone beneath map. Teleport to jail/respawn. |
| 6 | Multiple players tag same hider | Frame-perfect sync | First server-side tag event wins. Lock tag state per player. |
| 7 | Map generation overlapping spawn | Procedural glitch | Set spawn points first, then build map around them. Minimum 5-stud clearance. |

---

## 7. Constants & Tuning

| Constant | Value | Notes |
|----------|-------|-------|
| HIDE_TIME | 30 seconds | Countdown before seeker released |
| SEEK_TIME | 120 seconds | Max seek phase duration |
| INTERMISSION_TIME | 10 seconds | Between rounds |
| MIN_PLAYERS | 2 | Minimum to start a round |
| MAX_PLAYERS | 10 | Per server |
| TAG_DISTANCE | 5 studs | Proximity for tag to register |
| JAIL_SIZE | Vector3(20, 10, 20) | Spectator cage dimensions |
| MAP_SIZE | 100 x 100 studs | Arena bounds |
| NUM_HIDING_SPOTS | 8-15 | Procedurally placed block clusters |
| SEEKER_SPEED | 1.1x default | Small speed advantage |
| HIDER_SPEED | 1.0x default | Normal speed |
| POINTS_PER_TAG | 100 | Seeker scoring |
| SURVIVAL_BONUS | 500 | Last hider standing |
| WIN_BONUS | 200 | Winning team bonus |

---

## 8. Map Generation Strategy (Procedural)

MapBuilder generates the arena each round:

1. Clear previous map objects
2. Place floor plane (100x100)
3. Define 8-15 "hiding spot" clusters:
   - 3-5 tall wall segments (cover for hiders)
   - 2-4 short block stacks (obstacles)
   - 2-3 tunnel-like structures (go-under gaps)
   - 1-2 elevated platforms (rooftop access points)
4. Place jail zone (glass-walled spectator area at map edge)
5. Place spawn points for all players at map perimeter
6. Validate: no spawn points inside geometry

Each cluster type has 3-5 variants (different sizes, orientations) to keep generation fresh.

---

## 9. Scoring System

| Action | Points | Notes |
|--------|--------|-------|
| Tag a hider | 100 | Per tag |
| Tag the last hider | 200 | Bonus for final tag |
| Survive round (hider) | 100 | Base survival |
| Last hider standing | 500 | Bonus for final survivor |
| Win as seeker (all tagged) | 300 | Team bonus |
| Win as hider (time expired) | 200 | Team bonus |

---

## 10. Delivery Plan

**Sprint 1 — Core Loop (Codex):** State machine, round logic, tag mechanic, basic map, basic HUD
**Sprint 2 — Map + Visuals (Codex + Manual):** Procedural map polish, lighting, jail zone
**Sprint 3 — Design/UAT (Jules):** Jules reviews GDD, produces UX improvements, tests edge cases
**Sprint 4 — Juice:** Scoring polish, win/lose effects, round transitions
**Ship:** Mike opens .rbxlx in Studio, plays with MJ and kids

---

## Graph Seed: Entity Relationships

block and seek -> is -> hide and seek game
round manager -> drives -> game state machine
tag service -> detects -> proximity tags server-authoritative
map builder -> generates -> procedural hiding spots
player manager -> tracks -> round participants and scores
client ui -> displays -> hud timer and round status
rojo -> syncs -> luau files to roblox studio
codex -> implements -> game logic and scripts
jules -> reviews -> design and uat

## Retrieval Keywords

block and seek, hide and seek roblox, roblox game, rojo project, luau game script, round state machine, procedural map generation, tag mechanic, hide and seek game design, roblox multiplayer, roblox poc, mvp game

## Boundary Notes

This GDD covers v0/POC scope only. Monetization, persistence, sound, and polish are explicitly deferred. Map generation is procedural via Luau code (not manually built in Studio). The game targets 2-10 players per server. All game mechanics shown here are implemented server-authoritatively with FilteringEnabled.
