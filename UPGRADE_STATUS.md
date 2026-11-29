# Stickman upgrade status — Godot main

This file tracks the upgrades applied to the original Godot game on `main`.
The goal is to evolve the existing Stickman project, not replace it with a separate game.

## Ported into the original Godot project

- [x] Keep the original Godot project, main scene, player, save system, inventory, jobs, shops, missions, police/wanted system, audio, touch UI and camera switching.
- [x] Start a first-time player at the personal home location; the Play From Home option returns the player home while Continue uses the saved position.
- [x] Build a two-storey player home with collision-backed outer walls and floors, an upper level, stair treads, windows and interior lighting.
- [x] Furnish the ground floor with a living room, L-shaped kitchen, island, sink, stove, fridge and dining area.
- [x] Furnish the upper floor with bedrooms, wardrobe and study desk.
- [x] Add an animated, interactable front door and a green "YOUR HOME" marker.
- [x] Polish the villa facade with layered roof trim, framed reflective windows, entrance canopy, columns, warm sconces, a paved terrace, entry steps, garden path, shrubs, planters and path lights.
- [x] Add interior finish details including rugs, wall art, a dining chandelier, kitchen cabinet fronts, handles and accent lighting.
- [x] Add a large dedicated city park in the north-west district with intersecting and loop paths, a fountain, 20 wind-animated trees, benches, planters, a small play structure, lamps and a sign.
- [x] Move dense decorative trees out of the street corridors so the park is the main planted area.
- [x] Add a separate large south-east parking lot with marked bays, a wide driving aisle, 10 parked cars, lighting and a sign.
- [x] Add facade details to procedural city buildings: window frames, corner trims, entrance canopies, cornices and balcony elements.
- [x] Improve procedural traffic-car materials and geometry details: metallic paint, glass, bumpers, grille, mirrors, handles, lamps, wheels and hubs.
- [x] Give town residents more varied skin, hair, clothing and footwear, with face details and optional backpacks.
- [x] Preserve the two existing pedestrian overpasses and the existing circular roundabout.

## Existing systems retained

- First-person / third-person camera switching.
- Touch controls, editable control layout and mobile HUD.
- Walking, sprinting, crouching, jumping, stamina, parkour and stair assistance.
- Existing procedural player model and movement animation.
- Existing residents/NPC routines, interaction/dialogue and collision avoidance.
- Existing roundabout traffic, world clock, sun and moving cloud/bird systems.
- Existing inventory, storage chest, wallet/bank balance, jobs, shops, missions, police response and save/load.

## Known limits / next production work

- The house, city facades, park and cars are built from procedural Godot meshes and materials. The house now has a more finished modern-villa presentation, but it is still not a photorealistic authored asset.
- The mobile project remains on Godot's GL Compatibility renderer for broad Android support; it does not run Unreal Engine 5 rendering.
- The two pedestrian bridges and existing roundabout were retained; the older roundabout already had no colored cube props.
- Verify the house's stair traversal, door clearance, NPC/vehicle paths and performance on the actual Android phone during hands-on playtesting.
- Further art quality requires authored vehicle and character meshes, rigged animations, PBR textures, improved interiors, and profiling on target devices.

## Validation record

- Godot headless import and main-scene check: successful for commit `2a98ae86ef4c59b10c66e7cf138a69739155865d`.
- Android debug APK workflow: successful for the same commit.
