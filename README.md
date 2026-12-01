# ByteDash — CS-5105N Game Development

**Author:** Charles Adrian D. Mercader
**Course:** CS-5105N Game Development
**Engine:** Godot 4.x

## Game Concept

A little pixel character auto-running through a glitchy digital corridor, dodging obstacles that spawn faster over time. Fits a CS course thematically without needing custom art skills early on.

## Weekly Activity Log

### Week 1 — Godot \& Git Setup

**Objective:** Set up the development environment, initialize version control, and get a running "Hello World" 2D scene.

**What I did:**

* Installed Godot 4.x (Standard build) and created a new project.
* Built a minimal scene: `Node2D` root → `Sprite2D` child with a placeholder texture.
* Confirmed the scene runs (F5) without errors.
* Initialized Git (`git init`), added a Godot-specific `.gitignore`.
* Set up Git LFS to track large binary art assets (`\*.png`, `\*.wav`).
* Made the initial commit and pushed to a private GitHub repo (made public for submission).

**Scene structure:**

```
Node2D (root)
└── Sprite2D
```

**Evidence:**

!\[Hello World scene running in Godot](screenshots/week1-hello-world.png)
*Caption: Godot editor showing the running scene with the placeholder sprite.*

**Commands used:**

```bash
git init
git lfs install
git lfs track "\*.png" "\*.wav"
git add .
git commit -m "Week 1: project setup + Hello World"
git push -u origin main
```

**Notes / issues encountered:** None so far

\---

### Week 2 — Gameplay Mechanics & Game Feel

**Core mechanic:** The player auto-runs and jumps to dodge obstacles.

**What I did:**
- Mapped a `jump` action (Space) in the Input Map.
- Built a Player scene using `CharacterBody2D` with gravity, auto-run and jump.
- Added a floor and an obstacle as `StaticBody2D` nodes with collision shapes.
- Juice: squash-and-stretch tween on the sprite when landing.
- Playtested and tuned speed, gravity and jump height until the jump felt responsive.

**Issues encountered:** The player fell through the floor because its collision shape was offset from the sprite. Fixed by resetting the shape's position to 0,0. The jump also didn't register until I bound a key to the `jump` action in the Input Map.

### Week 3 — Level Design

**What I did:**

- Built the ground for both levels with a `TileMapLayer` and a custom tileset that has a physics layer.
- Hazards are red spike `Area2D` scenes that restart the level; falling into a gap also restarts it.
- Added a goal flag that loads the next level with `change_scene_to_file`.
- Shrunk the player to 32x32 to match the tile grid and added a follow camera.

**Difficulty curve:**

| | Level 1 (teach) | Level 2 (test) |
|---|---|---|
| Gaps | one 4-tile gap | a 5-tile gap and a 4-tile gap |
| Spikes | two single spikes, far apart | single and double spikes, closer together |

**Readability:** Hazards are red triangles with a white outline, while safe ground is green and brown with a flat top. Danger is distinguishable by shape as well as color, and the gold flag marks the goal.

**Inclusive design reflection:** I used simple shapes and a high-contrast palette with no culturally specific symbols, and avoided stereotypes so players of any background or color vision can read the level at a glance.

**Evidence:**

![Level 1](screenshots/week3-level1.png)

![Level 2](screenshots/week3-level2.png)

### Week 4 — Art, Animation & Particles

**What I did:**

- Added an `AnimationPlayer` to the Player with two animations: `run` (looping bob) and `jump` (a spin), triggered from `player.gd` based on whether the player is on the floor.
- Added a `CPUParticles2D` dust burst that fires when the player lands, alongside the squash-and-stretch.
- Generated one AI background and integrated it into both levels.

**AI-generated asset:**

- **Tool:** [Canva Magic Media / Layer.ai]
- **Prompt:** "[your final prompt]"
- **Editing:** cropped and resized to 1152x648 in [editor], [recolored darker], imported into Godot and tiled across the level with a `Sprite2D` region and texture repeat.
- **Ownership:** I iterated on the prompt [N] times to fit the glitchy digital theme of ByteDash and I can explain every step of how it was made and used.

**Evidence:**

![Jump animation](screenshots/week4-jump.png)

![Landing dust](screenshots/week4-dust.png)

### Week 5 — UI/UX & Audio

**What I did:**

- Built a `CanvasLayer` HUD showing a live timer and death counter, with restart (R) and back-to-menu (Esc) keys.
- Added a main menu with Start, Large Text and Quit buttons, and set it as the project's main scene.
- Added music and four sound effects (jump, land, hit, goal), routed through separate `Music` and `SFX` audio buses and balanced the levels.
- Used an autoload script (`Game`) so the music keeps playing through scene reloads and the death counter persists.

**Audio:** All sounds were generated programmatically with a Python synth script (square/triangle waves and noise) with AI assistance.

**Accessibility feature:** A Large Text toggle in the main menu enlarges the menu and HUD text; the HUD text also has an outline for contrast.

**Playtest:** My Brother, Anthony, played my game for around 5 minutes and did not struggle with anything at all.

**Evidence:**

![Main menu](screenshots/week5-menu.png)

![HUD in play](screenshots/week5-hud.png)

### Week 6 — AI & Enemies

**Enemy behavior:** The Glitch Bug patrols back and forth. When the player enters its detection radius it chases, and when it gets close it attacks: it freezes and flashes red as a warning, then lunges. Touching it kills the player, but landing on top of it defeats it.

**Finite state machine:** `PATROL → CHASE → ATTACK → (CHASE or PATROL)`, implemented with an `enum` and a `match` statement in `enemy.gd`. Detection uses an `Area2D` with a circle shape, and a second `Area2D` hitbox handles contact.

**Level progression:** Level 1 has one enemy, Level 2 has two.

**What the AI drafted vs. what I did:**

- *AI-drafted:* the overall FSM structure (enum, match, state transitions), the detection and hitbox signal handlers, and the stomp check.
- *My changes:* None so far as the game executed smoothly.
- *Bugs found and fixed:* The enemy blocking the player until I set its collision layer/mask.

**Pathfinding note:** The level is a flat side-scroller, so the enemy moves toward the player along the ground (x direction) instead of using a navigation mesh.

**Evidence:**

![Enemy chasing](screenshots/week6-chase.png)

![State changes in the Output panel](screenshots/week6-states.png)

### Week 7 — \[Title]

*(To be added)*

### Week 8 — \[Title]

*(To be added)*

## Repository Structure

```
.
├── project.godot
├── scenes/
├── scripts/
├── assets/
├── screenshots/
└── README.md
```
