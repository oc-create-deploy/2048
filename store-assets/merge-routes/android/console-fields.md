# Merge Routes — Google Play entry sheet

Prepared 4 December 2026 for Android 1.1.0 (18), package `com.gamedevplayable.ttte`.
This is a copy-ready entry sheet, not confirmation that the remaining Console declarations have been saved. Listing text, contact details and seven graphic assets are already saved. The release remains an internal-testing draft. Do not start production rollout from this checklist.

## 1. Main store listing — already saved

- App name: **Merge Routes**
- Default language: **English (United States), en-US**
- Short description: **Merge matching blocks. Find your path through clever route puzzles.**
- Support email: **contact@globalistallc.com**
- Website: **https://merge-routes.pages.dev/**
- Phone: leave blank; none supplied.
- Assets: current icon, feature graphic and five native Android phone screenshots are saved.

Full description:

> Plan your moves. Merge matching blocks and guide the goal tile to the exit.
>
> Explore branching routes with stone walls, locked gates, slippery ice and one-way arrows.
>
> • Campaign puzzles and Endless mode
> • Interactive lessons
> • Saved progress
>
> Includes banner ads. Hint and Undo require completing a rewarded ad, subject to an internet connection and ad availability.

## 2. App category and pricing

- App or game: **Game**
- Category: **Puzzle**
- Relevant tags, if offered: **Puzzle**, **Logic**, **Single player**. Select only tags actually available and applicable.
- Price: **Free**
- In-app purchases/subscriptions: **No**. Watching rewarded ads is not an in-app purchase.
- Country availability: publisher choice, not selected here. It is separate from the internal test.
- Developer identity/address: use the verified Play developer account details; do not invent new publisher details.

## 3. Privacy policy

Paste:

https://merge-routes.pages.dev/privacy/

This public policy covers both Android and iOS. It is also linked from Help in the app.

## 4. Ads

- Does the app contain ads? **Yes**.
- Formats: banner and optional rewarded full-screen ads.
- Hint and Undo each require an earned reward. Restart and ordinary play do not.

## 5. App access / reviewer access

Choose the option meaning **all functionality is available without special access**: no login, registration, membership, access code, invitation or geographic credentials are required.

If an explanation box is shown, paste:

> No account or sign-in is required. Choose Continue or a Campaign level, or select Endless from the main menu. Help is available through the question-mark button. Hint and Undo require choosing Watch ad and completing an available rewarded ad. These optional tools require internet access and ad availability; ordinary play and Restart work without them.

Do not supply a fake reviewer account. Ads can be unavailable; do not promise that a reviewer will receive an ad.

## 6. Content rating / IARC

- Contact email: **contact@globalistallc.com**
- Category: select the applicable **Game** category.
- Core content: single-player number-merging and route-planning puzzles.
- Violence, injury, blood or gore: **No**.
- Sexual content or nudity: **No**.
- Profanity or crude language: **No**.
- Horror/fear content: **No**.
- Alcohol, tobacco or drug references: **No**.
- Gambling, simulated gambling, wagering or cash prizes: **No**.
- Paid random items/loot boxes: **No**. Randomly generated Endless puzzles are not paid random items.
- Chat, user posts or user-generated content: **No**.
- Users communicating or exchanging content with one another: **No**.
- User location visible to other users: **No**. This is distinct from AdMob's approximate-location processing.
- Real-money purchases/digital goods: **No**.
- Unrestricted web browser or search engine: **No**. External privacy/support links are not an unrestricted browser feature.

Use these factual inputs for matching questions. Read the exact wording of any additional question rather than choosing No indiscriminately. Google/IARC calculates the rating: do not manually claim Everyone, PEGI 3 or another rating before the questionnaire returns it.

## 7. Target audience — publisher decision required

The intended age groups are not established by the game's content rating. Select only groups the product is genuinely designed for; do not choose 18+ or 13+ simply to avoid children's requirements.

The game has cartoon visuals that may appeal to children. An existing policy says it is not specifically directed to children, but that alone does not establish the correct audience. The current app has no neutral age screen or child-specific ad-request configuration. G-rated ad filtering and non-personalized ads alone do not demonstrate Families compliance.

Publisher must decide: adult-focused, teens/adults, or a mixed audience including younger children. If children are included, review/implement the required audience and ad handling before publishing. This answer is deliberately left unselected, not silently assumed.

## 8. Data Safety — human-readable answers

Basis: shipped Google Mobile Ads Android **25.5.0**, UMP **4.0.0**, local Hive saves, consent-gated banner/rewarded requests. No game-account backend, cloud saves, developer analytics SDK or mediation adapter is declared in the app dependencies. Ads SDK data still counts as collection/sharing.

### General questions

