# Technical Design

## Runtime

- Engine: Godot 4.7.1 Stable.
- Language: GDScript 2.
- Renderer: Mobile.
- Main scene: `res://scenes/main_menu.tscn`.
- Autoloads: `GameState`, `AudioManager`.
- Fixed physics tick: 60 Hz.

## Authoritative state

`GameState` owns health, stamina, flashlight charge, inventory, generator power, relay repair, transmission progress, language preference, mouse sensitivity, master volume and run outcome. UI reads those values through signals; it does not own gameplay state.

## Mission state machine

- `0 / SCAVENGE`: collect one fuel canister, two fuses and one signal coil.
- `1 / GENERATOR`: all required parts are present; start the generator.
- `2 / RELAY`: repair the relay after generator startup.
- `3 / TRANSMIT`: hold the relay online and survive the 12-second window.
- `4 / COMPLETE`: transmission confirmed.
- `FAILED`: player health reached zero.

## Physics and collision

- Player and infected: `CharacterBody3D` with capsule collision.
- Buildings and props: `StaticBody3D` with primitive box/capsule proxies.
- Interactables: `Area3D` query regions, read by the player's camera ray.
- Render meshes are not used as dynamic concave colliders.

## AI and combat

The infected uses a bounded state machine: idle, patrol, investigate placeholder, chase, attack, stagger and dead. It uses direct steering rather than a baked navigation mesh in this slice. Damage triggers knockback and a short stagger; lethal damage plays a fall tween before cleanup.

## Performance policy

- Shared materials and preloaded GLB assets.
- No unbounded object spawning; transmission waves are capped.
- Small local-light budget; at most one shadowed player flashlight.
- Conventional distance fog instead of volumetric simulation.
- HUD changes are signal-driven rather than rebuilding every frame.

## Preferences

`user://settings.cfg` stores language (`display/language`), mouse sensitivity (`controls/mouse_sensitivity`) and master volume (`audio/master_volume`). Defaults are Arabic, 0.0018 sensitivity and 0.8 linear master volume. Mission state resets on a new run; campaign save/load is a later milestone.

## Validation strategy

1. Godot editor import/parse check.
2. Headless main-menu and game-scene instantiation.
3. Arabic Unicode, language switching and preference persistence checks.
4. GLB import and visible-mesh checks.
5. Mission state and resource-gating invariants.
6. Enemy chase, stagger, recovery, death and cleanup checks.
7. Desktop visual/manual QA and Windows release launch remain separate acceptance gates.
