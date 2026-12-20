<img src="logo.svg" alt="" width="64" height="64">

# D4 DPS

A damage meter for Diablo IV. It reads the damage numbers on your screen and shows your DPS in a small overlay while you play. It doesn't read game memory, inject anything or change game files: it only looks at the screen, like you do.

- In-game overlay with your live DPS (`DPS: 64.70 B`), shown only while Diablo IV is in focus. Clicks pass through it.
- Handles every number size the game shows, from K to T and beyond, including values like `2,035,702T` and full numbers.
- Every fight is saved. A whole Pit, Tower, Nightmare Dungeon, Echoing Hatred or Helltide run counts as one session; other fights end after 10 seconds without hits.
- Compare two sessions: damage and DPS over time, lined up at the first hit, in absolute numbers or as a percentage.
- Records: biggest hit, peak DPS and best average, per session and overall.
- Works at any resolution and aspect ratio, ultrawide included.
- F9 shows or hides the window; it lives in the tray.

Windows 10 and 11 only, since Diablo IV runs on Windows. Run the game in borderless windowed mode so the overlay can show.

## Install

```powershell
scoop bucket add marsderp https://github.com/marsderp/scoop-bucket
scoop install marsderp/d4dps
```

New to Scoop? The [bucket's guide](https://github.com/marsderp/scoop-bucket#d4-dps) covers setting it up. Or download from the [latest release](https://github.com/marsderp/packages/releases?q=d4dps&expanded=true): `D4DPS_<version>_x64_portable.exe` runs from any folder with no install and keeps its data in a `data` folder next to it, and the `.msi` installs it into Program Files.

## Screenshots

The numbers shown are sample data.

<img src="screenshots/overlay.png" alt="D4 DPS overlay: DPS 64.70 B, 6.12 T total, 1:45, The Pit" width="200">

The overlay sits in the top left by default, clear of the minimap.

<img src="screenshots/live.png" alt="D4 DPS live view: rolling DPS, fight total, hits, biggest hit, peak DPS and recent hits" width="800">

Live view during a fight.

<img src="screenshots/sessions.png" alt="D4 DPS sessions: list of saved fights and the timeline of one Pit run" width="800">

Saved sessions with their timeline.

<img src="screenshots/compare.png" alt="D4 DPS compare: DPS over time of two Pit runs and a table of differences" width="800">

Two Pit runs side by side.

<img src="screenshots/records.png" alt="D4 DPS records: highest hit, peak DPS, best average DPS and most damage" width="800">

Your records.

<img src="screenshots/settings.png" alt="D4 DPS settings, each with a reset button" width="800">

Settings, each with its own reset.

## Source and license

D4 DPS is open source under GPL-3.0-or-later. Source code, issues and pull requests: [marsderp/d4-dps](https://github.com/marsderp/d4-dps).
