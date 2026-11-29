# Stickman — Realistic AAA-inspired visual target

The visual direction is **grounded, cinematic, and realistic**, taking broad inspiration from the environmental detail of large open-world games, the material/lighting quality of modern action games, and the readable vehicle presentation of racing games. Do not copy protected game assets, characters, maps, logos, or exact UI.

## Art direction
- Real-world proportions and believable scale for streets, doors, vehicles, sidewalks, street furniture, and buildings.
- PBR materials with carefully authored roughness, metallic, normal, and ambient-occlusion detail.
- Dense but controlled city dressing: road markings, curbs, signs, windows, balconies, cables, drains, traffic lights, benches, bins, and varied storefronts.
- Natural sky, sun angle, atmospheric perspective, distant skyline, and a restrained day/night cycle.
- Trees and plants with varied silhouettes, convincing leaf materials, wind animation, and distance-based LOD.
- Vehicles with clean silhouettes, detailed wheels, glass, paint, headlights, brake lights, and believable suspension/handling animation.
- Character models with realistic proportions, layered clothing materials, facial detail, and high-quality locomotion/idle animations.
- Cinematic camera composition and restrained color grading; avoid excessive bloom, oversaturated neon, and fake plastic materials.

## Reference-quality pillars
1. **Environment:** broad natural vistas and dense, believable city detail.
2. **Lighting:** strong sun/sky balance, contact shadows where supported, warm/cool contrast, and carefully placed practical lights.
3. **Materials:** physically plausible surfaces, visible micro-detail at close range, and material variation to avoid repetition.
4. **Vehicles:** reflective but controlled paint/glass, detailed wheels, road contact, and readable motion.
5. **Animation:** responsive character locomotion, foot contact, turning, starts/stops, and vehicle suspension.
6. **Atmosphere:** sky, haze, distant objects, weather variation, and subtle environmental motion.

## Mobile-first quality strategy
The goal is the highest visual quality the target phone can sustain, not blindly enabling every expensive PC/console feature. Maintain separate Low, Medium, High, and Epic tiers. The Epic tier is a development target until real device profiling proves it is stable.

- Use Mobile Deferred on supported Vulkan devices for dynamic lighting and decals.
- Keep a Mobile Forward fallback for devices/drivers where Deferred is unavailable or unstable.
- Use LOD/HLOD, occlusion, instancing, texture streaming, and world partition/streaming to manage a city.
- Prefer authored/baked lighting for static areas when it produces a better performance-quality balance.
- Keep shadow distance, dynamic light count, foliage density, and transparent effects under strict budgets.
- Test frame pacing, GPU time, CPU time, memory, heat, and battery drain on actual Android hardware.

## High-end experimental path
Android Desktop Renderer with Vulkan SM5 and Lumen may be evaluated as a separate experimental build only for compatible high-end devices. It is not the baseline Android configuration. Nanite is not available in the standard Mobile Renderer. Never promise a console/PC-equivalent result on a phone without measured evidence.

## Current implementation status
The repository currently contains rendering configuration and a C++ scalability helper only. There is not yet a playable Unreal scene, finished character, city, vehicle, production materials, lighting pass, animation set, or Android package. This document defines the art target; it does not claim those assets have been created or rendered.
