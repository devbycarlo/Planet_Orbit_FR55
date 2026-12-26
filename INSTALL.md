# Planet Orbit — Forerunner 55 build & installation

## Build status

The project source and XML resources were checked for archive integrity and XML well-formedness. **A Garmin `.prg` has not been compiled or device-tested here** because Garmin's Connect IQ SDK compiler (`monkeyc`) is not installed. This is a ready-to-build source bundle, not an installable binary yet.

## 1. Install the Connect IQ SDK

Install Garmin's Connect IQ SDK and Monkey C tooling using Garmin's official documentation: https://developer.garmin.com/connect-iq/

Ensure the SDK `bin` directory (containing `monkeyc`) is on PATH, then verify with `monkeyc --version`.

## 2. Create a developer signing key

Run once from this directory. Keep the key private and backed up; do not share it publicly.

```bash
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
chmod 600 developer_key.pem developer_key.der
```

The key is intentionally not included in this archive.

## 3. Compile for Forerunner 55

macOS / Linux:

```bash
./build.sh fr55
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force bin | Out-Null
monkeyc -f monkey.jungle -o bin/PlanetOrbitFace.prg -d fr55 -y developer_key.der -w
```

Expected output: `bin/PlanetOrbitFace.prg`. A successful compiler exit is required before installation; resolve compiler diagnostics first.

## 4. USB sideload

1. Connect the Forerunner 55 to your computer by USB.
2. Open the watch's `GARMIN/APPS/` folder.
3. Copy `bin/PlanetOrbitFace.prg` into `GARMIN/APPS/`.
4. Safely eject and disconnect the watch.
5. On the watch, open **Settings → Watch Face**, select **Planet Orbit**, and apply it.

If it does not appear, verify the `fr55` target, `GARMIN/APPS/` destination, and successful copy.

## 5. Configure

Available settings include Light/Dark theme, chapter-ring style, dotted orbit paths, awake seconds indicator, minimal data overlay, and sleep-mode blackout.

## Notes

- This is a developer sideload workflow, not a Connect IQ Store release.
- No compiled binary, signing key, or hardware-validation claim is included.
- After compilation, test sleep/wake, settings, battery behavior, and enabled data overlays on the actual FR55.
