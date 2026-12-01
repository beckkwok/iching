# Change Log â€” 2026-11-27

## Task: sideloaded release LLM calls fail

### Symptom

The 1.1.0 release APK opened the remote/Gemini flow and showed the new prompt,
but `generateExplanation` returned â€œThe explanation could not be generated.â€
The device log showed a Play Integrity token request.

### Cause

The release APK is signed with the local debug key and sideloaded, so Play
Integrity cannot attest it. App Check therefore rejects the release build's
Firebase AI requests. Debug builds use `AndroidDebugProvider` and work.

### Fix

- Added `APP_CHECK_DEBUG=true` support in `firebase_bootstrap.dart`: when set,
  a release build uses `AndroidDebugProvider` with the pinned
  `FIREBASE_APPCHECK_DEBUG_TOKEN` instead of Play Integrity.
- This is for local/sideloaded release APKs only; Play Store builds must keep
  the flag off and use Play Integrity.
- Added a unit test for the debug-provider selection and documented the flag in
  `docs/firebase-setup.md`.

### Verification

- `flutter analyze`: 3 pre-existing infos only.
- `flutter test`: 289 passing.
- Built a release APK with
  `--dart-define=APP_CHECK_DEBUG=true` for device testing.

## Issue #77 â€” AdMob interstitial

### Prompt

> Please work on https://github.com/beckkwok/iching/issues/77.

The author chose: interstitial ad (not rewarded), Android only, Google test IDs
for now, and continue without an ad if loading fails.

### Changes

- Added `google_mobile_ads: ^9.2.0`.
- Added `AdService`: initializes the Mobile Ads SDK, preloads one
  interstitial, shows it on demand, and reloads after dismissal/failure.
- `main.dart` initializes AdMob on Android (best-effort, non-blocking).
- `CastResultScreen` preloads when the result screen opens and shows the
  interstitial after pushing `ExplanationScreen`. The explanation/LLM call
  starts first and continues while the ad is displayed.
- Added the Google test App ID to `AndroidManifest.xml` /
  `res/values/strings.xml` and the test interstitial unit in `AppConfig`.
- Added the `com.google.android.gms.permission.AD_ID` permission.
- Documented real-ID setup and production caveats in `docs/admob.md`.
- Tests: AppConfig default ad unit/enablement; full suite 291 passing.

### Verification

- `flutter analyze`: 3 pre-existing infos only.
- `flutter test`: 291 passing.
- Release APK builds; emulator log shows the Google test ad request from a test
  device.
- If a preload is still in flight on the first explanation click, wait up to 5 seconds for the interstitial before continuing; this avoids a missed first-click ad.

- Kept the production AdMob IDs out of git: the App ID is read from the
  git-ignored `android/local.properties` (`admob.appId`) and the interstitial
  unit from the git-ignored `firebase.local.json`
  (`ADMOB_INTERSTITIAL_ANDROID`); Google test IDs remain as fallbacks.
- Updated the config test and AdMob setup docs.
- Restored the Android launcher label to I-Ching via
  es/values/strings.xml and ndroid:label="@string/app_name".
- Personalized greeting stays hidden by default (personalizedGreetingEnabled =
  false, merged from #104).
