# AdMob interstitial (issue #77)

The Android edition shows a full-screen **interstitial** when the user taps
**Get Explanation**. The explanation/LLM call starts immediately and continues
while the ad is displayed. Ads are best-effort: if the SDK or ad fails to load,
the explanation still opens normally.

## Current configuration

- SDK: `google_mobile_ads: ^9.2.0`
- Platform: Android only (`AppConfig.adsEnabled`)
- Default App ID: Google's test App ID in
  `android/app/src/main/res/values/strings.xml`
- Default ad unit: Google's test interstitial in
  `AppConfig.admobInterstitialUnitId`
- `com.google.android.gms.permission.AD_ID` is declared in the manifest.

## Replacing the test IDs

1. Put the production App ID in
   `android/app/src/main/res/values/strings.xml`:
   ```xml
   <string name="admob_app_id">ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY</string>
   ```
2. Build with the production interstitial unit:
   ```powershell
   flutter build apk --release `
     --dart-define-from-file=firebase.local.json `
     --dart-define=APP_CHECK_DEBUG=true `
     --dart-define=ADMOB_INTERSTITIAL_ANDROID=ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ
   ```

Do not ship Google's test IDs in a production build.

## Before production

- Implement Google's UMP consent flow for EEA/UK/Switzerland before requesting
  ads; this is not included yet.
- Ad length is controlled by AdMob. A 15-second display is not guaranteed.
- Register the release signing SHA-256 in AdMob if required.
- iOS is intentionally not configured yet.
- The first explanation click waits up to 5 seconds for an in-flight preload so
  the ad can appear; the explanation itself continues in the background.
