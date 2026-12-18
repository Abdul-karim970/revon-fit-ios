# Revon Fit AI · P0 readiness, 18 December 2026

**Release decision: NO-GO.** The inventory and proposed handoff are complete. No owner-approved release configuration or authoritative server schema was supplied. Use the decision gates below before starting dependent implementation. The [API inventory and contracts](contracts.md) distinguish recorded responses from proposals.

## Scope and provenance

Compared all 161 non-directory files under revon/ in the adjacent revon.zip to this workspace by content. Archive SHA-256: `5867a2abd785b9ca7814a6253d8c094c32ee75bcd143d47909f1a2d404f16eb1`. All 37 lib Dart files, both ARBs, tests, dependency manifests and Android source match. Five archived files differ: ios/Podfile, Runner.xcodeproj/project.pbxproj and Runner.xcworkspace/contents.xcworkspacedata under ios/, .dart_tool/package_graph.json and .flutter-plugins-dependencies. Local Pods, Podfile.lock and generated build files also exist. There is no Git metadata here, so authorship, staged changes and release history cannot be established. No AGENTS.md found. README.md describes setup, admin-managed content and EN/ES maintenance. The compliance plan §0.3–0.4 controls file ownership and execution. The mobile CI workflow would resolve packages and run analysis/tests.

The tree contains Flutter screens, models, networking/session services, shared widgets, translations, icon/font assets, Android/iOS runners, Firebase client configs, two Dart test suites, HTTP fakes and two recorded catalogs. There is no matching Laravel/admin source, migration, route table, OpenAPI definition, Firebase rules export, rights dossier or store history in the supplied project. README references external Laravel/MySQL, cPanel and cron. Prior projects are outside this baseline.

| Inventory | Source evidence |
|---|---|
| Identity | Revon Fit AI, package and Runner bundle fit.revon.app, version 1.0.0+1. pubspec.yaml:4, android/app/build.gradle.kts:32, ios/Runner.xcodeproj/project.pbxproj:515. |
| Runtime | Default HTTPS revon.fit/api/v1 can be overridden by API define (lib/config.dart:1). Local configured Flutter 3.50.3, Dart 3.14.3. Gradle wrapper 9.5.0, AGP 9.3.1, Kotlin 2.4.20, Google Services 4.4.4. Android minimum 26, compile 37, local FlutterExtension.targetSdkVersion 36. iOS minimum 15, phone and tablet, CocoaPods lock 1.17.0. Final distribution settings need artifact evidence. |
| Firebase | Android JSON, iOS plist, firebase.json and Dart options point to project revon-fit-f286e. Email/password, Google and Apple client flows (lib/core/auth.dart:48–113). Console enablement, project ownership, server token audience, OAuth clients/fingerprints, Apple capabilities and APNs credentials are unverified. Request redacted console evidence. |
| Direct packages, locked | firebase_auth 7.2.0, firebase_core 5.3.0, firebase_messaging 17.2.0, google_sign_in 7.2.0, health 14.0.0, image_picker 1.2.4, http 1.7.0, cached_network_image 4.1.1, flutter_timezone 5.1.1, intl 0.20.3, material_ui 1.14.0, share_plus 13.3.1, shared_preferences 2.5.6, url_launcher 6.3.3, video_player 2.14.1, Flutter and flutter_localizations from SDK. Dev: flutter_test (SDK), flutter_lints 6.0.0, flutter_launcher_icons 0.14.4. Full platform/transitive pins in pubspec.lock and ios/Podfile.lock. |

## Public checks

Anonymous HTTPS GETs on 18 December, TLS verification enabled, no credentials or submitted forms. Each final URL was the requested URL. Repeat from a signed-out browser after the owner makes corrections.

| Resource | Observed result | Acceptance |
|---|---|---|
| https://revon.fit/privacy | HTTP 404, “Page not found”. | P1/web owner: public 200 with branded policy, responsible entity/contact, actual processing, sharing, retention and deletion. Check both languages. |
| https://revon.fit/delete-account and ?lang=es | Both HTTP 200. Branded Revon Fit AI pages explain Profile → Settings → Delete my account, list data and mention limited backup retention. Only language links, no external request form, support address or other way to initiate deletion. | P2/web owner: provide an accessible, identity-verified outside-app request path and accurate retention details. Prove fulfillment separately. |
| https://revon.fit/api/v1/config | HTTP 200 JSON for Revon Fit AI. privacy, terms and support_email null. ai_enabled false. Both recordings have the same empty legal fields but ai_enabled true. | P1/admin: verify populated, reviewed EN/ES legal/support content. P4: reconcile flags across config, home, AI service, server gates and listing. Snapshot of one public response cannot establish private route behavior. |

