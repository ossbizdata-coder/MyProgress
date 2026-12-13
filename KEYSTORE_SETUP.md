# Release signing setup

## Current Play signing keystore

The upload keystore created for this project is stored outside the repository at:

```text
C:\secure\myprogress-upload.jks
```

The Windows DPAPI-protected password file is at:

```text
C:\secure\myprogress-upload-password.dpapi
```

These files are not committed to Git. Back up both the keystore and the password. Google Play App Signing is strongly recommended: preserve this upload key and let Play protect the app-signing key.

## Create a replacement keystore

Run this once on a secure computer:

```bash
keytool -genkeypair -v -keystore C:\secure\myprogress-upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
```

## Configure the shell

Set these environment variables before building:

```bash
export ANDROID_KEYSTORE_PATH="/secure/path/myprogress-release.jks"
export ANDROID_KEYSTORE_PASSWORD="..."
export ANDROID_KEY_ALIAS="myprogress"
export ANDROID_KEY_PASSWORD="..."
```

On Windows Git Bash, use a Windows path such as `/c/secure/myprogress-release.jks` or set the matching Gradle environment value.

PowerShell example:

```powershell
$env:ANDROID_KEYSTORE_PATH="C:\secure\myprogress-release.jks"
$env:ANDROID_KEYSTORE_PASSWORD="..."
$env:ANDROID_KEY_ALIAS="myprogress"
$env:ANDROID_KEY_PASSWORD="..."
```

Never commit keystores or passwords.
