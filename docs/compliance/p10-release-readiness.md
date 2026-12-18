# P10 integration and release gate — 18 December 2026

**Legal-link follow-up, 18 December 2026:** The publisher supplied EN/ES Terms, Community rules, Support, Privacy and Delete account URLs. Source now connects them on signed-out legal surfaces and uses them as fallbacks in About when inline admin content or support email is absent. This does not wire the versioned registration/community consent services or verify live page content, support delivery or external deletion requests. The web tool could not open the supplied pages, and local DNS lookup failed; F01/F02/F03/F12 remain open.

**Decision: NO-GO.** This is a source-only integration pass. The existing screens and navigation were retained. This checkout has no `.git`, Laravel source, approved P0 product decisions, console access, device evidence or release artifact. Branch diffs and final artifact checks cannot be performed here. No finding is claimed store-compliant from source alone.

## Changes and static evidence

- `lib/config.dart`, `app.dart`, `main.dart`, `screens/settings.dart`: publisher-supplied EN/ES legal destinations are wired on signed-out surfaces and as About fallbacks. Firebase initialization failures show the existing recovery screen instead of aborting before `runApp`. Live page verification and versioned consent remain open; registration remains fail-closed.
- `screens/home.dart`, `screens/settings.dart`, `test/support/fakes.dart`: the Home Connect action now explains account-linked step sync in both languages. It remains unavailable on a real device until server-verifiable consent exists, so it cannot start an unverified upload. A Settings control stops future client sync. The steps progress card now handles a zero target. Device permission revocation and server erasure remain separate. The Home AI shortcut is suppressed while P4's assistant route is unavailable.
- EN/ES ARBs and generated localizations: account deletion text no longer promises immediate permanent erasure. It describes partial failure and service confirmation.
- Source-only checks: Dart formatter parsed and formatted six edited Dart files. Both ARBs are valid JSON and have identical user-facing keys; EN has 31 extra `@` placeholder metadata entries. The direct URL check returned HTTPS 200 for both privacy URLs and the deletion page. The Spanish privacy page presents a Spanish title. The deletion page still gives only in-app instructions; no outside-app request path was observed. The privacy page asserts immediate active-database deletion and identifies the AI supplier only as one of three companies; neither claim is supported by backend evidence.
- No static analyzer, unit/widget test, dependency resolution, app build or device test ran. Per §0.4 and Gate A, execution that may compile/download is a separate authorized phase.

## Finding register

`Source` means a client/native change exists, **not** runtime verification. Every row remains open for release unless stated otherwise. Policy links are in the plan §7.

