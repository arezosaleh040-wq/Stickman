# Stickman — Unreal Engine 5 track

This folder is the separate planning and migration track for the Unreal Engine 5 version of Stickman.

## Safety of the existing project
- The current Godot project remains unchanged on `main`.
- Unreal work is isolated on the `ue5-prototype` branch.
- Do not delete or overwrite the Godot scenes, scripts, or export settings during migration.

## Target
A third-person / first-person-capable, offline, open-world city adventure for Android, designed around scalable mobile rendering.

## First playable milestone
1. Create a native Unreal Engine 5 project using the Third Person template.
2. Set the target platform to Android and start with Mobile / Scalable settings.
3. Build a small test district before attempting a large open world.
4. Add a responsive character controller, camera switching, and touch controls.
5. Add one drivable vehicle and a small pedestrian test area.
6. Add save/load for player position and basic progress.
7. Profile on a real Android device before increasing visual quality or world size.

## Visual direction
- Realistic materials, believable lighting, shadows, and atmospheric depth.
- Detailed city assets with level-of-detail (LOD) and occlusion.
- Mobile-first performance: scalable quality settings, baked lighting where appropriate, and careful texture / draw-call budgets.
- Nanite, Lumen, and desktop-only rendering features must not be assumed to work on the target phone; validate every feature against the selected Android device and Unreal version.

## Important build limitation
GitHub can store source files and run suitable automation, but it does not host the Unreal Editor. A native Unreal project, Android SDK/NDK setup, packaging, and device testing require a compatible development machine or a properly configured cloud workstation. This folder is a migration plan, not yet a compiled Unreal project or APK.

## Next engineering tasks
- Confirm the exact Unreal Engine version and Android device target.
- Create the native `.uproject` and starter map in Unreal Editor.
- Add project files and assets with Git LFS for large binary content.
- Configure Android packaging and validate a development build on-device.
