# Planet Orbit Concept Mode — Garmin Forerunner 55 Watch Face

A minimalist **Planet Orbit Concept Mode** Connect IQ watch face for the **Garmin Forerunner 55** (`fr55`), inspired by the attached concept timepiece images and structured around the architecture of [`designbycarlo/mc-garmin-fr55-clock`](https://github.com/designbycarlo/mc-garmin-fr55-clock).

## How to Read the Time
- **Center dot (Sun):** Fixed reference axis (`(104, 104)`, `r = 8 px`).
- **Inner larger planet (Hour):** Orbits at `r = 42 px` (`30°/hr + 0.5°/min` continuous sweep).
- **Outer smaller planet (Minute):** Orbits at `r = 73 px`, directly aligned with the 60-tick outer black chapter ring with `60 / 5 / 10 / ... / 55` minute markings.
- Even during exact eclipse alignment (e.g., 12:00 / 3:15 / 6:30), all three celestial bodies remain clearly separated (26 px gap center→hour, 18 px gap hour→minute, 6 px gap minute→dial rim).

## Design Research & FR55 Adaptation
- **Exact hardware constraints honored:** `208 × 208` round Memory-In-Pixel (MIP), **8 native colors**, API 3.4 / System 5, 96 KB watch face limit.
- **Zero dithering:** Uses only exact native FR55 colors (`#000000`, `#FFFFFF`, `#FF0000`, `#00FFFF`).
- **Zero heavy font bitmaps:** All geometry and micro-numerals (`MiniFont`) are drawn procedurally, leaving generous RAM headroom.
- **Precomputed trig geometry:** `OrbitGeometry` caches all 60 chapter-ring tick line endpoints (standard & concept lengths), 12 five-minute numeral coordinates, 12 five-minute dots, and stippled orbit tracks once inside `onLayout()`.
- **Eclipse layering for optional data:** When `Date + Battery` (or `+ HR`) is enabled, labels sit inside the calm vertical chords between the center Sun and Hour orbit and are drawn *before* the planets so moving planets cleanly eclipse them.
- **MIP-smart sleep mode:** Unlike AMOLED screens, MIP consumes near-zero power displaying static pixels. By default, the orbital dial stays visible in sleep mode (updating once per minute without seconds). Enable **Blackout Screen in Sleep Mode** to match the reference repo's blank-screen sleep behavior.

## Improvements Over Reference Repo (`mc-garmin-fr55-clock`)
- Standard `minApiLevel="3.3.0"` in `manifest.xml` (replacing deprecated/invalid `minSdkVersion`).
- Empty `<iq:permissions/>` — removes unused `Notifications`, `Positioning`, and `UserProfile` permissions.
- Pure Monkey C formatting (replaces non-Monkey-C regex `.replace(...)` call).
- Portable relative `${workspaceFolder}` paths in `.vscode/tasks.json` and `.vscode/launch.json`.
- Guarded `dc.setAntiAlias(true)` call (`if (dc has :setAntiAlias)`).

## Project Structure
```text
garmin-fr55-planet-orbit/
├── manifest.xml                       # fr55 target, minApiLevel 3.3.0, zero permissions
├── monkey.jungle                      # Build manifest pointer
├── .vscode/
│   ├── launch.json                    # Portable Monkey C launch config
│   └── tasks.json                     # Portable build & simulator tasks
├── source/
│   ├── PlanetOrbitApp.mc              # AppBase entry point + getApp() helper
│   ├── BaseFaceView.mc                # Shared sleep, cache, battery & HR logic
│   ├── PlanetOrbitView.mc             # 60-tick ring, 3-body dial, themes, overlays
│   ├── OrbitGeometry.mc               # Precomputed trig arrays (onLayout)
│   └── MiniFont.mc                    # 5-row run-length-merged pixel font
└── resources/
    ├── drawables/
    │   ├── drawables.xml
    │   └── launcher_icon.png          # 40x40 3:10 concept icon
    ├── properties/properties.xml      # Defaults (Classic Light, Pure Orbit)
    ├── settings/settings.xml          # Connect IQ mobile app settings
    └── strings/strings.xml            # Labels
```

## Customizable Settings (Garmin Connect IQ App)
- **Theme:** Light *(default)*, Dark
- **Chapter Ring Style:** Ticks + 5-Min Nums *(Concept, default — `60, 5, 10, ..., 55`)*, Minimal 60 Ticks, Ticks + `60/15/30/45`, Ticks + 5-Min Dots
- **Show Dotted Orbit Paths:** Off *(default)* / On
- **Seconds Indicator (Awake):** Off *(default)* / Satellite Dot on Rim
- **Minimal Data Overlay:** Pure Orbit *(default)* / Date + Battery / Date + Battery + HR
- **Blackout Screen in Sleep Mode:** Off *(default)* / On

## Build, Simulate & Sideload
> Note: The Connect IQ SDK (`monkeyc`) is not preinstalled in this Linux sandbox; build locally with the Garmin Connect IQ SDK.

```bash
# Generate a developer key once (keep it safe):
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt

# Compile .prg for Forerunner 55:
monkeyc -f monkey.jungle -o bin/PlanetOrbitFace.prg -d fr55 -y developer_key.der -w

# Run in simulator:
connectiq &
monkeydo bin/PlanetOrbitFace.prg fr55
```

To sideload onto your **Forerunner 55**: copy `bin/PlanetOrbitFace.prg` to `GARMIN/APPS/` over USB, safely eject, and choose **Planet Orbit** from **Settings → Watch Face**.
