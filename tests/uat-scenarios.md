# Block & Seek — UAT Scenarios

This document outlines User Acceptance Testing (UAT) scripts to ensure the core mechanics of Block & Seek function according to the v0 GDD.

## Prerequisites for Testing
*   Roblox Studio open with the `block-and-seek.rbxlx` place file.
*   Use "Test > Start" with "Local Server" to simulate multiple players.
*   For tests requiring 5-10 players, use the player count dropdown in the Test tab.

---

## Scenario 1: Round Lifecycle (2 Players)
**Objective:** Verify minimum player count triggers a round and completes the loop.

1.  **Action:** Start local server with 2 players (Player1, Player2).
2.  **Verify:** Both spawn in Lobby.
3.  **Verify:** Intermission countdown begins automatically.
4.  **Verify:** At 0, map generates, players teleport. One is Seeker, one is Hider.
5.  **Action (Hide Phase):** Move Hider away. Observe Seeker is frozen and blindfolded.
6.  **Verify:** After 30s, "READY OR NOT" appears, Seeker is unfrozen and blindfold removed.
7.  **Action (Seek Phase):** Seeker touches Hider.
8.  **Verify:** Hider teleports to jail. Round ends immediately ("SEEKER WINS!"). Score screen appears.
9.  **Verify:** After 10s, both players return to Lobby.

---

## Scenario 2: Round Lifecycle (5 Players)
**Objective:** Verify multi-hider mechanics and "Hiders Left" counter.

1.  **Action:** Start local server with 5 players. Wait for Seek Phase.
2.  **Verify:** 1 Seeker, 4 Hiders. UI shows "Hiders Left: 4".
3.  **Action:** Seeker tags Hider A.
4.  **Verify:** Hider A goes to jail. UI updates to "Hiders Left: 3". Round continues.
5.  **Action:** Seeker tags Hider B, then Hider C.
6.  **Verify:** UI updates to "Hiders Left: 1".
7.  **Action:** Wait for Seek Timer to expire.
8.  **Verify:** Round ends ("HIDERS WIN!").
9.  **Verify:** Surviving Hider D gets "Last Hider Standing" bonus.

---

## Scenario 2b: Round Lifecycle (10 Players)
**Objective:** Verify the game handles the maximum server size correctly.

1.  **Action:** Start local server with 10 players. Wait for Seek Phase.
2.  **Verify:** 1 Seeker, 9 Hiders. UI shows "Hiders Left: 9".
3.  **Action:** Seeker tags 4 Hiders in rapid succession.
4.  **Verify:** All 4 Hiders go to jail. UI correctly updates to "Hiders Left: 5".
5.  **Action:** Remaining 5 Hiders survive until time expires.
6.  **Verify:** Round ends ("HIDERS WIN!"). 

---

## Scenario 3: Tag Mechanic Edge Cases
**Objective:** Test robustness of the tagging system.

1.  **Simultaneous Tags:**
    *   *Setup:* 1 Seeker, 2 Hiders very close together.
    *   *Action:* Seeker runs into both simultaneously.
    *   *Verify:* Both hiders are teleported to jail. "Hiders Left" decrements by 2. Server does not crash or double-count.
2.  **Edge of Range:**
    *   *Setup:* 1 Seeker, 1 Hider.
    *   *Action:* Seeker slowly inches towards Hider until exactly 5 studs away (the GDD tag distance).
    *   *Verify:* Tag registers exactly when proximity threshold is breached.

---

## Scenario 4: Disconnect & Reconnect
**Objective:** Ensure game state doesn't hard-lock when players leave.

1.  **Seeker Disconnect (During Hide Phase):**
    *   *Setup:* 3 players. Round starts.
    *   *Action:* Seeker player closes client.
    *   *Verify:* Server detects disconnect. Auto-selects a new Seeker from remaining hiders. Countdown resets to 30s.
2.  **Seeker Disconnect (During Seek Phase):**
    *   *Setup:* 3 players. Seek phase active.
    *   *Action:* Seeker player closes client.
    *   *Verify:* Round ends immediately. "HIDERS WIN!" is displayed.
3.  **All Hiders Disconnect:**
    *   *Setup:* 3 players. Seek phase active.
    *   *Action:* Both Hiders close client.
    *   *Verify:* Round ends immediately. "SEEKER WINS!" is displayed.

---

## Scenario 5: Map Generation Validation
**Objective:** Ensure procedurally generated maps are playable and non-buggy.

1.  **Action:** In a live test, force the map generation function to run 10 times consecutively (can use developer console `/console` to call the module if exposed, or just play 10 rapid rounds by setting timers to 1s).
2.  **Verify (No Overlap):** Ensure spawn points are never generated inside block structures.
3.  **Verify (Jail):** Ensure the Jail zone is spawned and accessible only by teleport.
4.  **Verify (Bounds):** Ensure all generated structures are strictly within the 100x100 map bounds.

---

## Scenario 6: State Machine Transitions
**Objective:** Verify strict adherence to state pre-conditions.

1.  **Action:** Attempt to force a transition from SEEKING to COUNTDOWN via server console.
2.  **Verify:** ModuleScript rejects the transition (as per GDD: "not applicable — no mid-round pauses").
3.  **Action:** Player joins when state is SEEKING.
4.  **Verify:** Player is placed in Lobby (or Jail as spectator). Player does *not* spawn in the active map as a hider.

---

## Scenario 7: Jail Mechanics
**Objective:** Ensure jailed players cannot interfere with the game.

1.  **Action:** Seeker tags Hider. Hider is in Jail.
2.  **Verify:** Hider cannot jump out of the jail box (walls are high/roofed).
3.  **Verify:** Hider cannot tag other hiders or the seeker from inside the jail.
4.  **Verify:** Jailed hider's camera functions normally (can look around).

---

## Scenario 8: Scoring Accuracy
**Objective:** Verify all point allocations match the GDD specification exactly.

1.  **Action:** Complete a round where the Seeker tags all 3 Hiders.
2.  **Verify:** Seeker receives 300 points for tags (100 each).
3.  **Verify:** Seeker receives 200 points for final tag bonus.
4.  **Verify:** Seeker receives 300 points team win bonus. (Total: 800)
5.  **Action:** Complete a round where time expires, and 2 Hiders survive out of 5.
6.  **Verify:** Tagged hiders receive no survival points.
7.  **Verify:** Both surviving Hiders receive 100 points for base survival.
8.  **Verify:** Both surviving Hiders receive 200 points team win bonus.
9.  **Verify:** One (randomly selected, or specific if logic implemented) surviving Hider receives the 500 point Last Hider Standing bonus.
