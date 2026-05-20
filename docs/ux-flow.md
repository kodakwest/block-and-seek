# Block & Seek — UX Flow

This document details the player experience throughout every game state transition in Block & Seek.

## 1. State: LOBBY
**Pre-condition:** Server starts or previous round ends.

### What the player sees
*   **Environment:** The procedural map from the previous round (if any) is cleared. Players are at the lobby spawn area.
*   **UI/HUD:** 
    *   Top center: "Waiting for players... (X/2)" or "Intermission: X" if enough players are present.
    *   Right side: Current total score.
*   **Effects:** None.

### What the player can do
*   Walk around the lobby area.
*   Chat with other players.
*   Practice movement controls (jumping, running).

### What feedback they get
*   UI text updates when players join/leave.
*   Countdown timer ticks down when minimum player count is met.

### Edge cases
*   *Player joins during countdown:* Countdown continues; player is added to the upcoming round.
*   *Player leaves during countdown, dropping below minimum:* Countdown cancels, returns to "Waiting for players..."
*   *Only 1 player in server:* Stays in Lobby indefinitely.

---

## 2. Transition: LOBBY → COUNTDOWN
**Trigger:** 2+ players present, intermission timer hits 0.

### What the player sees
*   **Environment:** A new procedurally generated map appears. Players are teleported to spawn points on the map perimeter.
*   **UI/HUD:**
    *   Screen flashes temporarily to mask the teleport.
    *   Center screen: Huge text indicating role: "YOU ARE THE SEEKER" (Red tint) or "YOU ARE A HIDER" (Blue tint).
    *   Top center: "Hide Phase: X seconds left".
*   **If Seeker:** Screen is heavily darkened or covered with a "Blindfold" UI overlay to prevent seeing where hiders are going.
*   **If Hider:** Clear view of the new map.

### What the player can do
*   **If Seeker:** Movement is locked (frozen). Camera can be rotated but vision is obscured.
*   **If Hider:** Full movement. Must find a hiding spot within the map bounds.

### What feedback they get
*   Timer ticking down audibly (visual representation since sound is v1).
*   Role assignment is extremely clear through text and color.
*   Hiders see a trail or indicator pointing towards the center of the map to help orientation.

### Edge cases
*   *Selected Seeker disconnects during countdown:* Game auto-selects a new seeker instantly and resets the countdown timer to give the new seeker time.
*   *A Hider disconnects during countdown:* Removed from the hider list; if no hiders remain, round aborts back to LOBBY.
*   *Player clips into geometry on teleport:* An unstuck mechanism or kill zone teleports them to a safe spot.

---

## 3. Transition: COUNTDOWN → SEEKING
**Trigger:** Hide phase timer expires (30s).

### What the player sees
*   **Environment:** Same map, but now active.
*   **UI/HUD:**
    *   Center text flashes: "READY OR NOT, HERE I COME!"
    *   Top center: Round Timer ("X:XX remaining").
    *   Top right: "Hiders left: X".
*   **If Seeker:** Blindfold overlay is removed. Full vision restored.
*   **If Hider:** UI indicates that the Seeker is released.

### What the player can do
*   **If Seeker:** Movement unlocked. Run around map to find and touch hiders.
*   **If Hider:** Run, hide, evade. Stay away from the Seeker.

### What feedback they get
*   Seeker gets visual feedback (sparks/color flash) when successfully tagging a hider.
*   Tagged hider sees "YOU WERE CAUGHT!" and is teleported to Jail.
*   "Hiders left" counter updates dynamically as tags happen.

### Edge cases
*   *Frame-perfect simultaneous tag:* Server registers the first tag event and ignores subsequent ones to prevent double-jail.
*   *Seeker stuck:* Needs `/unstuck` command.
*   *Player joins mid-round:* Sent directly to Jail as a spectator (cannot spawn as a hider mid-round).

---

## 4. State: SEEKING (Mid-Round Tag)
**Trigger:** Seeker touches a Hider.

### What the player sees
*   **Tagged Hider:** Screen flashes red/gray. Teleported to the Jail zone (glass box).
*   **Seeker:** +100 Points pops up.
*   **Other Hiders:** "Hiders left" count decreases.

### What the player can do
*   **Tagged Hider (in Jail):** Can walk around the jail bounds. Can spectate the rest of the round. Cannot leave jail.

### What feedback they get
*   Clear transition from active player to spectator.

---

## 5. Transition: SEEKING → ROUND_END
**Trigger:** All hiders tagged OR Seek timer expires (120s).

### What the player sees
*   **Environment:** Action stops. Movement is frozen for all players.
*   **UI/HUD:**
    *   Large center text: "SEEKER WINS!" (Red) or "HIDERS WIN!" (Blue) or "TIME'S UP!"
    *   Score summary screen appears showing points earned this round.
        *   Tags: X pts
        *   Survival: X pts
        *   Winner Bonus: X pts

### What the player can do
*   Review their score and the round results.
*   Chat.

### What feedback they get
*   Clear declaration of the round winner.
*   Breakdown of why they earned points.

### Edge cases
*   *Seeker disconnects during Seeking:* Hiders instantly win by default.
*   *All remaining Hiders disconnect:* Seeker instantly wins.
*   *Time expires exactly as last hider is tagged:* Server prioritizes the tag if it registered on the server frame before the timer expiration frame.

---

## 6. Transition: ROUND_END → LOBBY
**Trigger:** 10s intermission after round ends expires.

### What the player sees
*   Score screen fades out.
*   Teleported back to lobby spawn.
*   Previous map is deleted from the world.
*   Lobby UI returns ("Waiting for players...").

### What the player can do
*   Same as Lobby state.

### What feedback they get
*   Seamless loop back to the start.
