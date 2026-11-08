# Firebase per-environment setup (Android)

Each flavor maps to its own Firebase Android app via Gradle product flavors. The
`com.google.gms.google-services` plugin automatically reads the
`google-services.json` from the matching source set at build time.

| Flavor | Application ID       | `google-services.json` location            | Firebase Android app to register |
| ------ | -------------------- | ------------------------------------------ | -------------------------------- |
| dev    | `com.dohome.pos.dev` | `android/app/src/dev/google-services.json` | `com.dohome.pos.dev`             |
| stg    | `com.dohome.pos.stg` | `android/app/src/stg/google-services.json` | `com.dohome.pos.stg`             |
| prd    | `com.dohome.pos`     | `android/app/src/prd/google-services.json` | `com.dohome.pos`                 |

The Gradle plugin resolves the file for the active flavor first
(`src/<flavor>/google-services.json`), so no root-level
`android/app/google-services.json` is used anymore.

## Status

All three flavors have real config files in the repo (Firebase project
`pos-app-3f0c4`). stg/prd were generated via `firebase apps:create` +
`firebase apps:sdkconfig` on 2026-07-08.

## Regenerating config (optional)

If you need to refresh or recreate a file:

```bash
firebase apps:sdkconfig ANDROID <APP_ID> -o android/app/src/<flavor>/google-services.json
```

Use the Firebase console **Project settings → Your apps** to find each Android
app ID for `com.dohome.pos.dev`, `com.dohome.pos.stg`, and `com.dohome.pos`.

## Run / build per environment

```bash
fvm flutter run   --flavor dev -t lib/main_dev.dart
fvm flutter run   --flavor stg -t lib/main_stg.dart
fvm flutter run   --flavor prd -t lib/main_prd.dart

fvm flutter build apk --flavor prd -t lib/main_prd.dart --release
```

## Release APK to Firebase Storage

Fastlane builds the release APK and uploads it to
`releases/android/<flavor>/pos-<flavor>.apk` in bucket
`pos-app-3f0c4.firebasestorage.app`. The printed URL keeps the same download
token when that object is replaced, so a shared link stays valid.

Requires `gcloud auth login` with access to project `pos-app-3f0c4`, and
`bundle install` once inside `android/`.

```bash
(cd android && bundle install)
./scripts/deploy_android_apk.sh              # flavor prd
./scripts/deploy_android_apk.sh flavor:stg   # or flavor:dev
```

## Secrets note

`google-services.json` currently is **not** gitignored (the previous single
file was committed). If prod Firebase config must not be committed, add:

```gitignore
/android/app/src/*/google-services.json
```

and keep only the `.example` templates in version control.
