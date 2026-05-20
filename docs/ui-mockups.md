# Block & Seek — UI Mockups

This document details the text-based UI mockups for the Block & Seek HUD across different game phases. 

*Note: All sizes and positions use Roblox UDim2 format: `{ScaleX, OffsetX}, {ScaleY, OffsetY}`.*

## General UI Guidelines
*   **Font:** Gotham / GothamBold
*   **Colors:**
    *   Seeker Theme (Red): `Color3.fromRGB(255, 75, 75)`
    *   Hider Theme (Blue): `Color3.fromRGB(75, 150, 255)`
    *   Neutral/Text: `Color3.fromRGB(255, 255, 255)` with heavy text stroke (`Color3.fromRGB(0, 0, 0)`)
*   **Corner Radius:** 8px for all panels (kid-friendly, soft look).

---

## 1. HUD: COUNTDOWN Phase

**Context:** Players have just spawned. Seeker is blindfolded. Hiders are running.

### Screen Layout

```text
+-------------------------------------------------------------+
|                                                             |
|           [ Hide Phase: 29s ]                               |
|                                                             |
|                                                             |
|                                                             |
|                  YOU ARE A HIDER                            |
|                  Find a hiding spot!                        |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
+-------------------------------------------------------------+
```

### Element Details
*   **Top Timer Banner:**
    *   Position: `{0.5, -100}, {0.05, 0}` (Top Center)
    *   Size: `{0, 200}, {0, 40}`
    *   Background: Semi-transparent black (`0.5` transparency)
    *   Text: "Hide Phase: [Time]s" (GothamBold, Size 24, White)
*   **Role Announcement (Center):**
    *   Position: `{0.5, -200}, {0.4, 0}`
    *   Size: `{0, 400}, {0, 100}`
    *   Text 1: "YOU ARE A HIDER" (or SEEKER)
        *   Font: GothamBlack, Size 48
        *   Color: Hider Blue or Seeker Red
    *   Text 2: "Find a hiding spot!" (or "Wait to be released...")
        *   Font: Gotham, Size 24, White
    *   *Animation:* Fades out after 5 seconds.
*   **Seeker Blindfold (If Seeker):**
    *   Position: `{0, 0}, {0, 0}`
    *   Size: `{1, 0}, {1, 0}`
    *   Background: Solid Black (`Color3.fromRGB(0,0,0)`), `0.05` transparency (almost completely opaque, maybe a tiny sliver of visibility).
    *   ZIndex: Highest (covers the whole screen).

---

## 2. HUD: SEEKING Phase (Seeker View)

**Context:** Seeker is hunting.

### Screen Layout

```text
+-------------------------------------------------------------+
|           [ SEEKING - 1:45 ]             [ Hiders Left: 4 ] |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                            [ Score: 300 ]   |
+-------------------------------------------------------------+
```

### Element Details
*   **Top Timer Banner:**
    *   Text changes to "SEEKING - [M:SS]"
    *   Color pulses red slightly when time is below 30s.
*   **Hiders Left Panel (Top Right):**
    *   Position: `{1, -170}, {0.05, 0}`
    *   Size: `{0, 150}, {0, 40}`
    *   Background: Semi-transparent black.
    *   Text: "Hiders Left: [Count]" (GothamBold, Size 20, White).
*   **Score Panel (Bottom Right):**
    *   Position: `{1, -170}, {1, -60}`
    *   Size: `{0, 150}, {0, 40}`
    *   Text: "Score: [Total]"

---

## 3. HUD: SEEKING Phase (Hider View)

**Context:** Hider is hiding or evading.

### Screen Layout

```text
+-------------------------------------------------------------+
|           [ SURVIVE - 1:45 ]             [ Hiders Left: 4 ] |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                                             |
|                                            [ Score: 100 ]   |
+-------------------------------------------------------------+
```

### Element Details
*   Essentially identical to the Seeker HUD, but the timer text says "SURVIVE - [M:SS]".
*   This keeps the UI clean and standard across roles.
*   *If Tagged (In Jail):* Timer says "SPECTATING". A small text hint at the bottom: "Wait for the round to end."

---

## 4. ROUND_END Results Screen

**Context:** Round over, showing scores before returning to lobby.

### Screen Layout

```text
+-------------------------------------------------------------+
|                                                             |
|                     SEEKER WINS!                            |
|                                                             |
|                ======================                       |
|                Round Results:                               |
|                                                             |
|                Tags (x3):       +300                        |
|                Winner Bonus:    +300                        |
|                                                             |
|                Total Earned:    +600                        |
|                ======================                       |
|                                                             |
|                Next round in 10s...                         |
|                                                             |
+-------------------------------------------------------------+
```

### Element Details
*   **Main Container:**
    *   Position: `{0.5, -200}, {0.5, -200}` (Center screen)
    *   Size: `{0, 400}, {0, 400}`
    *   Background: Dark Grey (`Color3.fromRGB(40, 40, 40)`), `0.2` transparency.
*   **Title Text ("SEEKER WINS!" or "HIDERS WIN!"):**
    *   Font: GothamBlack, Size 48
    *   Color: Matches the winning team's color (Red or Blue).
*   **Line Items (Tags, Survival, Bonuses):**
    *   Font: Gotham, Size 20, White.
    *   Layout: UIListLayout for neat stacking.
*   **Next Round Countdown:**
    *   Position: Bottom of the panel.
    *   Font: Gotham, Size 18, Light Grey.
    *   Text: "Next round in [X]s..."
