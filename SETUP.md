# Build and verify 映集

Use Flutter 3.44.6 / Dart 3.12, an Android SDK with Java 17 or newer, and Node 22.14+ for web tooling. Use macOS with Xcode for iOS. The first build needs network access for build dependencies.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Android and iOS hosts are checked in. Regenerating them would lose native OCR and permissions. The Android release variant strips network permissions. Flutter debug builds allow the development service. The default local release signing configuration uses the machine's Android debug key. Use your own persistent signing configuration for distribution, keep it private and export a backup before changing signing keys.

```sh
flutter build apk --release --split-per-abi --target-platform android-arm64,android-x64
node scripts/check-android.mjs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

Set ANDROID_HOME. The check defaults to SDK build-tools 36.0.0. Set BUILD_TOOLS if your version differs. Test the minified build as well as debug. In airplane mode, choose a clear screenshot with several known titles. Verify suggestions, corrections, duplicate handling, cancellation, cold start and backup round-trip. Check a real camera for permissions and orientation. For iOS, use `flutter build ios --no-codesign` on a Mac before device signing.

## Web

```sh
node scripts/prepare-web.mjs
flutter build web --release --no-web-resources-cdn --base-href "/anime-watchlist-app/"
node scripts/prepare-web.mjs --cache
```

Serve build/web under the specified base path on HTTPS or localhost. For a root deployment, use `--base-href "/"`. After the first load and service worker activation, disconnect, reload, add a title, close and reopen the page. Browsers can evict site storage. Use the JSON backup before clearing it.

The Pages workflow runs on main. It builds the local assets and cache manifest without secrets. The ignored web/ directory is generated from site/ by the first command. For interactive development after preparation use `flutter run -d chrome`. Test offline caching on the release build.
