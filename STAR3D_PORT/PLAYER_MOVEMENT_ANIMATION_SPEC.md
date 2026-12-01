# Stickman — Star3D player movement and animation upgrade

Target: Star3D Game Engine for Android  
Workspace branch: `star3d-port`  
Source game: original Godot project on `main`

> This is the first engine-independent implementation brief for the Star3D port. It does not claim that Star3D code, imported assets, runtime behavior, or an APK have already been created or tested. Confirm the installed Star3D build and its native component/API names before writing engine-specific scripts.

## Goal

Upgrade the original Stickman character so walking, running, jumping, falling and landing feel responsive, weighty and polished. Preserve the existing character identity, controls, camera options and gameplay. Do not replace the game with a new sample project.

## Locomotion feel

- Smooth acceleration from idle to walk and run; avoid instant full-speed movement.
- Smooth braking when input is released, with a short, controllable stopping distance.
- Turn the body toward the movement direction with damped rotation; use a quicker turn-in-place response when almost stationary.
- Blend idle, walk and run continuously from horizontal speed rather than switching abruptly.
- Keep foot plants aligned with ground movement; adjust animation playback rate modestly to reduce foot sliding.
- Use separate tuning for ground movement and air steering.
- Prevent movement input from causing unintended vertical velocity changes.

## Jump and landing state machine

Use explicit states: GROUNDED, JUMP_PREPARE, RISING, APEX, FALLING and LANDING.

1. **Jump prepare:** brief anticipation pose only when it does not make input feel sluggish.
2. **Take-off:** apply one controlled jump impulse when grounded; do not repeatedly apply it while the button is held.
3. **Rising:** extend legs and lift arms naturally; blend toward a compact pose near the apex.
4. **Apex:** soften vertical animation and transition cleanly into falling.
5. **Falling:** use a stable silhouette and modest arm/leg adjustment.
6. **Landing:** detect actual physics ground contact, absorb impact through knees/hips, then blend back to idle or locomotion.
7. Trigger landing once per airborne-to-grounded transition, not every frame while grounded.

Input quality:
- Add a short jump input buffer so a press just before landing can be accepted on landing.
- Add a very short coyote-time grace period after leaving an edge, if supported by the controller design.
- Releasing jump may reduce upward travel only if Star3D's physics/controller API supports safe variable-height jumping; otherwise use a fixed, consistent jump.
- Do not let the jump animation state override the physics controller's grounded result.

## Animation clips and starting authoring targets

| Clip | Target duration | Key requirements |
|---|---:|---|
| Idle | 2.8–4.0 s loop | Subtle breathing and weight shifts |
| Walk | 0.9–1.2 s loop | Clear alternating foot plants and opposite arm swing |
| Run | 0.55–0.75 s loop | Longer stride, stronger arm drive, slight forward lean |
| Start | 0.2–0.35 s | Weight shift and push-off |
| Stop | 0.25–0.4 s | Braking steps and torso settle |
| Turn | 0.25–0.45 s | Feet, hips, torso and head turn in sequence |
| Jump prepare | 0.12–0.18 s | Small knee bend and arm preparation |
| Take-off | 0.12–0.2 s | Clear leg extension and push-off |
| Rise/apex | 0.3–0.6 s | Natural airborne pose and softened apex |
| Fall | variable | Controlled pose matching descent |
| Landing | 0.2–0.35 s | Impact absorption and recovery |

Use short cross-fades (starting around 0.10–0.18 s) between compatible locomotion clips. Tune durations against the imported rig and actual movement speed.

## Camera polish

- Preserve both first-person and third-person modes from the original game.
- In third-person, use restrained run bob and a subtle landing response; avoid strong shake.
- In first-person, keep the camera stable and avoid exaggerated vertical bounce.
- Keep camera smoothing independent from character physics so it cannot delay collision response.

## Acceptance checks

- Character starts moving smoothly and stops without sliding excessively.
- Walk/run transitions do not pop or visibly snap.
- Jump input produces one take-off, one airborne sequence and one landing.
- No repeated jump impulse while the jump button remains held.
- Landing is triggered only after real ground contact.
- Character does not sink into or hover above the floor during the animation.
- Movement remains controllable at low and high frame rates.
- Touch controls work in both portrait/landscape layouts supported by the project.
- Test on the actual Android phone, not only in editor preview.

## Work status

- [x] Created an isolated `star3d-port` branch from the original `main` branch.
- [x] Documented the intended movement and animation upgrade.
- [x] Verified the official `ThirdPersonController3D` behavior fields and camera/joystick/jump parameters in the Star3D source.
- [ ] Import the original Stickman rig and compatible idle/walk/run/jump clips (placeholder capsule is currently used).
- [x] Configured the built-in `ThirdPersonController3D` on a capsule player placeholder with joystick, jump/run touch controls and orbit camera.
- [ ] Integrate with the original game's camera and touch controls.
- [ ] Test movement, animation blending and physics on Android.
- [ ] Build and verify an APK.

The original Godot `main` branch is preserved and unchanged by this planning file.
