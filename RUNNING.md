# Run MyProgress

## Prerequisites

- Flutter SDK with Android support
- Android Studio or Android SDK command-line tools
- JDK 17
- An Android emulator or connected Android device

## First run

```powershell
cd C:\dev\mobile_apps\MyProgress
flutter pub get
flutter run
```

You can also open the project in Android Studio or VS Code and launch it with the Flutter run configuration.

## Release App Bundle

```bash
./deploy.sh "Release: MyProgress"
```

The bundle is created at `build/app/outputs/bundle/release/app-release.aab`.
