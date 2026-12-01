# Stickman — character animation and living-sky upgrade

Target engine: ITsMagic Engine 2.0 PRO  
Workspace branch: `itsmagic-2-port`

> This document is an implementation specification for the native ITsMagic port. It is not a claim that the animations or effects have already been imported, run, or tested in the engine.

## Visual target

Keep the existing Stickman identity and proportions. The character should feel weighty and responsive rather than like a rigid toy. Use smooth transitions, foot contact, anticipation, follow-through and restrained secondary motion. Avoid exaggerated squash/stretch that changes the character's recognizable silhouette.

## Character animation set

Create one reusable humanoid rig and retarget the same animation library to compatible NPC rigs.

| Clip / state | Target duration | Required motion |
|---|---:|---|
| Idle | loop 2.8–4.0 s | Subtle breathing, small weight shifts, occasional head movement |
| Walk | loop 0.9–1.2 s | Alternating foot plants, opposite arm swing, pelvis rotation, slight torso counter-rotation |
| Run | loop 0.55–0.75 s | Longer stride, stronger arm drive, slight forward lean, clear airborne phase |
| Start running | 0.25–0.4 s | Weight shift, push-off, acceleration into run |
| Stop running | 0.25–0.45 s | Short braking steps, torso settles, return to idle |
| Jump anticipation | 0.12–0.2 s | Knees bend, hips lower, arms prepare |
| Jump take-off | 0.12–0.2 s | Feet push from ground, legs extend, arms lift naturally |
| Jump ascent / apex | 0.35–0.65 s | Legs tuck slightly; motion eases near apex |
| Fall | variable | Legs and arms react subtly to descent; maintain readable silhouette |
| Landing | 0.2–0.35 s | Feet contact, knees and hips absorb impact, torso settles |
| Crouch | 0.2–0.3 s | Controlled lowering with feet planted |
| Crouch idle | loop 1.5–2.5 s | Stable low pose and subtle breathing |
| Stand up | 0.2–0.35 s | Smooth return to upright |
| Turn in place | 0.25–0.5 s | Feet pivot in stages; hips lead torso and head |
| Sit down / stand | 0.4–0.7 s each | Controlled transition with believable weight shift |

Durations are starting authoring targets, not engine-enforced values. Tune them against the final rig and movement speed.

## Movement blending and responsiveness

- Blend walk/run using horizontal speed; do not switch abruptly at one exact speed.
- Scale walk/run playback rate modestly with actual velocity, while preserving foot contact as much as possible.
- Use a short cross-fade for locomotion changes (roughly 0.10–0.18 s).
- Interrupt jump anticipation if the player releases the jump input before take-off.
- Separate grounded, rising, falling and landing states; use physics-ground contact as the authority for landing.
- Prevent repeated landing triggers while the character remains grounded.
- Rotate the character toward movement direction with damped turning; allow a faster turn response while stationary.
- Keep camera motion subtle: small landing response and restrained run bob only. Do not induce strong camera shake.
- Use animation events or grounded-state checks for footstep audio; do not trigger footsteps from a fixed timer alone.
- NPCs should use the same locomotion blend logic, with varied playback rate and idle timing inside safe limits.

## NPC behaviour

- Give each NPC a small set of idle variants and slightly different walk/run rates.
- Blend between idle, walk and run based on navigation velocity.
- Use turn-in-place when a destination changes direction sharply.
- Keep animation state separate from navigation so a blocked NPC does not keep playing a full-speed walk cycle.
- Use the same jump/landing set only for NPCs that actually need to traverse uneven ground.

## Living sky and atmosphere

### Cloud layers
- Build at least two cloud layers at different heights and drift speeds.
- Use soft, volumetric-looking cloud shapes or layered billboard/mesh clouds supported by the target renderer.
- Move cloud layers slowly in different directions to create parallax.
- Avoid obvious tiling, repeated silhouettes and sudden cloud popping.
- Provide a lower-cost cloud setting for mobile performance.

### Sun, sky and time of day
- Synchronize sun direction, sky tint, ambient illumination and fog colour with the existing world clock.
- Use a gradual dawn/day/sunset/night colour transition rather than abrupt changes.
- Add restrained sun glow and light shafts only where the PRO renderer supports them efficiently.
- Keep night visibility playable; do not make the world completely black.

### Weather-ready hooks
- Keep cloud coverage, wind strength, fog density and precipitation as independent parameters.
- Start with clear weather and moving clouds; expose parameters for later weather states.
- Do not add rain or storms until their mobile performance and visibility have been tested.

## Mobile performance targets

- Prefer one shared rig and reusable animation clips for NPCs.
- Use animation LOD or reduced update rates for distant NPCs where supported.
- Reduce cloud detail and shadow distance on lower graphics presets.
- Avoid stacking expensive volumetric fog, SSAO, bloom and high-resolution shadows without profiling.
- Test first on the actual target Android device; editor preview alone is not sufficient.

## Native asset hand-off checklist

- [ ] Create or obtain a rigged character with clean humanoid bone hierarchy.
- [ ] Author and export clips in FBX or glTF/GLB.
- [ ] Verify skeleton scale, forward axis, root motion and animation loop seams after import.
- [ ] Import a single character and validate walk/run/jump blending in a small test scene.
- [ ] Validate collision capsule against the rig during crouch and landing.
- [ ] Build the two-layer cloud test scene and validate day/night transitions.
- [ ] Profile low/medium/high presets on Android.
- [ ] Only then integrate the assets into the full Stickman world.

## Current implementation status

- [x] Animation and atmosphere requirements documented in the isolated migration branch.
- [ ] Rigged character asset created.
- [ ] Animation clips authored and exported.
- [ ] Native ITsMagic animation controller implemented.
- [ ] Cloud and sky scene implemented in ITsMagic.
- [ ] Runtime and Android performance tested.

The original Godot game on `main` remains untouched by this specification.
