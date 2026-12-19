# AETHER PROTOCOL — CS50G Final Project

![Lua](https://img.shields.io/badge/Language-Lua-2C2D72?style=flat-square&logo=lua&logoColor=white)
![LÖVE2D](https://img.shields.io/badge/Framework-L%C3%96VE%2011.5-EA316E?style=flat-square)
![Course](https://img.shields.io/badge/Harvard-CS50G%20Final%20Project-A51C30?style=flat-square)

**AETHER PROTOCOL** is an original top-down, dual-polarity cyber-arena roguelite shooter built completely from scratch in **Lua** using the **LÖVE 11.5** framework for Harvard's *CS50's Introduction to 2D Game Development* (Final Project). Designed with a zero-external-asset architecture, every visual element, particle shader effect, UI panel, and synthesized sci-fi sound effect is procedurally generated in real time.

---

## Distinctiveness & Complexity Defense

Unlike the linear assignments in CS50G (such as *Pong*, *Flappy Bird*, *Breakout*, *Match-3*, *Super Mario Bros.*, *Legend of Zelda*, *Angry Birds*, and *Pokémon*), **AETHER PROTOCOL** introduces a completely original tactical combat loop built around **Dual-Polarity Risk/Reward Mechanics** and **Spatial Tether Slingshot Physics**:

1. **Dual-Polarity Absorption & Counter-Damage System:** Both the player and all hostile units/projectiles operate on one of two energetic polarities: **Cyan** or **Magenta**. Rather than simply dodging every incoming projectile, the player must dynamically toggle their own polarity (`Right-Click` or `Shift`) mid-combat. Incoming projectiles matching the player's active polarity are **absorbed** on contact, neutralizing damage and charging the player's **Overdrive Energy** meter. Conversely, firing upon an enemy of the *opposite* polarity inflicts **2x Critical Damage**, forcing continuous tactical decision-making between defensive absorption and offensive counter-strikes.
2. **Quantum Tether & Laser-Slice Geometry:** Four stationary Quantum Pylons are anchored within the arena. Pressing `Space` locks an energy tether onto the nearest in-range pylon and slingshots the player at high velocity with brief invulnerability frames. Using point-to-segment vector projection (`distToSegment`), any enemy intersected by the active tether beam between the player and the pylon is immediately **sliced** for massive critical damage and bonus Overdrive energy.
3. **Multi-Class Enemy AI & Two-Phase Final Boss:** Across five escalating waves, the game coordinates four distinct enemy archetypes (`Stalker`, `Sniper` with telegraphed laser sight-lines, `Splitter` that fractures into dual mini-drones upon destruction, and `Weaver` orbital flankers) culminating in a Wave 5 boss encounter against **OVERLORD-X**, which shifts polarities dynamically, fires multi-arm spiral bullet curtains, and summons reinforcements in Phase 2.
4. **Procedural Audio Synthesis & Juice Architecture:** Instead of relying on pre-recorded `.wav` files or external sprite sheets, the project implements a custom `AudioEngine` that synthesizes waveforms (sine, square, sawtooth, and filtered white noise via `love.sound.newSoundData`) at startup, paired with a swap-remove `ParticleSystem`, hit-stop freeze frames, and camera trauma shake.

---

## Project Architecture & File Structure

The codebase is modularized into decoupled entity classes, utility engines, and a finite `StateMachine` managing six distinct game states:

```text
aether-protocol/
├── conf.lua                     # LÖVE 11.5 window, MSAA, and VSync configuration
├── main.lua                     # Entry point, font initialization, and main loop
├── README.md                    # Comprehensive design & technical documentation
└── src/
    ├── StateMachine.lua         # Finite state machine handling state transitions
    ├── AudioEngine.lua          # Procedural waveform synthesizer for all SFX
    ├── ParticleSystem.lua       # High-performance swap-remove particle & shockwave renderer
    ├── FloatingText.lua         # Combat feedback popups (Criticals, Energy, Score)
    ├── Player.lua               # Dual-polarity controller, tether slingshot & Overdrive Nova
    ├── Bullet.lua               # Polarity-tagged projectiles with motion trails & piercing
    ├── Pylon.lua                # Arena tether anchor nodes with proximity lock indicators
    ├── Enemy.lua                # 4 distinct enemy AI behaviors + mini-splitter spawning
    ├── Boss.lua                 # Multi-phase Wave 5 boss (OVERLORD-X)
    └── states/
        ├── BaseState.lua        # Abstract state interface
        ├── TitleState.lua       # Animated cyber-grid title screen & mechanics briefing
        ├── PlayState.lua        # Core arena simulation, collision detection & HUD
        ├── UpgradeState.lua     # Between-wave armory shop using collected Data Shards
        ├── PauseState.lua       # Non-destructive combat pause overlay
        ├── VictoryState.lua     # Win screen upon defeating OVERLORD-X
        └── GameOverState.lua    # Loss screen upon core integrity depletion