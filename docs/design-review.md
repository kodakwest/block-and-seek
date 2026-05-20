# Block & Seek — Design Review

This document provides a critical review of the Block & Seek v0 Game Design Document, highlighting gaps, suggesting UX improvements, and evaluating kid-friendliness.

## 1. Gaps and Inconsistencies in the GDD

*   **Mid-Round Joins:** The GDD specifies "Join Round -> Hide/Seek", but doesn't explicitly define what happens if a player joins a server *while* a round is in the `SEEKING` state. 
    *   *Resolution needed:* New joiners should be placed in the Lobby (or in Jail as spectators) until the `ROUND_END` state transitions back to `LOBBY`.
*   **Tie-Breaker / Last Hider Standing Trigger:** The GDD mentions "Last hider standing gets bonus points" but doesn't clarify if the round ends when 1 hider is left, or if that hider must survive until the timer expires to get the bonus.
    *   *Resolution needed:* The round should only end when 0 hiders remain or time expires. The "Last hider standing" bonus should be awarded to the final hider left *when the timer expires*, or the last hider tagged if the seeker wins.
*   **Seeker Speed vs. Tag Distance:** Seeker speed is 1.1x, and tag distance is 5 studs. Because of Roblox server-client latency, a 5-stud tag distance combined with a speed advantage might result in "phantom tags" where hiders feel they were tagged from far away.
    *   *Resolution needed:* Consider reducing the tag distance to 3 or 4 studs, relying on the 1.1x speed advantage to allow the seeker to close the gap physically.

## 2. UX Improvements (v0 Scope)

These are minor tweaks that dramatically improve feel without adding new systems:

*   **The "Release" Moment:** When the `HIDE_TIME` hits 0, there needs to be a distinct visual cue. Just removing the blindfold might be jarring. 
    *   *Suggestion:* Add a screen-shake or a bright white flash for 0.2 seconds when the seeker is released.
*   **Hider Directionality:** 100x100 studs is large. Hiders might not know where the seeker is.
    *   *Suggestion:* Give the seeker a distinct visual aura (e.g., a red glowing ParticleEmitter on their Torso) so hiders can spot them from across the map, emphasizing the "hide" aspect rather than just "run."
*   **Jail Experience:** Sitting in jail for 120 seconds can be boring.
    *   *Suggestion:* Ensure the jail is elevated (e.g., floating 50 studs above the center of the map) so jailed players have a bird's-eye view of the remaining match, making spectating fun.

## 3. Kid-Friendliness Review (Target: 8-year-old, e.g., MJ)

Reviewing through the lens of an 8-year-old player:

*   **Reading Load:** The UI mockups use clear, large text. Kids often skip reading small text, so the massive "YOU ARE A HIDER" splash screen is crucial.
*   **Failure State Friction:** Being tagged is a failure state. To prevent frustration, the transition to Jail should feel less like a "punishment" and more like an "out."
    *   *Suggestion:* When tagged, the player shouldn't just instantly vanish. Apply a quick "poof" particle effect or a comical sound (if audio was in scope). Since audio is out of scope, a simple particle poof makes getting caught feel like a game of tag rather than being "killed."
*   **Controls:** The game relies purely on movement (WASD/Joystick). This is perfect for an 8-year-old. No complex inventory or hotbars to manage.
*   **Clear Goals:** The goal is obvious. Red vs Blue color coding reinforces this heavily.

## 4. Suggested Improvements (No Scope Increase)

*   **Dynamic Lighting:** To make the procedural map feel less sterile, change the Roblox `Lighting.ClockTime`. Set it to 17.5 (Sunset) for a dramatic, slightly spooky hide-and-seek atmosphere, without requiring any custom assets.
*   **Material Variety:** Instead of all blocks being `Plastic`, use Roblox's built-in materials. `Wood`, `Cobblestone`, and `Fabric` can make the procedural structures feel like a fort built by kids.
