# Stickman — ITsMagic Engine 2.0 PRO migration

## Safety of the original project

This is a migration workspace based on the existing Godot project. The `main` branch remains the original playable Godot game. Do not delete or replace its files while porting.

## Important engine boundary

Godot `.tscn` scenes, `.gd` GDScript files, project settings and Godot nodes are not native ITsMagic project files. ITsMagic 2.0 uses its own scene/object/component workflow and Java, Lua or NoCode scripting. A text-level rename or copying the Godot files cannot produce a working ITsMagic game.

ITsMagic officially lists import support for:
- Models: OBJ, FBX, glTF, GLB, DAE, BLEND, 3DS, STL, PLY and 3MF.
- Animations: FBX, glTF, GLB, DAE and BLEND.
- Textures: PNG, JPG, WebP, TGA, TIF, BMP and HEIF.
- Audio: common formats including MP3, WAV, OGG, FLAC, AAC and M4A.

The current repository contains Godot source scenes and scripts, but no dedicated model/texture asset library. Much of the world is generated procedurally at runtime by `scripts/world.gd`. Those generated meshes/materials need to be exported to supported interchange assets or rebuilt in ITsMagic; they cannot be imported by copying the GDScript.

## Source-to-target migration map

| Existing Godot source | What it owns | ITsMagic port work |
|---|---|---|
| `scenes/main.tscn`, `scripts/world.gd` | City layout, house, park, roads, parked cars, vegetation, day/night, lighting and world atmosphere | Rebuild the world as ITsMagic scenes/objects; export reusable meshes to GLB/FBX/OBJ and textures separately; recreate lighting, terrain, fog and post-processing in PRO |
| `scenes/player.tscn`, `scripts/player.gd` | Player movement, first/third-person camera, mobile controls, interactions, inventory, jobs, shop, vehicle and settings | Recreate controller, camera, touch UI, physics and gameplay logic using ITsMagic components and Java/Lua |
| `scripts/npc.gd`, `scripts/police.gd` | NPC appearance, movement, schedules and reactions | Import rigged characters/animations and rebuild navigation, schedules and AI |
| `scripts/game_state.gd`, `scripts/save_system.gd` | Persistent state, money, progression and save/load | Rebuild persistent data and save/load using ITsMagic's supported file/data APIs |
| `scripts/interactable.gd`, `scripts/door_portal.gd`, `scripts/hinged_door.gd` | Interactions, doors and portals | Rebuild interaction components, triggers and physics |
| `scripts/audio_manager.gd` | Audio routing and playback | Import audio and recreate spatial audio/mix behaviour |
| `scenes/splash_screen.tscn`, `scripts/splash_screen.gd` | Startup screen and transition | Rebuild the startup scene and loading transition |

## Port order

1. Confirm the installed ITsMagic PRO build and create a native blank project in the app.
2. Establish one small round-trip test: import one GLB model, one texture and one audio file; confirm scale, materials, animation and Android performance.
3. Build the player controller and camera before moving the full city.
4. Rebuild/export the house and a small city block; validate collision and indoor/outdoor transitions.
5. Port vehicles, NPCs, interaction systems, gameplay systems, audio and save/load in independent testable stages.
6. Add PRO rendering features (cascaded shadows, SSAO/contact shadows, atmospheric haze/fog, color grading and restrained bloom) after the base scene is stable.
7. Profile on the target Android phone, then export and install a test APK.

## Current status

- [x] Created an isolated migration branch; the original `main` branch is preserved.
- [x] Audited the repository structure and identified the Godot source systems.
- [x] Identified the main migration blocker: most world geometry is procedural Godot code, not reusable model files.
- [ ] Native ITsMagic project created and opened.
- [ ] Asset export/import test completed.
- [ ] Player controller and camera ported.
- [ ] World, house, roads and park ported.
- [ ] NPCs, vehicles and gameplay systems ported.
- [ ] ITsMagic visual effects configured and profiled.
- [ ] Android APK exported and tested.

## What is needed to continue

The ITsMagic PRO app must be available to create and validate a native project. A Godot source repository alone does not provide the ITsMagic editor's native project structure or validate its runtime APIs. Once the native starter project or its project files are available, this branch can hold the actual port. Until then, this branch is a migration map, not a playable ITsMagic build.
