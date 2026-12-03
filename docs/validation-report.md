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
- **Hands-on playtest:** PARTIAL. The packaged GUI opened and remained responsive. Real keyboard/mouse gameplay input, interaction reach, combat feel and a complete mission playthrough were not verified because the desktop host retained foreground focus during this session.
- **Windows release export:** PASS. Godot 4.7.1 stable Windows x86_64 Release export completed with exit code 0. The embedded-PCK executable is 110,985,520 bytes; see the detailed build record below.
- **Packaged launch:** PASS. The exported executable completed a headless startup/quit test with exit code 0 and opened as a responsive Windows GUI process. Sustained FPS/performance profiling remains NOT RUN.

## Known scope limitations

- This is a compact vertical slice, not a complete campaign.
- Infected use direct steering, not obstacle-aware navigation meshes.
- No persistent campaign save/load exists; only user preferences persist.
- No performance benchmark from a packaged build has been recorded.

## Windows export command

The `Windows Desktop` preset is ready and the matching Godot 4.7.1 templates are installed. The verified Release export was produced with:

```powershell
& 'D:\Programs\Godot_v4.7.1\Godot_v4.7.1-stable_win64_console.exe' --headless --path . --export-release 'Windows Desktop' 'builds/windows/LastLight_CitySurvival.exe'
```

## Windows x86_64 Release Build - 2026-12-03

### Export templates

- Official Godot template version: `4.7.1.stable`.
- Downloaded archive: `D:\Tools\Godot\Downloads\Godot_v4.7.1-stable_export_templates.tpz`.
- Archive size: `1,280,486,955` bytes.
- Archive SHA-256: `86409db6200b6f8fd3230989c2d2002851f3dd18acf11d7bdbafddf5a0dd0f72`.
- The download resumed from the existing partial byte-range files; completed parts were not downloaded again.
- Windows x86_64 debug/release templates and console wrappers were extracted and CRC/SHA-256 verified at `%APPDATA%\Godot\export_templates\4.7.1.stable`. `version.txt` reports `4.7.1.stable`.

### Release artifact

- Export command: `Godot_v4.7.1-stable_win64_console.exe --headless --path . --export-release "Windows Desktop" "builds/windows/LastLight_CitySurvival.exe"`.
- Result: **PASS**, exit code `0`.
- Artifact: `builds/windows/LastLight_CitySurvival.exe`.
- Size: `110,985,520` bytes.
- PE machine: `0x8664` (Windows x86_64).
- Embedded Godot PCK marker: `GDPC` detected.
- Artifact SHA-256: `f564c8c1cca5178c4a60093127241fd42e5eabd3f0dd25c2be293cd233bc9aef`.

### Runtime and regression checks

- Packaged headless startup: **PASS**, exit code `0`; log: `D:\Tools\Godot\Downloads\LastLight_packaged_headless_verified.log`.
- Packaged GUI startup: **PASS**. Window title `LAST LIGHT: CITY SURVIVAL`; process remained responsive at the latest inspection, with a working-set sample of approximately `388.4 MB`.
- Packaged runtime log: `%APPDATA%\Godot\app_userdata\LAST LIGHT- CITY SURVIVAL\logs\godot2026-12-03T14.39.19.log`; no `ERROR`, `SCRIPT ERROR` or `WARNING` markers found.
- Source regression suite: **PASS (62 assertions)**, exit code `0` after the export.
- Existing eight GLB models and the project's audio resources were included in the export pack.
- Rendered visual review, direct in-game input testing and a full mission playthrough remain unverified; the host desktop retained foreground focus during attempted UI interaction. Sustained FPS profiling was not performed.

The verified `.tpz` archive and the resumable downloader/installer scripts are retained under `D:\Tools\Godot\Downloads` for future rebuilds without another template download.
