# AdMob interstitial (issue #77)

The Android edition shows a full-screen **interstitial** when the user taps
**Get Explanation**. The explanation/LLM call starts immediately and continues
while the ad is displayed. Ads are best-effort: if the SDK or ad fails to load,
the explanation still opens normally.

## Current configuration

- SDK: `google_mobile_ads: ^9.2.0`
- Platform: Android only (`AppConfig.adsEnabled`)
- App ID: `ca-app-pub-2250909326624205~7186361348` in
  `android/app/src/main/res/values/strings.xml`
- Interstitial unit: `ca-app-pub-2250909326624205/3261052064` in
  `AppConfig.admobInterstitialUnitId`
- `com.google.android.gms.permission.AD_ID` is declared in the manifest.

The ad unit can be overridden at build time:
```powershell
flutter build apk --release `
  --dart-define-from-file=firebase.local.json `
  --dart-define=APP_CHECK_DEBUG=true `
  --dart-define=ADMOB_INTERSTITIAL_ANDROID=ca-app-pub-.../...
```

For AdMob test ads, temporarily switch the App ID and unit back to Google's
test values; never use test IDs in a production release.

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
