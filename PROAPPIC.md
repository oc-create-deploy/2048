# Android Proappic integration

Package com.gamedevplayable.ttte, version1.1.1(19). Account test-admin@attribution.test; approved permanent domain https://merge-routes.proappic.com. Android only; iOS/web measurement is unchanged.

The Android Application owns one native Proappic instance for its process lifetime. SDK requests run asynchronously and use the SDK's no-backup installation identity and durable retries. It reads the official Play Install Referrer and sends install plus app_open (one stable event ID per process opening). No GAID/fingerprinting or extra permission prompt is added. An unavailable referrer stays unknown, not proven organic.

Our native SDK is private/proprietary. Do not copy its sources into this PUBLIC app repository. CI fetches only pinned source f7acdb1d181f420c479160065313f8b01ab42e34 into ignored .proappic-sdk with an SDK-repository-only read-only deploy key. No source archive is uploaded. Local Android builds require the same authorized private checkout at .proappic-sdk. iOS/web builds do not require it.

App-scoped publishable SDK credentials are supplied as PROAPPIC_APP_ID/PROAPPIC_SDK_KEY environment variables and generated Android resources; admin/backend credentials must never be shipped. Signed release workflow requires them; unconfigured normal debug builds do not collect. The dedicated acceptance workflow enables the SDK and uses test ads.

The acceptance workflow exercises the real Android app against canonical live HTTPS, waits for install and queued event acknowledgements, then restarts and checks installation identity stability. It outputs only a sanitized receipt, never installation secrets or raw queues. Sideloaded emulator transport success is NOT a Play fresh-install/referrer or non-organic attribution proof.

Official functional reference: https://dev.appsflyer.com/hc/docs/install-android-sdk (SDK integration); https://developer.android.com/google/play/installreferrer/library (Play referrer). Proappic is an independent limited implementation, not AppsFlyer parity. Public production users stay on the previously published build until an explicitly authorized Play rollout. A final signed AAB/draft and actual Play-install evidence remain separate acceptance steps.
