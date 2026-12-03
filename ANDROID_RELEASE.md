# Android preparation

Android uses the existing Flutter app and Google Mobile Ads plugin. Consent gates banners and rewarded actions on both mobile platforms. Production IDs are platform-specific; debug builds or MERGE_TEST_ADS=true select Google's platform-specific test units. Hint and Undo still require one earned SDK reward; dismissal/failure grants nothing. iOS identifiers and behavior are unchanged.

The Android app ID is configured in android/app/src/main/AndroidManifest.xml; Android banner/rewarded IDs are in lib/route_ad_units.dart. Publisher identifiers are public app configuration, not login credentials.

## Build check
Run the manual Android build check workflow. It creates a debug-signed test-ad APK for installation, not a Google Play release. Artifact retention is two days. Compile success is not device/ad-fill/reward-callback verification.

## Before Google Play upload
- Obtain Play Console access and check whether an existing Merge Routes app/package exists. Current inherited package is com.gamedevplayable.ttte; do not change an existing published identity blindly.
- Set up or recover the upload key for the confirmed package. Release builds reject missing signing configuration instead of falling back to debug keys. Supply MERGE_ANDROID_KEYSTORE (absolute local keystore path), MERGE_ANDROID_STORE_PASSWORD, MERGE_ANDROID_KEY_ALIAS and MERGE_ANDROID_KEY_PASSWORD through protected CI/environment configuration. Never commit the keystore or passwords.
- Build a signed release AAB with MERGE_TEST_ADS=false, verify its certificate/package/version, then upload to an authorized internal-testing track first.
- Verify on an Android device: startup/onboarding, Campaign/Endless saves, back navigation, board fit, consent, banner layout, earned versus cancelled rewarded actions. Use test ads for validation.
- Complete Google Play Data Safety/ads/content declarations for the actual Android SDK and publisher configuration. The earlier iOS SDK manifest audit is not an Android Data Safety declaration. Configure regional consent messages and app readiness in AdMob.

References: https://developers.google.com/admob/flutter/quick-start and https://developers.google.com/admob/flutter/test-ads.

## Build troubleshooting
The initial Android compile (run47098572054) exhausted the inherited1536MB Java heap in JetifyTransform on Flutter engine jars. All current plugins use AndroidX; disabled obsolete Jetifier rewriting and raised Gradle heap to4GB with two workers. This is build configuration, not a failed gameplay or ad-reward check.

## Verified Android test build — 2026-12-03
- Sources324c6b7 (Android AdMob/signing guard) and15dd25d (Gradle memory/Jetifier fix) pushed. Local analyzer, two ad-routing checks and existing menu smoke passed.
- https://github.com/oc-create-deploy/2048/actions/runs/47099500806 completed successfully: focused checks, native Android debug compile and artifact upload. Artifact15714468982 `merge-routes-android-test-apk`, archive80858598bytes, GitHub archive digestsha256:c9d80d262ac0caa982e1df8770781a879b433db2184c4fad3ecf7fcf352975a1. Remote retention2days; no local APK archive retained. This is a debug-signed test-ad build, not a Play-ready release or proof of device/ad/consent/reward behavior.
- Previousrun47098572054 failed with the inherited Javaheap/Jetifier problem before producing a verified APK. Correctedrun passed. No Play upload or signing-key creation occurred.
- Google web sign-in rejected the managed browser before a passkey prompt. Await a user-connected signed-in browser or Play API service-account JSON with app-scoped rights. Confirm existing app/package and upload key before signing a release.

## Signed Android bundle — 2026-12-03
- Source `7a945676f8c3f5a85f34ba9138a44893d12d3c34`; version 1.1.0 (18), package `com.gamedevplayable.ttte`, non-debuggable, production Android ad units.
- [Signed build run](https://github.com/oc-create-deploy/2048/actions/runs/47101504733) passed. Signature, upload-certificate match, merged package, non-debuggable flag and Android AdMob app ID checked in CI. Downloaded bundle size/hash and signing certificate independently read back locally.
- Bundle: 53,311,480 bytes; SHA256 `8203b11278a97cfaa0234d0955f5e170000c4371102ccec1adffc09d4fc8d3d7`.
- [Distribution artifact](https://github.com/oc-create-deploy/2048/actions/runs/47101504733/artifacts/15716480841) contains AAB and receipt, three-day remote retention. A durable local distribution copy is preserved outside git. Private upload key is retained securely; signing passwords and service-account key must never be committed.
- User created the Play Console draft and provided its URL. Service-account OAuth succeeded; app-specific API draft edit, bundle/track/listing reads succeeded. Empty tracks and no bundles were observed. Inspection edit was discarded. Actual device/ad/consent/reward verification remains outstanding.

## Play internal-testing draft saved — 2026-12-03
- The newly created app accepted the first bundle through the API in practice; a manual initial Console upload was not needed here. This corrects the earlier conservative bootstrap instruction based on the general Edits guide.
- Bundle 18 uploaded with the exact verified SHA256 above. Internal track updated to `draft`, validated, committed and read back from a fresh edit: internal release `1.1.0 (18)` remains `draft`; production/beta/alpha tracks have no releases.
- Commit initially rejected `changesNotSentForReview=true` because this app requires the parameter omitted. Retried only after asserting draft status; used `ERROR_IF_IN_REVIEW`. Commit succeeded. No completed track release or rollout was requested; no tester availability is claimed.
- Service-account authentication and app edit/upload rights are now verified. Remaining Console setup includes app-content/Data Safety/ads/age-rating declarations, listing/assets and tester setup. Native Android device behavior remains unverified.
