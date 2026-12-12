# Google Play release checklist

## Before first upload

- [ ] Create a Google Play Console developer account.
- [ ] Generate and securely back up a release keystore.
- [ ] Set signing environment variables described in `KEYSTORE_SETUP.md`.
- [ ] Host `PRIVACY_POLICY.html` at a public HTTPS URL.
- [ ] Enter the application ID `com.myprogress.student` in Play Console.
- [ ] Complete Play App Signing enrollment and preserve the upload keystore.
- [ ] Complete the Data Safety declaration: no data collected or shared.
- [ ] Complete content rating questionnaire.
- [ ] Confirm target audience and child-directed status.
- [ ] Add developer contact email and address.
- [ ] Add app name, short description, full description, icon, feature graphic, and screenshots.
- [ ] Replace sample launcher branding if desired before production release.
- [ ] Confirm backup export/import flow works on a real Android device.
- [ ] Run the app on Android device/emulator and verify dashboard, navigation, subject, and examination sections.
- [ ] Build the signed App Bundle with `deploy.sh`.
- [ ] Upload `build/app/outputs/bundle/release/app-release.aab` to an Internal testing release.
- [ ] Verify Play Pre-launch Reports and fix failures.
- [ ] Promote to Closed testing, then Production.

## Deployment command

```bash
export ANDROID_KEYSTORE_PATH="/secure/path/myprogress-release.jks"
export ANDROID_KEYSTORE_PASSWORD="..."
export ANDROID_KEY_ALIAS="myprogress"
export ANDROID_KEY_PASSWORD="..."
./deploy.sh "Release: MyProgress update"
```

Configure a Git `origin` remote before running if source changes must be pushed.
