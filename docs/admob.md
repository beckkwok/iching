# AdMob interstitial (issue #77)

The Android edition shows a full-screen **interstitial** when the user taps
**Get Explanation**. The explanation/LLM call starts immediately and continues
while the ad is displayed. Ads are best-effort: if the SDK or ad fails to load,
the explanation still opens normally.

## Current configuration

- SDK: `google_mobile_ads: ^9.2.0`
- Platform: Android only (`AppConfig.adsEnabled`)
- App ID: read from the git-ignored `android/local.properties`
  (`admob.appId`); Google's test App ID is the fallback.
- Interstitial unit: read from the git-ignored `firebase.local.json`
  (`ADMOB_INTERSTITIAL_ANDROID`); Google's test interstitial is the fallback.
- `com.google.android.gms.permission.AD_ID` is declared in the manifest.

## Local setup

These files are already git-ignored; keep the real IDs there.

1. `app/android/local.properties`:
   ```properties
   admob.appId=ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY
   ```
2. `app/firebase.local.json`:
   ```json
   "ADMOB_INTERSTITIAL_ANDROID": "ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ"
   ```
3. Build:
   ```powershell
   flutter build apk --release `
     --dart-define-from-file=firebase.local.json `
     --dart-define=APP_CHECK_DEBUG=true
   ```

Without the local values the app uses Google's test IDs, so a clean checkout
still builds.

AdMob App IDs and ad unit IDs are **public identifiers**, not API keys; they
are visible in the APK and network requests. Keeping them in the local files
just avoids repository noise. GitHub does not ban repositories for these IDs.

## Before production

- Implement Google's UMP consent flow for EEA/UK/Switzerland before requesting
  ads; this is not included yet.
- Register the emulator/phone as a test device in AdMob while testing the real
  IDs, to avoid invalid impressions.
- Ad length is controlled by AdMob. A 15-second display is not guaranteed.
- Register the release signing SHA-256 in AdMob if required.
- iOS is intentionally not configured yet.
- The first explanation click waits up to 5 seconds for an in-flight preload so
  the ad can appear; the explanation itself continues in the background.
