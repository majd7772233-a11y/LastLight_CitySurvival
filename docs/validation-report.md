# Validation Report — 2026-12-03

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
| Main-menu and HUD viewport layout | PASS | Rectangle containment assertions for title, Start button, inventory, objective, and interaction prompt |
| Total automated assertions | **PASS — 67** | `TEST_RESULT: PASS — 67 assertions` |

Command used for the complete test suite:

```powershell
& 'D:\Programs\Godot_v4.7.1\Godot_v4.7.1-stable_win64_console.exe' --headless --path . res://tests/vertical_slice_test.tscn
```

## Not run / remaining gates

- **Rendered visual review:** PARTIAL. The supplied `Screenshot_140.png` was inspected and confirmed the pre-fix state (title artwork/footer only). The corrected menu and HUD geometry now pass viewport containment checks at 1600×900. A `PrintWindow` capture of the packaged test process shows the in-game HUD and Arabic objective text, but a fresh pixel capture of the corrected main menu was not obtained. Lighting quality and full Arabic glyph shaping remain unreviewed.
- **Hands-on playtest:** PARTIAL. A separate UI-fix test build opened and remained responsive, and its HUD was captured. Real keyboard/mouse gameplay, interaction reach, combat feel and a complete mission playthrough remain unverified. The test process was left running; a working-set sample reached approximately 842 MB, so no additional GUI instance was launched.
- **Windows release export:** PASS. The original Windows x86_64 build is recorded below. A later UI-fixed clean build is recorded in the addendum at the end of this report.
- **Packaged launch:** PASS. The original build and the clean UI-fixed build both completed headless startup/quit checks with exit code 0. The separate UI-fix test build opened as a responsive GUI process. Sustained FPS/performance profiling remains NOT RUN.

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

## Main-menu and HUD layout correction — 2026-12-03

### Root cause

- The supplied `C:\Users\Magd\Documents\Lightshot\Screenshot_140.png` showed only the title key art and footer; the title, subtitle and menu panel were outside the visible client area.
- Runtime geometry inspection measured the title around `x=1666` and the Start button around `x=1690` in a `1600×900` viewport.
- The dynamic `Control` nodes were assigned positions before being parented. Godot recalculated their layout when `add_child()` ran, shifting the controls outside the viewport. The same ordering pattern affected the HUD helper functions.

### Changes

- Reordered creation so menu labels/panels are parented before their anchors, offsets, position and size are assigned.
- Updated the HUD panel/label/progress helpers to parent controls before applying their local geometry; corrected bottom, center and centered-top offsets.
- Kept the project startup scene as `res://scenes/main_menu.tscn`.
- Removed the temporary Enter-to-start shortcut so the game only starts through the explicit Start button.
- Refined Arabic menu/objective help text, including the Space jump key, and corrected the pause label spelling.

### Geometry and regression evidence

- Viewport used by Godot: `1600×900`.
- Menu title: `[66, 78, 690, 112]`; Start button: `[90, 410, 350, 48]`; both rectangles are fully inside the viewport.
- HUD inventory panel: `[1207, 782, 365, 92]`; objective panel: `[28, 194, 365, 126]`; interaction prompt: `[490, 750, 620, 42]`; all remain inside the viewport.
- Godot editor/import scan: **PASS**, exit code `0`.
- Vertical-slice regression suite: **PASS — 67 assertions**, exit code `0`; includes new viewport-containment checks for the menu title, Start button, inventory text, objective text and interaction prompt.
- Diff whitespace validation: **PASS** (`git diff --check`).

### Clean UI-fixed Windows build

- Artifact: `builds/windows/LastLight_CitySurvival_UIFix_Final.exe`.
- Export: **PASS**, Godot 4.7.1 stable Windows Desktop Release, x86_64.
- Size: `110,986,976` bytes.
- SHA-256: `73b208e920e046ff8eb6ebefb15636b38cd625405aa399b4e7f79ac88f960fd6`.
- PE machine: `0x8664` (Windows x86_64); embedded PCK marker `GDPC` detected at offset `45,862,459`.
- Packaged headless startup/quit: **PASS**, exit code `0`; log: `D:\Tools\Godot\Downloads\LastLight_final_packaged_headless.log`.
- The clean final artifact was not opened in another GUI process because the separate GUI test instance was already using approximately 842 MB of working memory. The captured UI-fix GUI evidence is `D:\Tools\Godot\Downloads\LastLight_UIFix_game_hud.jpg`; it shows the gameplay HUD, not the main menu. The corrected main-menu positions are verified by the runtime geometry assertions, while a new full visual capture of the main menu remains outstanding.
