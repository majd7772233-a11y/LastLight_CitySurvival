# Design System — LAST LIGHT

## Creative intent

A tense, readable first-person survival experience in a fictional coastal industrial city. The player feels exposed in open streets, protected but never fully safe near warm practical lights, and increasingly pressured as the transmission cycle begins.

## Visual language

- Primary palette: cold slate, blue-green fog, oxidized iron and charcoal concrete.
- Accent palette: warning amber and restrained emergency red.
- Silhouette: damaged low-rise street walls frame a distant, unmistakable transmission tower.
- Surface hierarchy: wet road and puddles in the foreground; concrete and painted masonry in the midground; fog-softened tower and skyline in the background.
- Damage language: neglect, water stains, corrosion, broken glazing and improvised barriers; avoid random destruction everywhere.

## Spatial composition

1. Safe-house spawn on the western edge.
2. Main avenue as the navigation spine.
3. Service-yard detour for fuel and electrical parts.
4. Generator courtyard as a temporary tactical anchor.
5. Elevated relay/tower destination as the final encounter.

Navigation is supported by practical amber lights, cables, silhouettes and the tower beacon.

## Geometry and scale

- 1 Blender unit = 1 metre.
- Player standing height approximately 1.8 m.
- Main avenue includes two lanes and walkable shoulders.
- Door reference approximately 0.9 × 2.1 m.
- Repeated façades use a 4 m grid and props use a 0.5 m sub-grid.

## Materials and lighting

- Concrete: cool desaturated grey, high roughness, subtle water/dirt breakup.
- Painted steel: dark blue-green with chipped amber/oxide edges.
- Rust: dark orange-brown, rough.
- Glass: dark, low-reflection panes with rare emissive interiors.
- Practical lights pair visible fixtures with local illumination; emissive material alone does not light nearby surfaces.
- Night visibility uses local light pools, a low ambient floor and distance fog. Gameplay-critical interactables retain silhouette contrast.

## Actors and motion

- Player movement is physics-driven with explicit stamina and flashlight charge.
- Infected states: idle/patrol/investigate/chase/attack/stagger/dead.
- Movement is time-based, not frame-count based.
- Enemy movement is direct steering in this slice; obstacle-aware navigation is a future pass.

## Interaction and accessibility

- Arabic is the default language; English can be selected from the main menu.
- Health, stamina, flashlight charge, mission stage and inventory are explicit HUD state.
- Critical objectives are communicated through text and status, not color alone.
- Pause stops simulation and restores mouse capture on resume.
- User settings expose mouse sensitivity and master volume and persist between launches.

## Runtime constraints

Target the i5-1145G7, 16 GB RAM and Intel Iris Xe class device:
- Godot Mobile renderer.
- Limited dynamic lights and one shadowed player flashlight.
- Shared materials, repeated meshes and coarse collision proxies.
- No real-time global illumination, heavy volumetric fog or high-density physics debris in the first slice.
