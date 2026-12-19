# Operation Shadow — work in progress

This is a new, editable Godot 4 project based on the supplied HTML reference, **not a completed release**. The original HTML is included in `reference/` and the supplied and extracted visual assets are in `assets/`.

## Open and run
1. Install Godot 4.4 or newer (the current smoke test used 4.4.1).
2. In the Godot Project Manager, import this folder's `project.godot`.
3. Allow assets to import, then press F5. `scenes/main.tscn` is the main scene.

## Controls
- Solo: WASD or arrow keys move; Space shoots; R reloads; Shift crouches; Q switches father/child at the same location; Escape pauses.
- Co-op: player 1 WASD, Space, R, Shift; player 2 arrows, Enter, keypad 0 reload, Ctrl crouches. A shared following camera is used.
- Workshop appears from the main menu and at mission completion. Resources buy shared armor and weapon upgrades.
- Touch buttons appear on mobile or can be toggled on in the menu. They are implemented but have not been tested on a device. Touch support is single-player oriented.
- Clear enemies, then reach the green exit to complete a stage.

## Editing
- Gameplay, procedural map rectangles, AI, UI and drawing: `scripts/game.gd`.
- Mission names, descriptions, counts, colors and seed: `levels/missions.json`.
- Main scene: `scenes/main.tscn`. Maps are currently coded rectangle layouts, not individually editable scene/tilemap resources.
- The save file is `user://operation_shadow.json`.

## Testing and limitations
See `PROJECT_PROGRESS.md` and `logs/smoke-test-godot-4.4.1.txt`. Smoke tests launch in headless Godot and call code programmatically; they do not establish complete playability, visual quality, touch performance or co-op usability. Run them with `godot --headless --path . --script res://tests/smoke.gd` (this writes progress to the Godot user-data folder). No Android APK was built. The imported original voice files are retained as source data only; audio is not integrated.