- Collects or shares required user data: **Yes**.
- All collected user data encrypted in transit: **Yes**, based on the SDK's TLS disclosure and no additional app data-upload service.
- Account creation methods: **My app does not allow users to create an account**, or the equivalent option.
- External account creation/login: **No**.
- Account-deletion URL: **Not applicable**; the game has no accounts. Do not invent a deletion webpage.
- Provides an app/publisher-operated data-deletion request mechanism: **No** under the current implementation. Do not equate uninstalling local saves or resetting the Android ad ID with deleting all provider-held data.
- Independent security review / certification badge: do not claim one; none is recorded.

### Select these data types

1. **Approximate location** — location estimated from IP by the advertising SDK, not GPS access.
2. **App interactions** — app/ad interactions, taps and video views.
3. **Crash logs**.
4. **Diagnostics** — SDK/app performance signals such as launch time, hang rate and energy usage.
5. **Device or other IDs** — advertising ID, app-set ID and applicable SDK identifiers.

Do not select precise location, name, email, contacts, financial details, photos, messages, health information, installed-app inventory or browsing history merely because an SDK could theoretically access them. Local boards, progress, unlocks and Endless seeds stay on the device and are not disclosed as uploaded game data. Support correspondence initiated outside the app is not an in-app email collection feature.

### Usage and handling for each selected type

- Collected: **Yes**.
- Shared: **Yes**, per Mobile Ads' published automatic collection/sharing disclosure.
- Processed only ephemerally: **No**; do not claim transient-only processing for advertising/measurement data.
- Required or optional: **Required** under the current configuration, which has no universal in-app switch disabling all SDK collection. Regional consent controls still apply; advertising-ID reset/deletion does not disable every SDK identifier or data type.
- Collection purposes: **Advertising or marketing**, **Analytics**, **Fraud prevention, security and compliance**.
- Sharing purposes: **Advertising or marketing**, **Analytics**, **Fraud prevention, security and compliance**.
- Do not select personalization solely because ads are present; the app requests non-personalized ads.

The types/purposes above follow Google's Mobile Ads disclosure for the shipped SDK. Use the live form's categories and retain the source below. Do not substitute Apple's linked-to-user/tracking answers: Google Play asks different questions.

### CSV status

`data-safety.csv` is an unaccepted draft, not a ready-to-import current form. Google's public sample omitted the newer account-creation question; the API returned `Response missing for PSL_SUPPORTED_ACCOUNT_CREATION_METHODS`. The human-readable account answer above is ready. To automate submission, export the current app's Data Safety CSV from Console and map its actual current IDs; do not guess IDs or import the old file unchanged.

## 9. Advertising ID declaration

- Uses advertising ID: **Yes** for this SDK configuration; the app does not remove the SDK's advertising-ID permission.
- Purposes: **Advertising or marketing**, **Analytics**, **Fraud prevention, security and compliance**, where the form offers them, matching the SDK disclosure.
- No developer-built advertising-ID collection code; access is through Google Mobile Ads.

## 10. Other declarations, if requested

- News app: **No**.
- Government app: **No**.
- Financial features: **No financial features**. Numbered blocks are not money, trading or financial services.
- Health features: **No health features**.
- Real-money gambling/contests: **No**.
- SMS / Call Log access: **No**.
- All-files access: **No**.
- Background location: **No**.
- VPN service: **No**.
- Accessibility service: **No**.
- Exact alarm / full-screen intent special access: no such game feature is implemented; do not request it merely for rewarded ads.

Only complete declarations shown for this app. Do not grant permissions or add features to satisfy a form that does not apply.

## 11. Internal testing — setup inputs

- Track: **Internal testing**.
- Release: **1.1.0 (18)**, already uploaded as a draft.
- Release notes: **Plan your route, merge matching tiles and explore Campaign and Endless puzzles.**
- Tester list name, if using Console email lists: **Merge Routes internal testers**.
- Tester emails / existing Google Group address: **not supplied**; publisher must provide them. Do not add arbitrary people or assume the developer account is the intended tester.
- Feedback email: **contact@globalistallc.com**.
- API supports Google Groups, not individual email lists. Individual lists can be entered in Console.
- Do not mark a testing opt-in link as working before the internal release is actually available.
- No production rollout is implied by filling these fields.

## 12. Final release checklist

- Save each applicable Console declaration and check App content's Needs attention tab.
- Confirm the audience choice and tester identities.
- Verify Android startup, saves, back navigation, board fit and consent; actual banner and earned/cancelled rewarded behavior still need native device verification. The offline screenshot run does not prove ad serving.
- Start only the authorized test release after setup; keep production untouched.

## Sources

- Google Play app-content sections: https://support.google.com/googleplay/android-developer/answer/9859455?hl=en
- Android Mobile Ads data disclosure: https://developers.google.com/admob/android/privacy/play-data-disclosure
- Families / audience requirements: https://support.google.com/googleplay/android-developer/answer/9893335?hl=en
- Data Safety form / CSV: https://support.google.com/googleplay/android-developer/answer/10787469?hl=en
- Tester API limitations: https://developers.google.com/android-publisher/api-ref/rest/v3/edits.testers
