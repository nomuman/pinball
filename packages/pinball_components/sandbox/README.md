# Pinball Components Sandbox

Use this web app to inspect a component in isolation. [main.dart](lib/main.dart) registers the [Dashbook stories](lib/stories/), including examples for the ball, plunger and score display.

From this directory, use Flutter 3.22.2 and Chrome.

```sh
flutter pub get --enforce-lockfile
flutter run -d chrome
```

The component tests live in the parent package. Run them from this directory with `(cd .. && flutter pub get && flutter test)`.

[MIT License](LICENSE) · Very Good Ventures
