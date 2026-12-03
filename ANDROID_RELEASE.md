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
