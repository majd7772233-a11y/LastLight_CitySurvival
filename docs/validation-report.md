# Validation Report — 2026-11-30

## Environment

- Engine: Godot 4.7.1 stable (`a13da4feb`).
- Renderer: Mobile.
- Project path at validation time: `E:\Projects\LastLight_CitySurvival`.
- Target architecture: Windows x86_64.

## Automated checks

| Check | Result | Evidence |
|---|---|---|
| Godot editor filesystem/import scan | PASS | `--headless --editor --quit`, exit code 0 |
| Main-menu resource and key art | PASS | Included in vertical-slice test |
| Arabic source text | PASS | Arabic Unicode code-point check |
| Arabic/English menu switching | PASS | Included in vertical-slice test |
| Settings controls | PASS | Sensitivity and volume sliders tested |
| Preference persistence | PASS | `user://settings.cfg` values read back |
| Infected AI | PASS | Chase, damage, stagger, recovery, lethal damage and cleanup |
| GLB assets | PASS | Eight GLB resources loaded; visible mesh instances confirmed |
| Mission logic | PASS | Resource gates, generator, relay, transmission, victory and defeat |
| Total automated assertions | **PASS — 62** | `TEST_RESULT: PASS — 62 assertions` |

Command used for the complete test suite:

```powershell
& 'D:\Programs\Godot_v4.7.1\Godot_v4.7.1-stable_win64_console.exe' --headless --path . res://tests/vertical_slice_test.tscn
```

## Not run / remaining gates

- **Rendered visual review:** NOT RUN. Headless checks validate scene construction and behavior, not image quality, Arabic glyph shaping at the target display size, or lighting composition.
- **Hands-on playtest:** NOT RUN. Movement, aim, interaction reach, combat feel and pause/resume need a real mouse and keyboard pass.
- **Windows release export:** NOT RUN. The matching Godot 4.7.1 export templates are not installed. The official all-platform template archive is 1,280,486,955 bytes; it was not downloaded as an unrequested 1.28 GB transfer. Godot requires export templates to create a release package.
- **Packaged launch and performance profiling:** NOT RUN. These follow a successful Windows export.

## Known scope limitations

- This is a compact vertical slice, not a complete campaign.
- Infected use direct steering, not obstacle-aware navigation meshes.
- No persistent campaign save/load exists; only user preferences persist.
- No performance benchmark from a packaged build has been recorded.

## Windows export preparation

A `Windows Desktop` export preset is included. After installing the matching Windows x86_64 templates through `Editor > Manage Export Templates`, export with:

```powershell
& 'D:\Programs\Godot_v4.7.1\Godot_v4.7.1-stable_win64_console.exe' --headless --path . --export-release 'Windows Desktop' 'builds/windows/LastLight_CitySurvival.exe'
```
