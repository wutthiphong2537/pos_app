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

## Build release APK (local)

Prefer this over `flutter run --release` when you need a fresh installable APK:

```bash
./scripts/build-apk.sh prd release           # upload-keystore.jks + keystore-key.text
./scripts/build-apk.sh prd release 42        # optional versionCode override
```

Writes `android/key.properties` then runs `fvm flutter build apk` with the
matching `.vscode/launch.json` target / `--dart-define`s. Output:
`build/app/outputs/flutter-apk/app-<flavor>-release.apk`.

## Release APK to Firebase Storage

`./scripts/deploy_android_apk.sh` always:

1. Bumps root `pubspec.yaml` build number (`version: x.y.z+N` → `N+1` = Android `versionCode`)
2. Commits **only** that `pubspec.yaml` change
3. Builds via **`./scripts/build-apk.sh`** (same as local) and uploads to
   `releases/android/<flavor>/pos-<flavor>.apk` in bucket
   `pos-app-3f0c4.firebasestorage.app` (stable download token when replaced)
4. Writes `releases/android/<flavor>/version.json` with `versionName`,
   `versionCode`, `flavor`, `objectPath`, `apkUrl` (download-token HTTPS URL),
   and `uploadedAt` — used by in-app OTA (`ota_update`)

Storage rules: **public read** on `releases/**` (tablet PIN session has no
Firebase Auth); client write is denied (upload is admin/gcloud only). See
`firebase/storage.rules`.

Requires `gcloud auth login` with access to project `pos-app-3f0c4`,
`upload-keystore.jks` + `keystore-key.text` for release signing, and
`bundle install` once inside `android/`.

```bash
(cd android && bundle install)
./scripts/deploy_android_apk.sh              # flavor prd (bump + commit + upload)
./scripts/deploy_android_apk.sh flavor:stg   # or flavor:dev
SKIP_VERSION_COMMIT=1 ./scripts/deploy_android_apk.sh   # bump without git commit
```

### In-app APK update

After auth (shell / Settings), the tablet reads
`releases/android/<flavor>/version.json` via Firebase Storage (staff session).
If remote `versionCode` is greater than the installed build:

- **Cold start into shell** — one silent check; dialog อัปเดตเลย / ภายหลัง
- **Settings → อัปเดตแอป** — manual check + same install flow

Install uses [`ota_update`](https://pub.dev/packages/ota_update) with `apkUrl`
(public download-token URL). APK must be signed with the same upload keystore
as the installed build. Android only.

## Secrets note

`google-services.json` currently is **not** gitignored (the previous single
file was committed). If prod Firebase config must not be committed, add:

```gitignore
/android/app/src/*/google-services.json
```

and keep only the `.example` templates in version control.
