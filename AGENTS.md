# AGENTS.md — Block & Seek

## Project Context
This is a Roblox Studio project for a multiplayer hide-and-seek game called "Block & Seek." The codebase uses Rojo 7.6.1 to sync filesystem-based Luau scripts into a Roblox place file (.rbxlx).

## Design Conventions

### Visual Identity
- **Theme:** Bright, cartoony, kid-friendly (target audience: 8-12 year olds)
- **Map:** Block-based procedural generation — low-poly, Minecraft-adjacent aesthetic
- **Colors:** Warm palette — oranges, yellows, light blues. Seekers get a red tint, hiders get a blue tint.
- **UI:** Minimal — timer, role indicator ("SEEKER" / "HIDER"), remaining hiders count. Roblox ScreenGui.
- **Font:** Gotham (Roblox default system font) for UI. No custom fonts.

### Code Style
- **Luau** with strict type annotations (`--!strict`)
- ModuleScript pattern for all services (one service per concern)
- Server-authoritative game state — client never trusts client
- RemoteEvents for client-server communication
- Constants in a shared module, never hardcoded in logic
- Functional style where possible, minimal OOP

### File Naming
- PascalCase for ModuleScript files
- `.luau` extension (not `.lua`)
- Service names: `RoundManager.luau`, `PlayerManager.luau`, etc.
- Shared utilities: `Constants.luau`, `Types.luau`
- Client controllers: `UIController.luau`, `PlayerController.luau`

## Project Structure
```
default.project.json
src/
  server/           — Server-side game logic (ServerScriptService)
  client/           — Client-side controllers (StarterPlayerScripts)
  shared/           — Shared modules (ReplicatedStorage)
```

## Your Role (Jules)
As the Design & UAT agent for this project:
1. **Review the GDD** — Identify gaps, inconsistencies, UX issues
2. **Produce UI/UX docs** — Wireframes, flow diagrams, screen layouts for the HUD
3. **Test scenarios** — Edge cases and testing scripts for UAT
4. **Design suggestions** — Map generation variants, hiding spot layouts, visual polish ideas
5. **DO NOT write game scripts** — Codex handles implementation. Your output is design documents and test specs.

## Output Requirements
- Design docs go in `/docs/` directory (create if not exists)
- Test specs go in `/tests/` directory (create if not exists)
- All docs as Markdown (.md)
- Keep designs scoped to v0 (see GDD for scope boundaries)
- Proposed features beyond v0 go in a separate `v1-ideas.md` file

## Tech Stack
- **Engine:** Roblox Studio
- **Language:** Luau (--!strict)
- **Build tool:** Rojo 7.6.1 (CLI binary at ~/.local/bin/rojo)
- **Sync:** `rojo build` produces `block-and-seek.rbxlx` → open in Studio
- **No external dependencies**
