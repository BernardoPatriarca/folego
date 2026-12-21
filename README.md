# Fôlego

Android app to plan and log strength training, cardio and body measurements, with everything stored on the phone.

![Today screen](docs/screenshots/01-today.png)

## Download

Latest APK for Android 7.0+. Each one installs over the version already on the phone and keeps its data.

- [folego-arm64-v8a.apk](https://github.com/BernardoPatriarca/folego/releases/latest/download/folego-arm64-v8a.apk): most phones from the last years. Pick this one if unsure.
- [folego-armeabi-v7a.apk](https://github.com/BernardoPatriarca/folego/releases/latest/download/folego-armeabi-v7a.apk): older 32-bit phones.
- [folego-x86_64.apk](https://github.com/BernardoPatriarca/folego/releases/latest/download/folego-x86_64.apk): emulators.
- [folego.apk](https://github.com/BernardoPatriarca/folego/releases/latest/download/folego.apk): universal, larger file.

All versions: [Releases](https://github.com/BernardoPatriarca/folego/releases).

## Features

- Weekly training plan: exercises per weekday with substitutes, sets, rep ranges and rest time.
- Set logging with the last session as reference and a load suggestion when every set hits the top of the range.
- Rest timer with sound and vibration, plus daily goals for bodyweight exercises.
- Cardio sessions with the numbers from a watch, and a weekly cardio goal.
- Body assessments (weight, fat, muscle, circumferences, skinfolds), comparison between two dates and body goals.
- Past days can be opened from the calendar to fix a load or reps, and a day you trained but forgot to log can be marked as trained so the streak holds.
- Progress: records, streak, tonnage, a training calendar and a weekly statement. JSON backup and CSV import.

## Tech stack

- **App:** Flutter 3.50 (Dart 3.14), material_ui, Riverpod 3, go_router 18, fl_chart
- **Storage:** SQLite (sqflite) with versioned migrations
- **Build:** GitHub Actions builds the APKs and publishes a release on every push to master

## Screenshots

| | |
|---|---|
| ![](docs/screenshots/02-workout.png) | ![](docs/screenshots/03-body.png) |
| Today's workout with the rest timer | Latest body assessment |
| ![](docs/screenshots/04-progress.png) | ![](docs/screenshots/05-weekly-statement.png) |
| Progress and training calendar | Weekly statement |
| ![](docs/screenshots/06-plan.png) | |
| Weekly plan editor | |

## Running locally

```bash
flutter pub get
flutter test
flutter run
flutter build apk --release --split-per-abi
```

Demo data: build with `--dart-define=FOLEGO_DEMO=true` (ignored in release builds) or import `docs/demo-seed/folego-demo.json` in Mais › Backup. `docs/screenshots/capture.sh` retakes the screenshots on an emulator. Release signing: [LEIAME-RELEASE.md](LEIAME-RELEASE.md).

## Notes

Built for my own use, so the UI is in Brazilian Portuguese and there is no server, login or internet permission. A fresh install opens with a fictional profile and plan; updating never replaces existing data.
