# Jules Design Brief — Block & Seek Sprint 1: Design + UAT

## Game: Block & Seek
**Platform:** Roblox Studio (Rojo 7.6.1 project)
**Role:** Design & UAT Agent

## Your Mission
Review the GDD and AGENTS.md, then produce:
1. **UX Flow Document** — Wireframes/screen layouts for each game state
2. **UI Mockups** — Descriptions of what each HUD element looks like
3. **Test Scenarios** — Edge case walkthroughs for UAT
4. **Design Review** — Gaps, inconsistencies, and UX improvements in the game design
5. **Map Variants** — Additional hiding spot layouts or visual themes

## Context Files
- `GDD.md` — Full game design document
- `AGENTS.md` — Project conventions and your role
- `default.project.json` — Project structure

## Design Focus Areas

### HUD Design
The current HUD spec is minimal. I need you to flesh it out:
- Layout for timer, role indicator, hider count, score
- Color coding for seeker vs hider
- Screen effects for tags, round starts, round ends
- Consider: what if a player has never played before? What's the minimum viable explanation?

### Map Generation Variants
The GDD defines 4 hiding spot types. Can you propose:
- 2-3 more distinct cluster types that are still simple block structures
- Suggested color palettes for the block materials
- Lighting suggestions (time of day, shadow settings)

### UX Flow
Walk through each state transition and identify:
- What the player sees
- What the player can do
- What feedback they get
- What could go wrong (edge cases)

### Test Scenarios (UAT)
Write test scripts for each of these scenarios:
1. Round starts correctly with 2 players
2. Round starts correctly with 10 players
3. Seeker tags a hider — hider goes to jail
4. Seeker disconnects mid-round — new seeker selected
5. All hiders tagged — seeker wins
6. Timer expires — hiders win
7. Player joins mid-round — handled gracefully
8. Last hider standing — bonus awarded
9. Map generates without overlapping spawn points (run 10 generations and check)
10. Multiple rounds cycle correctly (verify state machine doesn't drift)

## Output Location
- UX docs → `docs/ux-flow.md`
- UI mockups → `docs/ui-mockups.md`
- Test scenarios → `tests/uat-scenarios.md`
- Design review → `docs/design-review.md`
- Map variants → `docs/map-variants.md`

## Constraints
- All output is Markdown (no images unless you describe them in text)
- Keep scope to v0 (see GDD Section 5 for Non-Goals)
- Your deliverables are READ by Codex and Mike — be specific and actionable
- Don't suggest features that require assets you can't produce (no custom 3D models, no audio files)

## Non-Goals
- You are NOT writing Luau code
- You are NOT modifying game scripts
- You are NOT producing images/HTML artifacts (this is a Roblox Studio project, not web)
- You are NOT designing monetization features
