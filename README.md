# NEXUS: IDEAL WORLD

A story-driven 3D RPG prototype inspired by the themes and atmosphere of the *Ideal World* season. This repository contains original prototype dialogue and placeholder geometry, not extracted show assets.

## Playable vertical slice
- Third-person controller: WASD, sprint, jump, mouse camera.
- Interact with NPCs and objects using E.
- First quest: speak to the Guide and collect three Memory Fragments around the town.
- Quest, inventory and health HUD.
- First combat encounter: an archive sentinel that pursues and attacks the player.
- Melee attack with cooldown, enemy health and knockout/respawn handling.
- Persistent save data, restored player position and quest progress.
- Procedurally assembled town square, houses, archive landmark, trees and lamps.
- Lightweight Godot 4 Compatibility renderer for older GPUs.

## Run locally
1. Install Godot 4.3 or newer.
2. Import project.godot.
3. Press F5 or click Run Project.
4. Controls: WASD, Shift, Space, mouse, E to interact, F to attack, F5 to save. Escape releases the mouse.

## Save data
The game stores progress in Godot user data at user://nexus_ideal_world_save.json. F5 saves the current player position and quest progress. The game also saves after quest progress changes and when the window closes.

## Development roadmap
1. Playable town and first quest (current).
2. Dialogue branching, quest journal and robust save slots.
3. Combat, enemies, equipment and character progression.
4. Larger explorable regions, interiors and story chapters.
5. Audio, original character art, animation and polish.
6. Automated Windows export and release packages.

## CI
GitHub Actions imports the project in headless mode with Godot 4.3.
