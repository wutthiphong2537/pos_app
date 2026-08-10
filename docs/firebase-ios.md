# Firebase per-environment setup (iOS)

Each flavor maps to its own Firebase iOS app. iOS has no equivalent of the
Gradle `google-services` plugin, so the correct `GoogleService-Info.plist` is
selected at build time by a **Run Script build phase** ("Copy Firebase config
(per flavor)") on the `Runner` target. The script reads the active build
configuration name, derives the flavor from its suffix, and copies the matching
plist into the built `.app` bundle.

| Scheme | Build configurations (Debug/Release/Profile) | Bundle ID (`PRODUCT_BUNDLE_IDENTIFIER`) | Plist location                              | Firebase iOS app to register |
| ------ | -------------------------------------------- | --------------------------------------- | ------------------------------------------- | ---------------------------- |
| dev    | `Debug-dev` / `Release-dev` / `Profile-dev`  | `com.dohome.pos.dev`                     | `ios/config/dev/GoogleService-Info.plist`   | `com.dohome.pos.dev`         |
| stg    | `Debug-stg` / `Release-stg` / `Profile-stg`  | `com.dohome.pos.stg`                     | `ios/config/stg/GoogleService-Info.plist`   | `com.dohome.pos.stg`         |
| prd    | `Debug-prd` / `Release-prd` / `Profile-prd`  | `com.dohome.pos`                         | `ios/config/prd/GoogleService-Info.plist`   | `com.dohome.pos`             |

The copy phase maps `Debug-dev` → `dev`, `Release-stg` → `stg`, etc. Building a
bare `Debug`/`Release`/`Profile` configuration (no flavor, e.g. plain
`flutter run`) falls back to the **dev** plist.

`FirebaseInitializer` (`packages/app_sync/lib/core/firebase/firebase_initializer.dart`)
calls `Firebase.initializeApp()` with no options, so it reads the bundled plist
for the active scheme — no `firebase_options.dart` involved.

## Status

All three schemes have real plists in the repo (Firebase project
`pos-app-3f0c4`). stg/prd were generated via `firebase apps:create` +
`firebase apps:sdkconfig` on 2026-07-08.

## Regenerating config (optional)

```bash
firebase apps:sdkconfig IOS <APP_ID> -o ios/config/<flavor>/GoogleService-Info.plist
```

Use the Firebase console **Project settings → Your apps** to find each iOS app
ID for `com.dohome.pos.dev`, `com.dohome.pos.stg`, and `com.dohome.pos`.

## Run / build per environment

```bash
fvm flutter run   --flavor dev -t lib/main_dev.dart
fvm flutter run   --flavor stg -t lib/main_stg.dart
fvm flutter run   --flavor prd -t lib/main_prd.dart

fvm flutter build ios --flavor prd -t lib/main_prd.dart --release
```

### Run on an iPad

The project targets iPhone **and** iPad (`TARGETED_DEVICE_FAMILY = "1,2"`) and
is landscape-only (`UISupportedInterfaceOrientations~ipad`).

```bash
# List available iPad simulators
xcrun simctl list devices available | grep -i ipad

# Boot one, then run a flavor on it
open -a Simulator
fvm flutter run --flavor dev -t lib/main_dev.dart -d "iPad Pro (11-inch) (3rd generation)"
```

For a physical iPad, sign the `Runner` target (team `L3HNP59S59` is preset) and:

```bash
fvm flutter run --flavor dev -t lib/main_dev.dart -d <ipad-device-id>
```

## Deployment target & pods

- `IPHONEOS_DEPLOYMENT_TARGET = 15.0` (all configurations) and the `Podfile`
  pins `platform :ios, '15.0'` — the minimum required by the current Firebase
  Flutter plugins (`firebase_core`, `cloud_firestore`, `firebase_auth`,
  `firebase_storage`) when consumed via Swift Package Manager.
- After changing the plists or pulling this setup, run `pod install` from `ios/`
  (or let `fvm flutter run` do it) to regenerate `Pods`.

## Secrets note

The iOS plists follow the same policy as Android. If prod Firebase config must
not be committed, add to `.gitignore`:

```gitignore
/ios/config/*/GoogleService-Info.plist
```

and keep only the `.example` templates in version control.
