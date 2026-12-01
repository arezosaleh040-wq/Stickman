# ITSMAGIC_PROJECT — Stickman

This folder is the dedicated workspace for the native ITsMagic Engine 2.0 PRO port of Stickman.

## Important status

This is a source-control workspace, not a native ITsMagic project yet. Do not treat it as an installable game or APK. Native project files must be created and validated with the ITsMagic editor/runtime. The original Godot game remains on the `main` branch and is not replaced.

## Planned layout

```
ITSMAGIC_PROJECT/
├── README.md
├── assets/
│   ├── characters/
│   ├── animations/
│   ├── environment/
│   ├── materials/
│   ├── textures/
│   └── audio/
├── scripts/
│   ├── player/
│   ├── npc/
│   ├── world/
│   └── systems/
├── scenes/
│   ├── test_character/
│   ├── test_sky/
│   └── world/
├── docs/
└── build/
```

## Import formats

Prepare interchange assets in formats supported by the target ITsMagic build:
- 3D models: GLB/glTF, FBX, OBJ and other formats confirmed by the installed editor.
- Skeletal animation: FBX or glTF/GLB.
- Textures: PNG, JPG or WebP.
- Audio: WAV, OGG or MP3.

Always verify import support, skeleton mapping, scale, materials and animation playback in the actual target build before committing an asset as production-ready.

## Port milestones

1. **Native project verification** — create a blank project in ITsMagic PRO and record its version/build.
2. **Character prototype** — import one rigged Stickman character and validate idle, walk, run, jump, fall, land, crouch and sit transitions.
3. **NPC prototype** — reuse compatible animation clips and validate navigation-driven blending.
4. **Sky prototype** — build moving cloud layers and day/night lighting, with mobile quality presets.
5. **World prototype** — import/rebuild a small section of the existing city and house.
6. **Gameplay port** — controller, camera, touch UI, interactions, vehicles, inventory, jobs, shop, missions and save/load.
7. **Android validation** — profile on the target phone, export APK from ITsMagic and test installation.

## Current checklist

- [x] Dedicated ITsMagic workspace folder added to the migration branch.
- [ ] Native ITsMagic project files supplied/created.
- [ ] First rigged character and animation test imported.
- [ ] Moving cloud and sky test imported.
- [ ] Player/NPC controllers implemented and tested.
- [ ] Original world and gameplay systems ported.
- [ ] Android APK exported and tested.

## Related specifications

- [Animation and dynamic sky upgrade](../ITSMAGIC_MIGRATION/ANIMATION_SKY_UPGRADE.md)
- [Overall porting plan](../ITSMAGIC_MIGRATION/PORTING_PLAN.md)
