# Jungle Dash Kids

An offline-friendly 2D endless-runner prototype built with Flutter + Flame.

## What's included

- Automatic forward-running gameplay
- Tap-to-jump control
- Coins that add 10 points
- Distance score that increases over time
- Logs and cartoon enemies
- Three lives and a short post-hit invulnerability window
- Game-over screen with current and best score
- Best score persisted locally with `shared_preferences`
- Procedurally drawn graphics; no remote images, backend, account, ads, or network calls

This is a playable starter prototype, not yet a store-ready release. Art, sound, accessibility,
device testing, privacy disclosures, signing, and store assets still need review.

## Requirements on macOS

1. Install Flutter SDK: https://docs.flutter.dev/install
2. Install Xcode from the Mac App Store, then open it once and accept its license.
3. Install Android Studio: https://developer.android.com/studio
4. In Android Studio > Settings > Languages & Frameworks > Android SDK, install an Android SDK
   platform and the latest Android SDK Command-line Tools.
5. Install Git: https://git-scm.com/downloads (often already available on macOS).
6. In VS Code, install the Flutter and Dart extensions.

Run:

```bash
flutter doctor
```

Fix all issues relevant to Android and iOS. For iOS, configure Xcode command-line tools and
CocoaPods if Flutter Doctor asks for them. Install CocoaPods using the current official guide:
https://guides.cocoapods.org/using/getting-started.html

## Open and run

This archive contains the complete Flutter/Dart game source, assets and package configuration.
Flutter's Android and iOS native runner folders are generated on your Mac so they match your
installed Flutter/Xcode toolchain.

1. Unzip this project and open Terminal in the `jungle_dash_kids` folder.
2. Generate the Android and iOS runner projects:

```bash
flutter create --platforms=android,ios --org com.jungledashkids .
```

3. Fetch packages and check the toolchain:

```bash
flutter pub get
flutter doctor
flutter devices
```

### Android

- Start an Android emulator in Android Studio > Device Manager, or connect an Android phone
  with Developer Options and USB debugging enabled.
- Accept the device authorization prompt.
- Run:

```bash
flutter run -d <android-device-id>
```

### iOS

- Start an iPhone simulator in Xcode > Open Developer Tool > Simulator, or connect an iPhone.
- For a physical iPhone, select a development Team in Xcode after opening `ios/Runner.xcworkspace`.
- Run:

```bash
flutter run -d <ios-device-id>
```

Use `flutter devices` to copy the exact device ID. You can also simply run `flutter run`
when only one target device is available.

## Tests and static checks

```bash
flutter analyze
flutter test
```

## Build release versions

### Android APK for direct testing

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Android Play Store bundle

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

Before Play Store publishing, create and protect a release upload key and configure signing.
Do not commit keystores or passwords to source control.

### iOS

```bash
flutter build ios --release
```

For App Store distribution, configure signing in Xcode and use:

```bash
flutter build ipa --release
```

An Apple Developer account is generally required for App Store distribution. Simulator builds
are useful for development but are not App Store artifacts.

## Gameplay notes

- Tap JUMP while grounded. The current physics are intentionally simple and can be tuned in
  `lib/game/jungle_game.dart`.
- The player and obstacles are drawn with Canvas so there are no large sprite downloads.
- The score increases by 1 for each 0.2 seconds survived and by 10 per coin.
- The game currently uses a landscape-independent portrait layout. Test on several aspect ratios.

## Suggested next improvements

1. Replace placeholder Canvas art with a consistent original character sprite sheet and layered background.
2. Add pause/resume, mute and optional child-friendly sound effects.
3. Add automated tests for scoring, collision, lives, and persistence.
4. Tune spawn fairness and difficulty with playtesting.
5. Review child privacy, age rating, store policies, and parental-gate requirements before release.