## Owner decision matrix

The P6 digital monetization row was resolved on 18 December 2026 as **Fully Free-Only** for Android and iOS. Other rows remain pending owner approval. Preserve existing data and historical purchase rights; attach evidence before treating a dependent branch as release-ready.

| Decision | What is known | Evidence/decision to unlock work |
|---|---|---|
| First release or update, per store (P6/P7/P9) | 1.0.0+1 alone cannot distinguish them. | Publisher supplies both store histories, highest uploaded versions, signing continuity, active users and legacy purchases/grants. Preserve IDs and existing access in either branch. |
| Digital billing (P6) | **Approved: Fully Free-Only.** Client subscription route, plan reads and paid copy removed. | Backend must remove paid responses and payment gates for every account/client, preserve historical rights, prevent remote paid activation and inventory existing subscriptions. See P6 report. |
| Shop (P6) | Browse/detail with prices and availability. | Owner confirms goods classification and catalog-only intent, complete physical ordering/fulfillment, or explicit removal. Identify any digital/mixed items separately. |
| Audience, regions, access (P1/P2/P8/P9) | Picker allows 13+, account and measurements required. EN/ES do not establish territories. | Approve age groups and countries per store, age enforcement, field necessity, minor safeguards and which public content needs login. Confirm reviewer access privately. |
| AI (P1/P4) | Live public flag off, fixtures on. Named supplier unknown. | Approve off for all surfaces/server, or supply provider and subprocessors, data fields, region, training/retention/deletion terms, safety and report owner before enablement. |
| Device health (P2/P5/P7) | Read-only steps, two local calendar days, account-linked upload. | Approve platform scope, purpose, local-only vs optional server sync, retention/deletion, cloud recipients. Exclude device health from AI/marketing pending review. |
| Push (P2/P9) | FCM registration and notification display. | Approve service reminders only or separately opted-in marketing, identify sender, payload rules, unsubscribe and expiry. Device permission alone cannot authorize marketing. |
| Community (P1/P3/P9) | Profiles, posts, comments and blocking. | Owner chooses enabled/disabled across all users, confirms store category/social and child-safety applicability, names moderation lead/backup, contact, response targets and escalation coverage. |
| Publication and rights (P9) | Brand, bundled Barlow fonts/icons and backend-supplied media/text. | Publisher provides template license and distribution terms, content-provider authorization, asset/font/media rights, original content and customization evidence. Branded pages alone do not establish legal ownership. |

## Finding register

Each row records the outstanding release status **BLOCKED**. The source observations are verified by inspection unless identified as recorded or live. Paths beginning screens/, core/ or widgets/ are relative to lib/. Last column gives the acceptance check and responsible part. Policy codes refer to the linked authorities below.

