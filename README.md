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

**Evidence:**

![Week 2 gameplay](screenshots/Week%202.png)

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

- **Tool:** Layer.ai
- **Prompt:** "pixel art glitchy digital corridor background, dark navy with cyan circuit lines and neon accents, side-scrolling game, wide panorama, horizontally seamless, no characters, no text"
- **Editing:** cropped and resized to 1152x648 in paint, colored it darker, imported into Godot and tiled across the level with a `Sprite2D` region and texture repeat.
- **Ownership:** I iterated on the prompt 2 times to fit the glitchy digital theme of ByteDash and I can explain every step of how it was made and used.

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

### Week 7 — Juice, Save/Load & Optimization

**Juice:**

- Screen shake on landing (small) and on stomping an enemy (large), done by tweening the `Camera2D` offset.
- Hit-stop: stomping an enemy briefly freezes the game via `Engine.time_scale`.
- Tweened UI: the HUD swells on a stomp, and the menu title pulses in a loop.

**Save/Load:** Progress is saved to `user://savegame.json` with `FileAccess` and `JSON`: current level, deaths and stomps. The file is written whenever a level starts and read back when the game launches, and a **Continue** button on the main menu resumes from the saved level. **Start** begins a fresh game and overwrites the save.

**Optimization:** I profiled about 30 seconds of play with the Godot profiler (Average Time, Self). Frame time was about 0.8 ms, and all script functions together cost only 0.06 ms, so the game was already light. The script functions in the list were the enemies' `_physics_process` and `_do_patrol` (called every frame for both enemies even when they were far off-screen), plus the player's `_physics_process` and the HUD's `_process`. I added a `VisibleOnScreenEnabler2D` to the enemy scene, which pauses an enemy while it is off-screen. In the second profile the enemy `_physics_process` and `_do_patrol` entries no longer appear while the enemies are off-screen, and total script time dropped from 0.06 ms to 0.05 ms. Overall frame time varied between runs (0.79 to 0.93 ms) because of rendering, so the real benefit is that off-screen enemies now cost nothing, which will matter as more enemies are added.

**Second playtest:** My classmate didn't know Space jumps, so I added the key to the HUD.

**Evidence:**

![Menu with Continue enabled](screenshots/week7-continue.png)

![Save file contents](screenshots/week7-savefile.png)

![Profiler before](screenshots/week7-profiler-before.png)

![Profiler after](screenshots/week7-profiler.png)

### Week 8 — Multi-Platform Export & Team Git

**Platforms exported:**

- **Windows PC:** `builds/windows/ByteDash.exe` (single file, PCK embedded).
- **Web (HTML5):** `builds/web/index.html`, tested through a local server.

**Platform-specific tweaks:**

- Added an on-screen `TouchScreenButton` jump button that only appears on touch devices.
- Hid the Quit button when running in a browser (`OS.has_feature("web")`), since a web page can't close itself.
- Set the stretch mode to `canvas_items` and the orientation to landscape so the game scales to different screens.

**Export gotchas I ran into:** The first export went to the project root by mistake, the large files needed Git LFS, browsers need a local server to run the Web build

**Team Git practice:** https://github.com/aiyuuj/git-practice
I created two branches (`feature-runner` and `feature-puzzle`) that edited the same line of `team.txt`. I opened and merged a pull request for the first one, which made the second pull request conflict. I resolved the conflict locally by pulling `main` into my branch, editing out the conflict markers, and committing the merge, then merged the second pull request.

**Evidence:**

![Windows build running](screenshots/week8-windows.png)

![Web build running](screenshots/week8-web.png)

![Merged pull requests](screenshots/week8-prs.png)
