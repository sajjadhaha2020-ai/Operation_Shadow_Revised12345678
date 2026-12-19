# PROJECT PROGRESS — Operation Shadow

## Status: development in progress, NOT the completed game

### Source and approach
Explicit permission received to create a new Godot project from the provided HTML; original Godot project is not required. HTML source included in `reference/`. Its top-down city, following camera, Persian UI, sprite sheet, enemy pictures, switching, crafting and shooting were inspected. The current UI is English and has not yet recreated the HTML's full visual identity.

### Implemented (initial version)
- Editable Godot 4 project, main scene and gameplay script; original HTML and supplied art copied without regenerating faces.
- Five distinct coded obstacle layouts and data entries; scalable enemy count, different ground colors and a stronger final enemy. All levels currently use the same generic objective: clear enemies and reach an exit, so the requested unique objective mechanics are not complete.
- Camera follow; player movement and collision; character switching; shared-camera two-player controls; shooting, reloading, enemy shots, damage and armor; obstacles block bullets and line of sight; loot; rudimentary workshop; menus; stage unlock and save.
- Initial basic enemy pursuit, strafing, retreat, detection, line of sight and firing; simple hit/particle effects; sprite sheet frames for players and original enemy image crops.
- Android-oriented on-screen controls, not validated on Android. Preserved original encoded voice sources without playing or importing them.

### Actually tested
Godot 4.4.1 Linux headless editor import, main-scene startup and `tests/smoke.gd`. The automated checks load each stage, check enemy counts and obstacle tests, generate a projectile, collect health, reload, display game over, unlock the next mission and write save data. Detailed output is in `logs/`. This is not an end-to-end playthrough, screen/visual inspection, Android test, export, full gameplay validation, or performance benchmark. Earlier attempted import found the original embedded Ogg streams are Opus, not Vorbis; they were moved to non-imported source files and reimport completed without those errors.

### Not complete / known limitations
- No unique implemented stage mission objectives (survivor rescue, intelligence, installations), cinematic story animation, narration, level previews, full ending or independently editable level scenes.
- Sprites do not supply faithful four-direction full-frame animation; player frame selection is basic, enemy sprites are essentially static; separate face/body layers and face-consistent animation are not implemented. Four-angle face references are missing.
- Enemy cover selection, peeking, reloading, searching, coordination, death animations, and full tactical behavior are not implemented. Player crouch only reduces damage and movement speed; cover is not a complete contextual cover system. Obstacles do block projectiles.
- Combat, hit detection, animations, assets, lighting and VFX are first-pass, not professional/AAA. Weapon switching and per-player equipment/customization are incomplete; inventory, many pickup categories, consumable healing and original workshop features need further work.
- Co-op and touch are implemented but not manually verified; co-op has one shared camera and no split-screen, and touch lacks full parity. Needs Android testing and proper input configuration.
- No functional sound effects/music, mixer or licensing audit. No APK or Windows build.
- No end-to-end test of any level or scripted test of actual navigation/completion, no interactive test of every mechanic, no performance audit.

### Next steps
1. Verify actual visual render and playtest all stages; repair collision, input and camera issues; add integration tests for combat and progression.
2. Replace scripted rectangles with five editable level scenes and implement distinct objective systems and final boss behavior.
3. Implement real contextual cover and enemy tactical state machine, then proper authored animation resources and separated original facial layers with real available views.
4. Complete per-player equipment, combat, loot, local co-op, touch UI, audio, story, accessibility and saving.
5. Perform full Godot desktop and Android testing, profile performance, document licenses and export only after passing.