| ID | Evidence and limit | Closure test / dependency | Policy |
|---|---|---|---|
| F01 | screens/settings.dart:183–198 conditionally renders legal text and contact. Public checks above confirm missing values. | P1/web: signed-out and settings EN/ES legal/contact accessible even when config fails. | A5.1, D |
| F02 | screens/auth.dart:135, screens/onboarding.dart:96 collect account/profile before a versioned notice flow. | P1/P2: notice before collection, server records required acceptance, optional choices independent. | A5.1, D |
| F03 | screens/community.dart:71,321 submits text directly. Profile photo upload at screens/profile.dart:252. | P1/P3: server requires current rules before publish/upload and rejects stale versions. | A1.2, U |
| F04 | screens/community.dart:113–148 has content reports and author block, no distinct report-user operation. | P3/admin: prove user/content reports enter staffed queue, filtering and blocks cover feed, detail and bookmarks. | A1.2, U |
| F05 | screens/chat.dart:69–80, core/models.dart:248. Recorded question/answer carry IDs, model exposes only role-derived state and content. | P4: report a specific current or historical response in-app, verify queue receipt and retry. | AI, A1.2 |
| F06 | screens/chat.dart:69–74 sends message and optional exercise_id. Backend augmentation and provider unknown. | P1/P4: approve field/recipient disclosure, deny/revoke stops forwarding, prove supplier terms. | A5.1, D |
| F07 | screens/chat.dart:43,75 reads availability/quota. Server controls unavailable. | P4/P8: review filters, age/medical safeguards, limits and transcripts lifecycle with operator. | AI, H, A1.4 |
| F08 | screens/subscriptions.dart:20–75 displays plans without buying. No billing SDK in pubspec.yaml. | P6: apply approved branch, test legacy grants and paid lifecycle if applicable. | A2.1/3.1, Pay |
| F09 | core/steps.dart:54–79 reads and uploads source/date/count for yesterday and today. | P5: purpose and account sync disclosure prior to read/upload, denial keeps manual features usable. | A5.1, H |
| F10 | android/app/src/main/AndroidManifest.xml:34–50 routes both rationale intents to MainActivity; MainActivity.kt inherits FlutterFragmentActivity without rationale UI. | P5/P7: open rationale from system on both Android generations while signed out. | HC |
| F11 | core/steps.dart:45,61 device-global steps_asked controls iOS state. | P2/P5: disconnect, OS revocation, switch mid-sync and reinstall never upload without current account consent. | A5.1, H |
| F12 | core/session.dart:65–74,127–139: DELETE profile then swallowed Firebase failure. Web page only offers in-app steps. | P2/server: test partial deletion, retry, blocked session recreation, external request and durable fulfillment. | A5.1, Del |
| F13 | core/auth.dart:100–113 reauthenticates Apple and deletes Firebase user. Provider revocation unproved. | P2/backend: demonstrate revocation and recovery for relay and ordinary Apple accounts. | A5.1, TN |
| F14 | core/auth.dart:70 passes serverClientId only. ios/Runner/Info.plist lacks GIDClientID and callback schemes. | P7/P2: configure correct iOS OAuth client and callback, test login/cancel/reauth. | A2.1/4.8 |
| F15 | ios/Runner/GoogleService-Info.plist exists, no matching Runner project resource reference. lib/main.dart:22 uses explicit options. | P7: inspect target resources and verify SDK initialization/callbacks in final package. | A2.1 |
| F16 | core/push.dart:41–49 shares cleanup try; core/session.dart:118–138 skips normal stop on rejection/deletion. | P2/server: fail logout offline then switch accounts, expire old token binding and suppress stale display. | A5.1, D |
| F17 | screens/onboarding.dart:14–21,83–109 requires DOB, gender choice, measurements, goal and training preferences. | P1/P8: approve minimum necessary fields, ages and regions, verify server validation and optional-field compatibility. | A5.1, D |
| F18 | screens/shop.dart:27,83–109 renders catalog and stock; no checkout. | P6: classify products, test approved scope against metadata and actual fulfillment if offered. | A2.1/3.1, Pay |
| F19 | screens/diet.dart:99,154–165 depends on server disclaimer, screens/chat.dart displays warning. | P8: verify fallback with missing metadata in both languages, expert content/claims review. | A1.4, H |
| F20 | screens/profile.dart:229–254 uses picker/camera, multipart upload. ios/Runner/Info.plist:36–43 contains purpose strings. | P1/P3/P7: disclose audience, moderate public photos, verify minimal merged permissions, cancel/remove. | A1.2/5.1, U/D |
| F21 | android/app/build.gradle.kts:24–55 inherits target 36 on local SDK, release can fall back to debug signing. | P7: release without upload credentials must fail; confirm actual target/signature against store. | A2.1, Android target |
| F22 | ios/Runner/Runner.entitlements:5–12 APS development, Apple login and HealthKit. Runner targets both device families. | P7: distribution profile, SDK, production push and phone/tablet behavior verified separately. | A2.1/2.4 |
| F23 | No app-owned Runner PrivacyInfo.xcprivacy. Local Pods include FirebaseAuth, GoogleSignIn and other SDK manifests. | P7/P9: reconcile required reasons, signatures and privacy report from later final archive. | A5.1, SDK |
| F24 | ios/Podfile:2–3 sets Specs source and iOS 15. ios/Podfile.lock:19 resolves Firebase/CoreOnly 12.19.3. Local Pods exist. Prior resolution incident is historical. | P7: later authorized clean resolution/startup on intended toolchain. Lock alone cannot pass release. | A2.1 |
| F25 | lib/main.dart:14,22 portrait orientation and Firebase init before runApp. iPad supports additional orientations in plist. | P8/P10: offline/init failure, tablet rotation, text scaling and accessible recovery. | A2.1/2.4, UX |
| F26 | core/api.dart:30–34,102–122 and core/models.dart:261–262 assume envelope and data types. | P8: malformed map/list/date/number/URL, zero goal and expired session yield safe localized states. | A2.1, UX |
| F27 | lib/app.dart:82–99 gates shell on ready session. | P1/P2/P9: agree login justification per surface, signed-out legal access, complete walkthrough with private reviewer login. | A2.1/5.1 |
| F28 | pubspec.yaml font/assets declarations, assets/icon and README branding instructions. No supplied chain of title. | P9/publisher: verify license, media rights, content provider and differentiation dossier. | A4.2/4.3/5.2 |
| F29 | Direct package inventory above plus FirebaseInstallations and messaging in Pod lock. No direct analytics, crash or ad package. | P7/P9: reconcile actual transitive SDKs, identifiers, destinations and settings with labels. | A5.1, D/SDK |
| F30 | core/api.dart:71–91 attaches bearer token over configured base URL. Backend ACLs/rules unavailable. | Backend/P2/P8: review middleware and object/media scope, run authorized isolated two-account denial tests. | A5.1, D |
| F31 | lib/l10n/app_en.arb and app_es.arb, test/screens_test.dart exercise localized screens. | P10: key/placeholder parity and human review of consent, errors, reports, dates and fallback. | A2.1, UX |
| F32 | README records declaration tasks; no signed console forms. | P9/owner: reconcile final SDK/server evidence to privacy, age, health, access and Data safety forms. | A5.1, D/H |
| F33 | core/push.dart:58–65 renders server notification title/body. Marketing use and payload contents unverified. | P2/sender: inspect sanitized payload examples, deny optional push, verify opt-out and lock-screen privacy. | A4.5.4, D |
| F34 | widgets/common.dart:184 caches network images. Recorded profile/UGC fixtures include account-shaped fields. | P2/P8: establish synthetic provenance or sanitize, test account cache purge after logout/deletion. | A5.1, D |
| F35 | android/app/src/main/AndroidManifest.xml:2–5 declares Internet, notifications, activity recognition and read steps. Queries include Health Connect, HTTPS, mailto and PROCESS_TEXT. | P7/P9: inspect later merged release manifest, remove unjustified plugin permissions and reconcile declarations. | H/HC, D |

