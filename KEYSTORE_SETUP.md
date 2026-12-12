# Release signing setup

## Create the Play signing keystore

Run this once on a secure computer:

```bash
keytool -genkeypair -v -keystore myprogress-release.jks -alias myprogress -keyalg RSA -keysize 2048 -validity 10000
```

Store the `.jks` file outside the source repository. Back up the keystore and passwords securely. Google Play App Signing is strongly recommended: upload an app-signing key and let Play protect the app-signing key.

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
