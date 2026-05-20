# Block & Seek — Map Variants

This document proposes 3 additional hiding spot cluster types for the `MapBuilder` procedural generation, expanding on the 4 basic types in the GDD. 

These designs use standard Roblox parts and built-in materials, requiring no custom 3D assets, fitting perfectly within the v0 scope.

---

## Variant 1: "The Labyrinth" (Dense Obstacles)

*   **Description:** A 15x15 stud footprint containing a tight grid of 1x10x1 stud pillars spaced exactly 2.5 studs apart.
*   **Strategic Purpose:** 
    *   *For Hiders:* Breaks line of sight rapidly. Players can weave through the pillars to lose a chasing seeker.
    *   *For Seekers:* Hard to navigate at 1.1x speed without bumping into walls. Requires careful camera panning to spot hiders inside.
*   **Suggested Material & Color:** 
    *   Material: `Neon` (gives a cool glowing effect in sunset lighting) or `Ice`.
    *   Color: `Cyan` or `Lime Green`.

---

## Variant 2: "The Overhang" (Elevation & Shadows)

*   **Description:** A large L-shaped structure. It consists of a solid central pillar (4x15x4 studs) with a massive, wide roof extending out (12x1x12 studs) at a height of 10 studs. There is no ramp; it acts as an umbrella.
*   **Strategic Purpose:** 
    *   *For Hiders:* Casts a very large, dark shadow underneath it. Hiders can press against the central pillar in the shadow to avoid detection from a distance.
    *   *For Seekers:* Forces seekers to physically run underneath the structure to check the blind spots, slowing down their patrol route.
*   **Suggested Material & Color:** 
    *   Material: `WoodPlanks` or `Slate`.
    *   Color: `Dark Brown` or `Dark Grey` (to maximize shadow absorption).

---

## Variant 3: "The Stepping Stones" (Platforming)

*   **Description:** A linear sequence of 4-5 small, elevated platforms (3x1x3 studs each). They increase in height (e.g., 2, 4, 6, 8 studs high) with small gaps between them requiring jumps.
*   **Strategic Purpose:** 
    *   *For Hiders:* Provides a vertical escape route. If a hider successfully completes the jumps, they gain the high ground. If they fall, they lose speed and are easily tagged. High risk, high reward.
    *   *For Seekers:* Can follow the hider up, or wait at the bottom.
*   **Suggested Material & Color:** 
    *   Material: `Cobblestone`.
    *   Color: `Light Grey`.

---

## Lighting & Atmosphere Suggestion

To complement these structures and the hide-and-seek vibe without adding custom assets, the `MapBuilder` should configure the following `Lighting` properties upon generation:

*   `ClockTime`: **17.8** (Dusk/Sunset. Long shadows make hiding easier and the map look more interesting).
*   `GlobalShadows`: **True** (Crucial for hiding spots).
*   `Brightness`: **2** (Slightly dimmer than default).
*   `OutdoorAmbient`: `Color3.fromRGB(100, 100, 120)` (A slight bluish tint to the shadows).