## Authorities and verification scope

A refers to the numbered [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/). D, U, AI, H, Pay, UX and Del refer respectively to Play [User Data](https://support.google.com/googleplay/android-developer/answer/10144311), [UGC](https://support.google.com/googleplay/android-developer/answer/9876937), [AI-generated content](https://support.google.com/googleplay/android-developer/answer/13985936), [Health Content and Services](https://support.google.com/googleplay/android-developer/answer/16679511), [Payments](https://support.google.com/googleplay/android-developer/answer/9858738), [Functionality](https://support.google.com/googleplay/android-developer/answer/9898783) and [account deletion](https://support.google.com/googleplay/android-developer/answer/13327111). Technical references: [Health Connect setup (HC)](https://developer.android.com/health-and-fitness/health-connect/get-started), [Apple revocation (TN)](https://developer.apple.com/documentation/technotes/tn3194-handling-account-deletions-and-revoking-tokens-for-sign-in-with-apple), [SDK manifests](https://developer.apple.com/support/third-party-SDK-requirements/) and [Android target requirements](https://support.google.com/googleplay/android-developer/answer/11926878).

Only baseline.md and contracts.md were authored. No application/native/backend changes, dependency installation, analysis, Flutter tests, compilation, builds, signing, archives, uploads, deployments, production account operations, submissions, console edits or live configuration changes were performed. Acceptance checks are handoffs for authorized owners. Device behavior, authenticated services, retention, rights and final store declarations remain unverified.
