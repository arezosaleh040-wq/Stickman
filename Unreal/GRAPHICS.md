# Stickman graphics target

## Current mobile renderer
The project is configured for Mobile Deferred shading with Mobile HDR enabled. This is aimed at a dynamic open-world city with multiple moving lights and detailed materials. It must be compiled and profiled on target devices before release.

## Quality presets
The project exposes a Blueprint-callable `UStickmanGraphicsSettings::ApplyGraphicsPreset` function:
- 0: Low
- 1: Medium
- 2: High
- 3: Epic

A future graphics menu can call this function. The Android Epic scalability overrides are in `Config/Android/AndroidScalability.ini`. The engine's normal device profiles and lower quality tiers are intentionally preserved.

## Visual production targets
1. Use physically based materials with believable Base Color, Roughness, Metallic and Normal maps.
2. Use high-quality authored meshes, weighted normals, clean UVs, and sensible LOD chains.
3. Build a small, well-lit district first; use HLOD, occlusion, instancing and streaming before expanding the city.
4. Use baked lighting only for static areas where it helps; use carefully limited movable lights for streetlights, vehicles and time-of-day effects.
5. Use reflection captures / supported mobile reflections, decals and post-processing sparingly.
6. Use foliage cards and LODs for trees; avoid excessive translucent leaves and overlapping effects.
7. Profile GPU, CPU, memory and thermal behavior on real Android hardware. Reduce resolution, shadow distance and foliage density before sacrificing material readability.

## Features that must not be assumed
- Nanite is not supported by the normal Mobile Renderer.
- Lumen on Android requires the experimental Desktop Renderer / Vulkan SM5 path and only works on supported high-end GPU families. Epic warns about a significant performance cost and does not recommend shipping it as a standard mobile path.
- Android Desktop Renderer support is experimental. It is a separate high-end test target, not the default build configuration.

## Validation still required
This repository currently contains source and configuration only. The project has not yet been opened, compiled, rendered, or profiled in Unreal Editor. No visual-quality claim or Android performance target can be confirmed until the project has a generated map, real assets, and device testing.
