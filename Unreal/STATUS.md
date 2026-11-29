# Unreal prototype status

## Added
- Initial Unreal project descriptor and C++ runtime module.
- Third-person character base with follow camera, movement, look, and jump.
- Prototype Game Mode.
- HDR-enabled Mobile Deferred rendering configuration for dynamic city lighting.
- Android Epic scalability overrides for view distance, shadows, anti-aliasing, post-processing, textures, foliage, and detail.
- Blueprint-callable graphics preset helper (Low / Medium / High / Epic).

## Not yet complete
- No Unreal Editor-generated map, Blueprint assets, production character mesh, animation set, materials, lighting setup, city assets, vehicle, NPCs, UI, save system, or Android APK exists yet.
- The source scaffold and graphics settings have not been compiled or visually tested in Unreal Editor.
- The project needs real assets, a lighting pass, LOD/HLOD, streaming, and Android device profiling.
- Lumen / Nanite are not enabled in the normal Android build. Android Desktop Renderer + Lumen is an experimental optional research path, not a safe default.

## Required validation
1. Open `Unreal/StickmanUE.uproject` using a compatible Unreal Engine 5 installation.
2. Generate project files and compile the C++ module.
3. Create a test map and apply the Epic graphics preset.
4. Test Mobile Deferred on the target Android device; fall back to Mobile Forward if a specific device/driver has compatibility or performance problems.
5. Measure frame time, memory, heat, and battery use before increasing view distance or effects.
