# MyProgress

A Flutter app for tracking a child's school subjects and academic progress.

## Run

```powershell
flutter pub get
flutter run
```

To create a signed Google Play App Bundle:

```bash
export ANDROID_KEYSTORE_PATH="/secure/path/myprogress-release.jks"
export ANDROID_KEYSTORE_PASSWORD="..."
export ANDROID_KEY_ALIAS="myprogress"
export ANDROID_KEY_PASSWORD="..."
./deploy.sh "Release: MyProgress"
```

PowerShell equivalent:

```powershell
$env:ANDROID_KEYSTORE_PATH="C:\secure\myprogress-release.jks"
$env:ANDROID_KEYSTORE_PASSWORD="..."
$env:ANDROID_KEY_ALIAS="myprogress"
$env:ANDROID_KEY_PASSWORD="..."
bash ./deploy.sh "Release: MyProgress"
```

The App Bundle is written to `build/app/outputs/bundle/release/app-release.aab`.
