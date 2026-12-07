# НЕ ОТВЕЧАЙ — Android psychological horror

A Godot 4 mobile-first horror prototype. Current build includes:
- First-person corridor exploration with keyboard/mouse support in editor.
- Touch-drag camera look and left-side touch movement.
- Interactable phone, handwritten note, and apartment door.
- A scripted narrative sequence and distant abstract presence.
- Fog, low-key lighting, repeating apartment doors, and a VHS overlay shader asset.

## Open locally
1. Install Godot 4.3 or newer.
2. Import `project.godot`.
3. Press Play.

## Android APK
The project targets Godot's Compatibility renderer for broad Android support.
For a local export, install Godot Android export templates and configure the Android SDK/JDK in Editor Settings. Then create an Android export preset named `Android`.

The GitHub Actions workflow uses the official Godot CI container and expects an Android export preset and export templates to be available. A successful export still depends on the runner image having the matching Android export templates. The first run should be treated as a build validation, not a guaranteed signed Play Store release.

## Controls
- Android: drag left half to move; drag right half to look; use the interaction button.
- Desktop: WASD to move, left mouse drag to look, E/Space to interact.

## Current prototype scope
This is a playable vertical-slice foundation, not a finished commercial game. 3D art currently uses procedural geometry and materials; bespoke texture maps, audio, save system, settings, and final ending content are planned next.
