# Production Brief — Vertical Slice 01

**Type:** first-person survival-horror gameplay slice
**Target:** Godot 4.7.1 desktop, offline
**Hardware target:** Intel Iris Xe / 16 GB RAM class
**Art direction:** stylized coastal industrial decay; cold fog and restrained amber practical lighting
**Unit convention:** 1 Blender unit = 1 metre
**Export:** GLB, +Y up, baked transforms, metallic-roughness PBR materials
**Primary route:** western safe edge → main avenue → service yard → generator courtyard → relay tower

## Hero and standard assets

- Signal tower, diesel generator and radio relay console.
- Road barricade, streetlamp, supply crate, fuel can and abandoned sedan.
- Environment façades, road dressing, service-yard details and collision proxies are generated procedurally in Godot.
- The original infected character is assembled from low-poly procedural meshes.

## Budgets and optimization

- Hero static prop target: 2k–8k triangles.
- Standard prop target: 300–2k triangles.
- Background module target: 100–800 triangles.
- Character target: 1k–5k triangles.
- Shared materials, coarse primitive colliders, bounded enemy count and a small local-light budget.
- Godot Mobile renderer; no real-time GI or volumetric fog in this slice.

## Implementation status

- [x] Project and device/tool baseline.
- [x] Visual direction and mission route.
- [x] Procedural Blender asset generator and eight GLB exports.
- [x] Godot GLB import checks and visible-mesh checks.
- [x] Procedural coastal street and service-yard environment.
- [x] First-person controller, interactions and resource pickups.
- [x] Generator → relay → transmission objective chain.
- [x] Infected AI states, damage, stagger, chase and death.
- [x] Arabic/English main menu and HUD; Arabic source strings repaired and validated.
- [x] Persistent language, mouse sensitivity and master volume settings.
- [x] Original procedural audio and ambient loop.
- [x] Automated headless validation: 62 assertions pass.
- [ ] Desktop visual QA and hands-on mouse/keyboard playtest.
- [ ] Windows release export and launch test (export templates not installed at validation time).

## Acceptance criteria for this slice

1. Main menu and game scene load without script/import errors.
2. The player can collect resources and activate the mission chain in the intended order.
3. The relay cannot be repaired before the generator and required parts are ready.
4. Transmission completion and zero-health failure both produce a terminal run state.
5. The infected can detect, pursue, receive damage, stagger, recover and die.
6. Arabic and English menu text are valid Unicode and update dynamically.
7. User language, mouse sensitivity and master volume persist between launches.
8. Generated GLB resources load and contain visible mesh instances.

## Next production pass

Perform a real rendered review at the target 1600×900 window and at a smaller window size. Verify Arabic shaping/alignment, interaction reach, collision boundaries, flashlight visibility, enemy navigation around obstacles and frame time on the target laptop. Install the matching Windows x86_64 export template, export a release build, and launch it outside the editor.