| ID | P10 status | Remaining acceptance evidence |
|---|---|---|
| F01 | Source links present; BLOCKED | Supplied EN/ES legal/support/deletion URLs are wired. Live availability, approved content, monitored support and signed-out device review remain unverified. |
| F02 | BLOCKED | Registration callback still has no approved current terms/consent service. Server acceptance and all login routes must be tested. |
| F03 | BLOCKED | Community publish gate exists but its adapter is unbound; backend must reject stale/missing acceptance for posts, comments, public name and photo. |
| F04 | BLOCKED | User report endpoint, staffed moderation, filtering and cross-route block enforcement unproved. |
| F05 | BLOCKED | AI reporting and stable message-ID contract absent; P4 keeps assistant unavailable. |
| F06 | Source gated; BLOCKED | Provider, transferred fields, consent record, revocation and server enforcement unproved. Public policy names three possible providers rather than the actual recipient. |
| F07 | BLOCKED | Backend AI filtering, age/medical safeguards, rate limits, retention and moderator queue absent. |
| F08 | Client source updated; backend BLOCKED | Fully Free-Only approved; paid client route and copy removed. Backend access, plan responses, older clients and legacy entitlements remain unverified. |
| F09 | Source partial; BLOCKED | Step disclosure and unavailable state now in Home; real-device connection remains closed until server consent ledger and upload enforcement exist. Denial/revoke requires device test. |
| F10 | Source present; VERIFY | P7 rationale activity must be opened on Android 13 and 14+ while signed out and in both languages. |
| F11 | Source partial; BLOCKED | Local disconnect exists; backend must reject in-flight/stale uploads and erase already synced steps through a real request. |
| F12 | Source present; BLOCKED | P2 checkpoint and retry need durable backend/provider deletion orchestration. Public Play page lacks a browser request mechanism. |
| F13 | Source present; VERIFY | Apple authorization-code revocation and recovery on real accounts/devices. |
| F14 | Source present; VERIFY | iOS Google OAuth callback, provider setup and reauthentication on device. |
| F15 | VERIFY | Final iOS resources and actual Firebase/Google initialization. |
| F16 | Source present; BLOCKED | Sender must bind/expire FCM tokens and minimize lock-screen payloads; two-account offline switch test. |
| F17 | BLOCKED | Audience/region/field decisions, optional onboarding contract, server age gate and existing-user policy. Current wizard still requires extensive fields. |
| F18 | BLOCKED | Catalog-only versus physical checkout decision and actual product/listing consistency. |
| F19 | Source present; VERIFY | P8 fallback exists; qualified review of actual diet content and safety claims. |
| F20 | BLOCKED | Public profile name/photo consent, moderation, upload gate and merged picker permissions. |
| F21 | Source present; VERIFY | Final Android target/signature, Play signing and version history. |
| F22 | VERIFY | Distribution provisioning, APNs production and iPad behavior. |
| F23 | VERIFY | Exact iOS archive privacy report, SDK manifests/signatures/reasons. |
| F24 | VERIFY | Authorized clean native dependency resolution and real startup. |
| F25 | Source partial; VERIFY | Firebase init now falls back to an EN/ES startup error; offline startup, reopen, iPad orientation, large text and recovery device tests. |
| F26 | Source partial; BLOCKED | P8 API envelope hardening exists; shared `core/models.dart` still has direct casts/parse and zero-target risks. Malformed backend responses require tests and model hardening. |
| F27 | BLOCKED | Owner decides justified login gate for public content; legal access added, reviewer account and guest catalog/blog decision pending. |
| F28 | BLOCKED | Publisher supplies template/content/font/media rights and original-provider proof. |
| F29 | VERIFY | Final resolved SDK inventory and actual Firebase/FCM/processor data handling. |
| F30 | BLOCKED | Laravel token validation, resource/media ACL, deletion tombstones and two-account denial tests. |
| F31 | Source partial; VERIFY | ARB user-facing key parity passes; human EN/ES legal, consent, report, accessibility and date review pending. |
| F32 | BLOCKED | Final Play Data safety, App Privacy, health, age and reviewer-access answers need signed field evidence. |
| F33 | BLOCKED | Sender purpose, promotional opt-in and actual notification payloads unverified. |
| F34 | Source partial; VERIFY | P2/P8 cache clearing exists; fixture provenance and two-account disk/media purge test pending. |
| F35 | VERIFY | Final merged Android release manifest, plugin permissions, ABI/16 KB and Play declarations. |

## Required next phase and private reviewer access

First obtain approved legal text and working support, an external deletion request flow, P0 audience/monetization/AI/community decisions, backend consent/moderation/deletion/ACL evidence and release-owner sign-off. Then separately authorize analyzer/tests, native resolution, device/test-track testing and artifact inspection per plan §5. Each console field needs the evidence record described in `store-declarations.md`; no form value is final yet. Create a preverified synthetic reviewer account privately, test full EN/ES access without OTP/MFA, and enter its credentials only in the stores' private review fields. Never put credentials in this repository.

**Actions not performed:** no build, upload, publication, backend deployment, live account deletion, Firebase/store console change, product creation, dependency install, compilation, device test or form submission.
