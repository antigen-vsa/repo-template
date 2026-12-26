# 🛠️ Building — {{APP_NAME}}

## Remote build (recommended)

The project is set up for **remote-first** development: compilation happens on GitHub Actions, and any device only downloads the result.

```bash
# trigger the workflow manually
gh workflow run ci.yml

# follow the run
gh run watch

# download the release APK artifact
gh run download --name app-release-apk

# sanity check the artifact
unzip -t app-release.apk
apksigner verify --verbose app-release.apk
```

What CI does:

1. **secret-scan** — runs gitleaks over the whole git history (second safety barrier).
2. **check** — auto-detects the project type (`pubspec.yaml` → Flutter, `settings.gradle(.kts)` → Kotlin/WebView, none → build skipped).
3. **build-flutter** — `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build apk --release`, uploads the APK artifact.
4. **build-kotlin** — `./gradlew assembleRelease --no-daemon` (JDK 17), uploads the APK artifact.

## Local build (optional)

Requirements: Flutter {{FLUTTER_VERSION}} (stable) and Android SDK.

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Release flow

1. Bump `version` in `pubspec.yaml` (or `build.gradle.kts` for Kotlin apps).
2. Update [`CHANGELOG.md`](../CHANGELOG.md).
3. Tag a commit (`vX.Y.Z`) and push the tag, or create a Release from the Actions run.
4. Attach the signed APK artifact to the Release.

## Signing

Release signing keys never enter the repository. They live in GitHub Actions Secrets and are decoded to a temporary file inside the runner only.
