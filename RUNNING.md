# Run MyProgress

## Prerequisites

- Android Studio with Android SDK 36
- JDK 17
- An Android emulator or connected Android device

## First run

1. Open Android Studio.
2. Choose **Open**, then select `C:\dev\mobile_apps\MyProgress`.
3. Wait for Gradle Sync to finish.
4. Select an emulator or connected device.
5. Click **Run**.

Or run from PowerShell:

```powershell
cd C:\dev\mobile_apps\MyProgress
.\gradlew.bat assembleDebug
```

Then install and run using Android Studio or the emulator controls.

## Current milestone

The app currently provides the MyProgress dashboard and navigation shell. Subject management, examinations, persistent storage, and charts are planned features.
