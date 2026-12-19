# AETHER PROTOCOL

![Version](https://img.shields.io/badge/Version-1.0.0--CS50G-00F3FF?style=flat-square)
![Status](https://img.shields.io/badge/Status-Active_Development-FF2EC7?style=flat-square)
![Language](https://img.shields.io/badge/Language-Lua-2C2D72?style=flat-square&logo=lua&logoColor=white)
![Framework](https://img.shields.io/badge/Framework-L%C3%96VE_11.5-EA316E?style=flat-square)
![Course](https://img.shields.io/badge/Harvard-CS50G_Final_Project-A51C30?style=flat-square)

**AETHER PROTOCOL** is an original top-down, dual-polarity cyber-arena roguelite shooter built completely from scratch in **Lua** using the **LÖVE 11.5** game framework. Originally architected as the capstone Final Project for Harvard's *CS50's Introduction to 2D Game Development (CS50G)*, the game is now under ongoing development with expanded combat mechanics, endless survival modes, and new boss encounters in active production.

Designed around a **zero-external-asset architecture**, every neon vector silhouette, bloom glow layer, particle shockwave, UI panel, and synthesized sci-fi sound effect is generated procedurally in real time via code.

---

## Distinctiveness & Core Gameplay Mechanics

Unlike traditional twin-stick or arena shooters—and distinct from the linear coursework assignments in CS50G (*Pong*, *Flappy Bird*, *Breakout*, *Match-3*, *Mario*, *Zelda*, *Angry Birds*, and *Pokémon*)—**AETHER PROTOCOL** revolves around an original **Risk/Reward Polarity & Spatial Tether Combat System**:

### 1. Dual-Polarity Absorption & Counter-Damage (`RMB` / `Shift`)
* Every entity and projectile in the arena operates on one of two energetic polarities: **Cyan** or **Magenta**.
* **Energy Absorption:** Matching your active polarity to incoming enemy projectiles neutralizes all damage and **absorbs** the plasma directly into your **Overdrive Energy** meter.
* **2x Counter-Critical Strikes:** Engaging hostiles of the *opposite* polarity inflicts **2x Critical Damage**, forcing continuous tactical decisions between defensive absorption and offensive burst windows.

### 2. Quantum Tether & Laser-Slice Geometry (`Space`)
* Four Quantum Pylons are anchored symmetrically across the arena. Activating the tether locks onto the nearest in-range pylon and slingshots the player at high velocity with brief invulnerability frames.
* Using real-time point-to-segment vector projection (`distToSegment`), any enemy intersected by the active tether beam between the player and the pylon is immediately **sliced** for heavy critical damage and bonus Overdrive energy.

### 3. Overdrive Nova (`E` / `Q`)
* At `100%` Overdrive Energy, players can detonate a full-arena shockwave that vaporizes all active enemy bullet curtains and inflicts massive radial damage.

### 4. Multi-Archetype Enemy AI & Two-Phase Final Boss
* **Four Distinct Enemy Classes:**
  * **Stalker:** High-agility melee pursuit drone with sinusoidal weaving movement.
  * **Sniper:** Ranged precision unit featuring telegraphed laser sight-lines prior to high-velocity shots.
  * **Splitter:** Heavy hexagonal core that fractures into two high-speed mini-drones upon destruction.
  * **Weaver:** Orbital flanking interceptor firing 3-way plasma spreads.
* **Boss Encounter (`OVERLORD-X`):** At the climax of Wave 5, players confront a multi-phase core architect that dynamically shifts polarities, projects multi-arm spiral bullet curtains, and summons support drones in Phase 2.

---

## Controls & Progression

| Key / Input | Action |
| :--- | :--- |
| **`W A S D` / Arrow Keys** | 8-directional thruster movement |
| **Mouse Cursor** | Aim plasma emitter |
| **Left Mouse Button (Hold)** | Fire polarity-charged plasma projectiles |
| **Right Mouse Button / `Shift`** | Toggle Polarity (**Cyan** $\leftrightarrow$ **Magenta**) |
| **`Space`** | Activate **Quantum Tether** slingshot toward nearest Pylon |
| **`E` / `Q`** | Release **Overdrive Nova** (requires
