# Revon Fit AI — App Store & Google Play Pre-Submission Compliance Plan

**Revision:** V3 | **Policy review date:** 18 December 2026 | **Scope:** Flutter Android + iOS, Laravel API/Firebase integration, store declarations  
**Release status:** **NO-GO — outstanding code, backend and release-verification work**  
**Audited input:** `revon.zip` (`revon/`); app identifier `fit.revon.app`; version `1.0.0+1`; API `https://revon.fit/api/v1`  
**Audit baseline SHA-256:** `5867a2abd785b9ca7814a6253d8c094c32ee75bcd143d47909f1a2d404f16eb1`

> **Purpose:** A practical master checklist and copy-ready, independently assignable Codex implementation prompts. Fix the real user experience, not simply the wording in store forms. Do not submit until all applicable requirements have evidence. No static audit or developer can guarantee first-attempt approval.

## 0. How to use this document

### 0.1 Audit scope and limitations

- The current ZIP contains 37 Dart files (including localization), native Android/iOS projects, dependency manifests and recorded English/Spanish API test fixtures. The audit reviewed the application flows, API calls, permission handling, authentication, store-facing configuration, subscriptions, community, AI, health, profile, shop, notifications, and existing tests.
- This is the **December 18 uploaded version**, not the earlier Revon project with Razorpay/Stripe/Paystack. Do not assume old implementation findings apply. This ZIP has no IAP/billing dependency or external checkout implementation.
- Laravel source, live admin settings, Firebase rules/settings, store accounts, production payment products, uploaded binaries, and actual review-device behavior were not included or verified. Recorded responses are evidence of the snapshot, **not proof of current production configuration**.
- The public URLs `https://revon.fit/privacy` and `https://revon.fit/delete-account` are documented in README. Their current content/availability was not verified.
- No source was modified, no dependencies installed, no tests executed, no APK/AAB/IPA/archive generated, and nothing uploaded or changed in App Store Connect/Play Console during the audit.
- Apple review discretion, template similarity, third-party content rights and region-specific obligations remain outside a static source verdict. Policies and SDK requirements change: re-check authoritative links before actual submission.

### 0.2 Status legend

| Status | Meaning |
|---|---|
| **FIX** | Confirmed missing, incomplete or risky implementation in the uploaded source; resolve before release. |
| **VERIFY** | Implementation may satisfy the policy, but runtime, backend, account or final package evidence is missing. Do not classify as passed. |
| **PRESENT** | Source contains the relevant feature; still test behavior and backend enforcement. |
| **CONDITIONAL** | Applies only if the corresponding feature, market, account type, SDK or user audience is in scope. |
| **N/A — snapshot** | No matching feature found in the present source; recheck merged manifest, resolved SDKs and final backend behavior. |

### 0.3 Parallel execution plan

First have Codex perform **P0**. After decisions and contracts are locked, **P1–P8** can run in separate Git branches/worktrees (with no shared-file edits), **P9** can work read-only in parallel, then run **P10** after the feature branches merge. These prompts are designed to be pasted into separate Codex sessions; each session must have access to this file and the same baseline.

| Part | Task | Primary ownership | Dependency / integration |
|---|---|---|---|
| P0 | Inventory, feature decisions, API contracts, baseline | `docs/compliance/` only | First |
| P1 | Legal pages, consent, age/data minimization | New `lib/features/compliance/`; compliance-specific tests | P0; route hooks supplied to P10 (do not edit auth/onboarding/settings directly) |
| P2 | Auth, account deletion, session isolation, push | `lib/core/auth.dart`, `session.dart`, `push.dart`, `lib/screens/auth.dart` | P0; P1 consent interface and P5/P6 integration hooks |
| P3 | Community UGC and moderation | `lib/screens/community.dart`, new `lib/features/community/` | P0; consume approved consent contract; blocked-users/settings hook handled by P10 |
| P4 | AI privacy, reporting, safety | `lib/screens/chat.dart`, new `lib/features/ai/` | P0; consent/data boundaries from P1/P5 |
| P5 | Health integration and health permissions | `lib/core/steps.dart`, new `lib/features/health/` | P0; native manifest/iOS plist/hook changes proposed to P7/P10 |
| P6 | Subscriptions, payments, shop | `lib/screens/subscriptions.dart`, `shop.dart`, new `lib/features/billing/` | P0 monetization choice; dependency and profile hook changes proposed to P7/P10 |
| P7 | Native platform release & SDK/permission configuration | `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`, `lib/firebase_options.dart` only if required | P0, P5/P6 native requirements; coordinate before applying them |
| P8 | Content safety, accessibility, completeness, runtime hardening | `lib/screens/diet.dart`, `exercises.dart`, `workouts.dart`, `schedule.dart`, `metrics.dart`, `reminders.dart`, `blogs.dart`, `search.dart`, `history.dart`, `notifications.dart`, `lib/widgets/`, `lib/core/api.dart`, `format.dart` | P0; shared UI/model integration requests to P10 |
| P9 | Data inventory, privacy labels, store forms, release documentation | `docs/compliance/store-declarations.md`, `docs/compliance/data-inventory.md` | Read-only against app; refresh after integration |
| P10 | Integration, final audit, verification and release gate | Shared files, conflict resolution and final acceptance | LAST; all parts reviewed |

**Shared-file rule:** P10 owns `lib/core/models.dart`, `lib/app.dart`, `lib/main.dart`, `lib/config.dart`, `lib/screens/settings.dart`, `profile.dart`, `onboarding.dart`, `home.dart`, `shell.dart`, `lib/l10n/`, existing `test/support/` and cross-feature tests. Other parts provide exact integration patches/requests, interfaces, proposed localization keys (EN + ES), API fixture changes and tests in separate `test/compliance/pX_*` files. P7 alone owns native files and dependency manifests. P2 owns session/auth and should document hooks required by P1/P3/P4/P5/P6. If a task needs a different file, coordinate with its owner; do not silently edit the same file from two worktrees.

**Backend parallelism:** If real Laravel source exists locally, use separate worktrees and agree API schema/route ownership first. Domain-specific backend implementations may run in parallel after P0. Shared migrations, authentication middleware, routing and policy configuration need an integration owner. If only Flutter code is available, write proposed contracts and mark **BLOCKED—backend required**. Never fabricate a successful endpoint response or use an insecure client-only workaround to pass review.

### 0.4 Mandatory common instructions for every Codex prompt

Copy this common block along with the relevant part prompt, or tell Codex to read section 0.4 before implementing.

```text
Read Revon_Fit_Store_Compliance_Plan.md (especially sections 0, 1, and your assigned part).
Work on this part only. First inspect actual current code, repo instructions and git diff; use the
provided findings as leads, not proof the issue still exists. Verify current official policy
and SDK documentation linked in the plan where applicable. Preserve app identity fit.revon.app,
branding, existing UI style, navigation, English/Spanish support and production functionality.
Do not overwrite unrelated or uncommitted changes; coordinate shared files per ownership map.
Do not create APK, AAB, IPA, archives, run app builds, publish/upload, deploy backend, change live
Firebase/store settings or perform destructive live actions. Do not run commands that implicitly
build packages; only inspect and make approved source changes. Add test cases or a test plan;
actual analysis/test execution requiring dependency installation or compilation is a separate
authorized integration step. Never commit secrets, passwords, private keys, server tokens,
reviewer credentials, or real personal data to the repository.
For each required fix: identify actual file:line and policy, implement only within your ownership,
add robust error handling and acceptance tests, update your part report, and request any missing
shared-resource changes with exact patch/dependency instructions. Do not invent backend endpoints.
If prerequisite data/products/backend are missing, implement safe graceful behavior and document
blocked items/real API contract; do not hide active non-compliant functionality solely from reviewers.
Return: finding ID; status (FIXED source only / VERIFIED with evidence / BLOCKED / N/A);
files changed; policy link; how to reproduce/accept; backend/console dependencies;
any shared merge request; residual risks. Include explicit list of actions NOT performed.
```

---

## 1. Master audit register

Paths and line numbers refer to the uploaded baseline. Re-locate symbols after changes. A source fix is not automatically a runtime pass.

### 1.1 Confirmed source/snapshot findings and priority risks

| ID | Priority / status | Evidence and requirement | Owner |
|---|---|---|---|
| F01 | P0 FIX | `test/support/fixtures-{en,es}.json` GET config has null/empty `privacy`, `terms`, `support_email`. `settings.dart:183–201` displays links only when values exist. Verify live settings and ensure accessible links. Apple 5.1.1(i), 1.2, 1.5; Google User Data/UGC. | P1 |
| F02 | P0 FIX | `auth.dart` welcome/registration and mandatory onboarding have no privacy notice/terms flow. Privacy information should be accessible before collection; consent when required, not bundled with optional data. | P1/P2 |
| F03 | P0 FIX | `community.dart:70–72, 319–324` directly posts text/comments without terms acceptance. Personal profile names/photos also become community UGC. Enforce versioned acceptance before UGC creation/upload, including server checks. | P1/P3 |
| F04 | P0 FIX/VERIFY | `community.dart:113–165` reports posts/comments and blocks users; direct report-user path missing. No evidence of proactive abuse filtering, timely admin review, escalation or blocking enforcement. | P3 |
| F05 | P0 FIX | `chat.dart:61–82, 86, 153` sends prompts and displays answers; no AI-response reporting/flagging. `ChatMessage` model exposes only text/role. Google AI-generated content, Apple 1.2. | P4 |
| F06 | P0 FIX/CONDITIONAL | AI consent/provider disclosure missing from app; prompts go through backend. Confirm whether personal/health data reaches external AI providers and obtain explicit prior permission where applicable. Apple 5.1.2(i); Google User Data. No unsupported assumption about model provider. | P4/P1 |
| F07 | P0 VERIFY | Backend AI filtering, age-safe response safeguards, medical/unsafe fitness or diet handling, rate limits, data retention/training use not visible. Disclaimer alone is insufficient. | P4/P8 |
| F08 | P0 FIX | `subscriptions.dart:20, 25, 40–75` shows paid plans/tier and “cannot be bought in the app yet”. Fixture includes free + paid plan; no in-app billing or checkout in this ZIP. Choose complete paid digital billing or free-only release; no demonstrated third-party payment violation in current snapshot. Apple 2.1, 3.1.1/3.1.2; Google Payments. | P6 |
| F09 | P0 FIX | `steps.dart:54–79` requests read steps and sends yesterday/today to Laravel; only brief health purpose string and Connect button. Missing clear disclosure of account-linked server sync and app-level opt-out. Apple 5.1.1/5.1.3; Google Health/User Data. | P5 |
| F10 | P0 FIX | Android Health Connect rationale intents in main manifest point to ordinary `MainActivity`; Kotlin class does not display privacy/rationale when launched. Handle both Android 13 and earlier and Android 14+ intent paths. | P5/P7 |
| F11 | P0 FIX | `steps.dart:45–47, 60–61` device-global `steps_asked` is not proof of iOS read permission or account consent; logout/switch can leave previous consent; no disconnect. Ensure account-specific, explicit sync consent and no further upload when disconnected. | P5/P2 |
| F12 | P0 FIX | `session.dart:127–139`: backend DELETE profile then silently swallows Firebase deletion failures. Re-login can potentially recreate a backend profile (`auth/session`). Robust delete workflow + token invalidation + retry/confirmation; verify entire data deletion. | P2 |
| F13 | P0 FIX/VERIFY | `core/auth.dart:100–113` Apple reauth then Firebase delete, no explicit Sign in with Apple revocation visible. Implement appropriate token revocation or verify backend-owned revocation. Apple account deletion guidance. | P2 |
| F14 | P0 FIX | iOS `Runner/Info.plist` lacks `GIDClientID` and `CFBundleURLTypes`; Dart `google.initialize` does not pass iOS clientId. Google Sign-In shown on iOS. Add correct client ID or supported Dart initialization, and required reversed URL scheme; verify actual callbacks. | P7/P2 |
| F15 | P1 VERIFY | `GoogleService-Info.plist` file exists but not referenced by Runner PBX resources. Explicit FirebaseOptions initialize Firebase, so this alone does not prove Firebase fails. Verify required bundled configuration and target resources for all SDKs. | P7 |
| F16 | P1 FIX/VERIFY | `push.dart:41–49`: API logout and FCM token deletion share one try; failure can skip cleanup. `session.dart` rejection logout/deletion does not use normal Push.stop; `Push._show` does not verify account/session before displaying. Possible prior-account notification leakage, especially with offline logout or account switches. | P2 |
| F17 | P1 VERIFY/FIX | `onboarding.dart:14–24,83–109`: minimum selectable age 13, mandatory DOB/gender/size/goal; backend enforcement and reason for required fields unknown. Choose audience, minimize required data, verify age safeguards and rating questions. | P1/P8 |
| F18 | P1 VERIFY | `shop.dart:83–109` only product descriptions/prices/availability, no checkout. A catalog can be legitimate; confirm intended experience/metadata, or complete physical goods flow or remove the unfinished feature consistently. Do not require store IAP for physical goods. | P6 |
| F19 | P1 VERIFY | `diet.dart:99–102,154–165` disclaimer is backend metadata-dependent; fixture has one. AI disclaimer is present; ensure relevant health safety information always displayed, accurate non-medical claims, reliable content validation. | P8 |
| F20 | P1 VERIFY | `profile.dart:229–254` photo picker/camera uploads a profile photo. Visible purpose strings are present. Ensure minimal picker permissions in merged manifest; photo publicly visible in community if used there; explain use and moderate images/nicknames. | P1/P3/P7 |
| F21 | P0 VERIFY | `android/app/build.gradle.kts` compileSdk 37; targetSdk = Flutter target, not proven actual target >= 36. Release fallback to debug signing if no key.properties; no upload key in ZIP. Confirm actual target/release signing and remove unsafe release fallback. | P7 |
| F22 | P0 VERIFY | iOS deployment target 15.0 and iPhone/iPad enabled; `Runner.entitlements` includes HealthKit, Apple Sign-In, APS development. Check real distribution provisioning, production push entitlement, SDK version (Xcode 26+), native dependency support and iPad behavior. | P7 |
| F23 | P1 VERIFY | No `PrivacyInfo.xcprivacy` in uploaded app source. That is not proof required SDK manifests are absent in final binary (Pods/packages not supplied). Audit required reason APIs and actual SDK privacy manifest/signature coverage; add truthful app manifest where needed. | P7 |
| F24 | P0 VERIFY | Real release startup/native dependency error risk: historical CocoaPods report from user showed Firebase/CoreOnly 12.19.3 spec resolution/HTTP2 CDN failure; Podfile platform commented. Resolve real toolchain/network/dependency compatibility without arbitrary SDK downgrade or fake podspec. | P7 |
| F25 | P1 VERIFY | `main.dart:14,22–25` portrait lock; iPad orientations declared in plist. Firebase init not caught before runApp. Check startup failures, iPad layouts, permission-denial paths, accessibility, network errors and full functionality. | P8/P10 |
| F26 | P1 VERIFY | Models use direct type casts and dates/numbers from API; `Api._send` treats server response shape as trusted JSON. Validate contracts and graceful failures; no crashes from missing fields, zero targets, malformed URLs, stale auth or failed images/videos. | P8 |
| F27 | P0 VERIFY | Login gates all features; significant account-based functionality makes login potentially justified (Apple 5.1.1(v)). Review whether generic public catalog/blog/exercise/legal pages should be accessible without login. Credentials must permit complete review, no OTP/MFA barriers. | P1/P2/P9 |
| F28 | P0 VERIFY | Purchased/commercial template: seller/branding alone insufficient. Apple 4.2.6/4.3, Google Spam/repetitive content and both IP policies. Demonstrate original content-provider submission and meaningful customization; confirm rights to all assets/fonts/media/content. | P9 + owner |
| F29 | P1 VERIFY | SDK list contains Firebase Auth/Core/Messaging, Google Sign-In, health, photo picker, network/cache, shared preferences, timezone, share, video, url launcher. No Analytics/Crashlytics/ad SDK explicitly declared; inspect transitive SDKs, final native manifests, actual data processing incl. FCM/Firebase installation IDs. | P7/P9 |
| F30 | P0 VERIFY | Backend authentication and data ownership: defaults HTTPS and bearer Firebase ID token (`api.dart:71–91`), but Laravel auth authorization and deletion not included. Confirm token verification, object ownership, private media, no IDOR/other-account data. | P0/P2/P8 |
| F31 | P1 VERIFY | English+Spanish localization present; every new privacy/consent/disclosure/report/error string must be localized. Recorded fixture text is not production evidence. | P10 |
| F32 | P0 VERIFY | Privacy/data safety disclosures, permission declarations, health apps form, age rating and review access are not source artifacts. Complete only from verified final app/SDK/backend behavior. | P9 |
| F33 | P1 VERIFY | App may send health or private reminder text in push; no documented marketing opt-in. Notifications must remain optional and not expose sensitive data; separate optional promotional consent if applicable. | P2 |
| F34 | P1 VERIFY | Local network-image cache may retain downloaded user avatars/content; photo file and test fixtures may contain private data. Review local persistence, remove personal data in fixtures, purge account-specific caches/files as appropriate. | P2/P8 |
| F35 | P1 VERIFY | Android permission list: INTERNET, POST_NOTIFICATIONS, ACTIVITY_RECOGNITION, READ_STEPS; queries include Health Connect, HTTPS, mailto and PROCESS_TEXT. Camera/gallery plugin can affect merged manifest. No evidence of broad location, contacts, SMS/call-log, all-files, background location, accessibility, VPN, exact alarms, persistent microphone, or broad media permission in source. Verify actual final manifest and remove unjustified permissions. | P7/P9 |

### 1.2 Features present in source (not fully verified)

| Area | Evidence | What still needs confirmation |
|---|---|---|
| Sign in with Apple | `core/auth.dart:80–85`, iOS entitlement, visible iOS auth button | Login, hide-my-email, reauth, token revocation, live Apple/Firebase providers |
| Email auth | Firebase register/sign-in, verification, password reset | Production reviewer account, failure cases, account identity |
| Account deletion UI | Settings → Delete my account, password reauth dialog, DELETE profile | Permanent server/Firebase/provider deletion incl. data, outside-app Google request |
| Community | Report post/comment, block/unblock, own delete | Report users, policy acceptance, real moderation and response |
| Steps | HealthKit and Health Connect read-only type `STEPS`; denial/unsupported states | Consent, opt-out, accurate data, permissions and server disclosure |
| Network | HTTPS default + bearer token, no source bypass of TLS validation seen | Release endpoint/redirects/media URLs, server authorization, secure storage |
| AI | Server conversations, disclaimer and errors | Reporting, safe content filtering, consent, appropriate claims |
| Workouts/diets/logging | Native screens, tracking, planning, videos, favorites and history | Real content quality, license, safety, backend and device tests |
| Optional push | FCM permission request; features not dependent on notifications | Correct scoping, consent, token cleanup, privacy-safe content |
| Profile photo picker | System image picker and iOS purpose strings | Merged manifest, denial and cancellation, no broad file access |
| No obvious ad/tracking/payment SDK | No direct advertising or analytics/crash-reporting SDK listed; no IAP/checkout | Transitive SDKs, partner/backend collection, actual payments and marketing behavior |

---

## 2. Copy-ready implementation prompts

### P0 — Final inventory, product decisions and backend contracts (run first)

**Policy coverage:** Apple 1.2, 2.1, 3.1, 4.2/4.3, 5.1; Google User Data, Payments, Health, AI, UGC, Functionality.

```text
Implement P0 documentation and readiness decisions. Do a full repository inventory including any
Laravel backend/admin application if available, the real API schema, configs, privacy policy URLs,
current Firebase project and authentication settings (without exposing credentials), iOS and
Android identifiers, dependency versions, and project instructions. Reconfirm the F01-F35
baseline against actual files. Identify what is present but not proven, and list blockers.

Produce docs/compliance/baseline.md and docs/compliance/contracts.md:
- Evidence and status for every F-ID; live verification only through authorized read-only
  methods; do not call destructive or account-creating production API endpoints.
- Feature decisions requiring owner approval: free-only vs paid digital subscriptions;
  whether the shop is a physical-product catalog/store; supported age range and target regions;
  AI enabled/disabled and named provider/subprocessors; HealthKit/Health Connect enabled
  and data sync scope; marketing push/no marketing; social category and moderation ownership.
- Explicitly identify whether this is a first release or update (preserve package/bundle IDs,
  versioning and existing user/purchase rights). Verify template license and actual content
  provider ownership; do not rename a company to evade review.
- Define versioned legal/consent contract (separate terms, health sync and third-party AI
  permissions), account deletion contract including Firebase/provider revocation, community
  report/user-block/terms and moderation contract, AI response ID/reporting and privacy contract,
  health sync opt-out/deletion and data lifecycle, and payment entitlements if paid.
- Map existing endpoints from the ZIP; do not invent claims or call proposed routes existing.
  For new capabilities, specify method/path, auth, request/response fields, validation,
  error codes, pagination, idempotency and security behavior for backend review.
- Specify shared Dart interfaces/hooks and localization key allocation so P1-P8 can work
  in isolation. Provide owner decisions or mark uncertain items BLOCKED.
- Confirm real public privacy/deletion URL is HTTPS, reachable without login, owner-branded
  and suitable for store review when available. Do not publish or edit live website.

Exit: return decision matrix, backend contracts and parallel task ownership; no source builds,
no live state changes. If owner/backend is unavailable, ask or clearly mark decisions pending.
```

**Exit criteria:** Decisions documented; every subsequent agent knows what features are in release and what API/consent contract they may implement. No fabricated endpoints. Do not quietly drop user entitlements in an existing app.

### P1 — Privacy, legal content, consent, age gate and data minimization

**Findings:** F01, F02, F03, F06, F17, F20, F27.  
**Files:** new compliance module; propose hooks to `screens/auth.dart` (P2) and shared `onboarding.dart`, `settings.dart`, `profile.dart` (P10); inspect `core/models.dart`, `session.dart`, config fixture.

```text
Implement P1 using approved P0 contracts. Audit Welcome, Email, Google/Apple login, onboarding,
profile/photo upload, community entry and Settings/About. Build reusable localized compliance UI
and state/contract helpers outside shared files.

1. Always provide functional Privacy Policy, Terms of Use/community rules and support contact
   access; signed-out and signed-in routes must be able to reach applicable legal information.
   Use verified official HTTPS URLs / accurate owner-provided policy text. Fix absence/empty
   remote config behavior: never silently hide required legal/support links. A neutral failure
   state with a working fallback link is acceptable only if verified; never invent the policy.
2. Draft a policy CONTENT CHECKLIST for owner/legal review: entity/app identity, contact,
   all categories/purposes (auth/profile, DOB, fitness/steps, nutrition/weight, health sync,
   photo/public UGC, AI conversations, notifications/device identifiers, provider SDKs),
   data recipients and purposes, retention/deletion, user rights and withdrawal, security,
   children/age policy, international processing where applicable. No false "no data" claims.
3. Require explicit, versioned acceptance of terms/community guidelines before any UGC
   creation/upload (posts, comments, profile name/photo as applicable). Retrieve/enforce
   backend state so reinstall/device switch cannot bypass; no acceptance by mere navigation.
4. Keep the privacy notice separate from consent for optional health sync or third-party AI;
   do not bundle optional processing into mandatory sign-up. Allow refusal/withdrawal without
   blocking unrelated functionality. Coordinate per-account consent with P4/P5/P2.
5. P0 defines target audience. Current date picker allows users 13+ and only after account
   creation. Implement accurate, neutral age validation appropriate to audience, backend
   enforcement before unsafe features, no teen-inappropriate experiences. If adult-only is
   chosen, enforce it, including existing/alternate sign-ins and server authorization; never
   simply misdeclare the rating. Verify Kids/Families/region-specific rules if in scope.
6. Review necessity of every required profile field; provide a skip/optional path for data
   not necessary to user-facing core features. Allow access to legal pages and support without
   collecting unrelated profile fields. Significant account features may justify login;
   document why and provide guest access for unrelated public content where appropriate.
7. Give P2/P10 exact route hooks, localized EN/ES keys, accessibility labels, signed-out and
   signed-in flows, test cases. No changes to shared files in this branch.

Acceptance: privacy and terms visible even before registration; real policy page accessible;
community acceptance enforced; deny optional consent safely; age/server policy effective;
version change triggers appropriate re-consent; user can withdraw consent where applicable.
```

**Manual policy references:** Apple 5.1.1(i–v), 5.1.2(i), 1.2, 1.5; Google User Data, UGC, Target audience. A checkbox with no real backend enforcement is not a completed fix.

### P2 — Authentication, account deletion, security and notification isolation

**Findings:** F02, F12–F16, F27, F30, F33, F34.  
**Files:** `core/auth.dart`, `core/session.dart`, `core/push.dart`, `screens/auth.dart`; coordinate P1/P5 and P7; Settings hook goes to P10.

```text
Implement P2. Keep email/password registration, verification, password reset, Google Sign-In
and Sign in with Apple working. Verify all providers on both platforms using their real SDK
contracts and P7 native config requests; handle cancellation, invalid credentials, lost
connection, expired token and identity conflicts with localized feedback. Do not remove Apple
login while offering Google login on iOS unless an actual Apple 4.8 exception applies.

1. Wire P1 pre-registration policy/consent and legal access through approved interfaces.
   Account creation and sign-in must use the right Firebase user, and no signed-in stale user
   should be reused incorrectly after an interrupted backend session. Reject invalid/expired
   credentials safely. Verify server checks token project, audience, UID and disabled account.
2. Fix in-app deletion in Settings. Reauthenticate the correct user, ask transparent
   confirmation, explain what is deleted, show accurate progress/failure/result. Current
   Session.deleteAccount deletes Laravel profile then swallows Firebase delete errors; replace
   with a robust, idempotent/retryable, fully coordinated workflow. Do not present a false
   success or enable accidental silent recreation by surviving Firebase login.
3. Coordinate server deletion of profile, credentials/auth mapping, photos, posts/comments,
   bookmarks/history, metrics, health records, schedules, reminders, AI sessions/messages,
   notification tokens, entitlements as appropriate and associated personal data. Specify
   legitimate retention exceptions only if actually required, disclosed and minimized.
   On Apple login, revoke authorization tokens using the documented API/Firebase-supported
   mechanism and real authorization code/credential; do not claim Firebase delete alone
   revokes Apple tokens. Do not store provider secrets in the client. Google provider revoke/
   disconnect when appropriate; clean local state. Preserve users' lawful access/deletion
   rights regardless of subscriptions; explain cancellation separately if they have one.
4. Confirm a public outside-app deletion request page for Play that is accessible without
   installing the app, clearly identifies Revon Fit AI/developer, supports a real deletion
   request and describes data deletion/retention. Implement backend/web part only if repo
   available and approved; do not fake a working URL.
5. Make all logout paths (normal, forced auth rejection, expiration, account deletion, offline)
   prevent old-account leakage. Manage FCM registrations, token refresh, backend device
   reassignment, listener scope, token deletion/retry independently of API logout success,
   no sensitive foreground display for signed-out/stale account. Account-switch in-flight
   operations must not use a new user's token. Clear account-scoped data/caches and health/AI
   consent via approved hooks; never transfer all users' history/cache across accounts.
6. Notifications remain optional. Ask in meaningful context (reminders/schedule) or clearly
   explain the requested permission; handle deny/revoke. Avoid personal health details on
   lock screen. If marketing exists, require separately documented explicit opt-in and
   easy opt-out; if no marketing exists, verify actual server payload purpose and disclose
   only actual use. Confirm production APNs/FCM Firebase setup with P7/P9.
7. Review authentication-related backend ACLs, user identifier handling, rate limit and
   sign-out/revocation/retry race conditions. Report other backend security requirements to P0.
8. Add tests for sign-in flows, deletion success vs partial failure, cancelled reauth,
   Apple token revocation, repeat/duplicate deletion, logout failure, token refresh,
   cross-account notifications/data isolation and no false-success messages.

Acceptance: all three sign-in options function on applicable devices; delete reliably removes
account/data and cannot recreate it silently; external request is real; stale account never
receives another account's push/data; notification denial does not break functionality.
```

**Policy references:** Apple 4.8, 5.1.1(v), 4.5.4; Google User Data/account deletion; Apple Sign in with Apple revocation technical note.

### P3 — Community/UGC, user safety and moderation

**Findings:** F03, F04, F20, F17, F28.  
**Files:** `screens/community.dart`, feature module; `settings.dart` blocked-users changes to P10, terms UI to P1.

```text
Implement P3. Inspect actual posts, comments, avatars/nicknames, bookmarks, sharing, reporting,
and blocking. Preserve functional existing reporting/block/unblock/delete and server-backed UI.

- Enforce P1 versioned terms/community rules before posting/commenting and other UGC upload.
  Rules must prohibit abusive, hateful, harassing, threatening, sexual/exploitative, illegal
  and other objectionable content, bullying and infringement; make legal/support access easy.
  Server must enforce the acceptance and behavior policy, not just the client.
- Add clear Report User as distinct from Report Post and Report Comment, including profile
  identity/photo abuse as applicable. Supply stable author/content IDs, localized reasons,
  confirmation, error handling and privacy-safe duplicate prevention. Use approved real
  report endpoints or mark backend missing; do not send to an invented path.
- Verify existing current report reasons available; fallback if the configuration fails
  without making a user unable to report. Keep block accessible and immediately update
  feed, comments, bookmarks, details and other exposed content. Block server-side,
  test both directions as promised by product behavior, and make unblock manageable.
- Implement/verify moderation service with prevention/filtering before inappropriate
  content is posted, reasonable safeguards for profile pictures/text, reporting queue,
  prompt human review, takedown, sanctions/ban and repeat offender controls. Define
  moderator ownership, response SLA, appeal/false-positive route and accessible support.
  No unnecessary personal data in report payload. Ensure banned users cannot bypass via
  direct API, refresh, alternate routes, or hidden UI.
- If classified as Social/anonymous/random chat/dating or otherwise subject to Google's
  Child Safety Standards, document published CSAE prohibition, feedback/report mechanism,
  process for confirmed CSAM reporting to relevant authority, compliance and designated
  child-safety contact. Fitness community does not automatically make the app Social;
  confirm actual category/app behavior. Apply safeguards for teens as applicable.
- Confirm app does not enable anonymous/random stranger chat, adult content or prohibited
  experiences unless separately reviewed; current AI chat is not peer-to-peer messaging.
- Add acceptance cases: publish and comment only with valid consent; report content and
  user; report failure; block removes content including bookmarks/detail; unblock;
  moderation removes content across clients; moderated profile photo/name; support contact;
  disabled/unverified users treated consistently with documented rules.

If backend/admin repo is absent, provide the required implementation contract and mark
enforcement/operations BLOCKED. Do not claim a report menu alone is sufficient moderation.
```

**Policy references:** Apple 1.2, 1.5; Google UGC, Child Endangerment (conditional), applicable IP rules.

### P4 — AI assistant consent, reporting and content safety

**Findings:** F05–F07, F17, F19, F29.  
**Files:** `screens/chat.dart`, feature module; ChatMessage ID/API schema changes to shared model owner P10.

```text
Implement P4 for the existing server-driven fitness AI assistant. Review GET ai, POST
ai/conversations, POST ai/conversations/{id}/messages and message history. Determine real
provider and whether prompts, DOB/age, weight, diet/exercise history, health data, user/device
identifiers or any personal info reach third parties; do not assume a specific AI service.

1. Add prominent just-in-time information before first personal-data transfer describing
   actual information, purpose, provider/recipients, data use and link to full privacy
   policy. Obtain explicit, affirmative, per-account permission before sharing personal
   data with third-party AI where applicable; respect deny, revoke and changed provider/policy.
   Do not send prompts or personal data before required consent. Keep unrelated app features
   functional. Do not confuse a medical warning with privacy consent.
2. Minimize AI payload/context; do not send HealthKit/Health Connect data or unrelated
   sensitive personal data to an external model without a separately verified permissible
   health use case and policy compliance. Safest design: exclude device-derived health
   data from external AI context. Keep model secrets/server credential off device.
   Verify actual provider processing, retention, training use, deletion and security.
3. Add visible Report/Flag action on individual generated responses, for all response
   screens and history. Include stable conversation/message/response identifier, reason,
   safe submission confirmation and retry; use approved endpoint. Expose server response
   ID in model via P10; do not use only undifferentiated UI text or email-outside-app.
4. Enforce server-side AI input/output guardrails for prohibited content, child safety,
   harassment, harmful or misleading health/nutrition advice, eating disorders, unsafe
   exercise, medical diagnosis/treatment and emergency requests. Use safe general wellness
   scope, refusal/escalation behavior, no guaranteed results. Restrict AI for minors in
   accordance with approved audience. Apply rate limits, abuse controls, audit/feedback
   review and remediation. Keep AI disclaimer accurate and accessible before use; safety
   cannot rely on disclaimer alone.
5. Provide safe empty/error/off states; retain user questions on recoverable failures;
   no broken AI button when provider disabled. Document conversation deletion/retention
   and account-delete cascade. Add conversation deletion where needed for data control;
   do not make history permanently undeletable.
6. Test first-use consent, cancel, deny, revoke, account-switch/reinstall, provider disabled,
   prompt timeout, safe flagging of historical/new response, malformed server reply, reported
   output moderation, and dangerous categories with safe expected behavior.

If AI safety, provider terms or report endpoint cannot be verified, block AI release or disable
the feature for ALL production users via real product decision, remove misleading store
claims, and document resubmission needs. Never create reviewer-only behavior.
```

**Policy references:** Google AI-generated content; Apple 1.2 and 5.1.2(i); health/data and child safety policies.

### P5 — HealthKit, Health Connect, sync consent, accuracy and revocation

**Findings:** F09–F11, F17, F19, F35.  
**Files:** `core/steps.dart`, feature module; P7 owns manifest/plist native changes; P10 owns home/settings hooks; P2 owns lifecycle.

```text
Implement P5. Audit actual health plugin (health ^14.0.0), iOS HealthKit capability, Android
READ_STEPS and ACTIVITY_RECOGNITION, StepSource and HomeTab._load. Existing implementation
reads today's/yesterday's steps and sends source/date/steps to tracking/steps; no heart rate,
location, write-health, or background health permission observed in this source.

1. Add localized prior disclosure and separate explicit account-level permission for server
   sync. Explain exact read-only steps, date/source, why they are stored in the user's
   account/server, what is not collected, use, retention/deletion, and control. System
   permission is separate from app consent. Ask contextually from Connect, not force at
   launch. Keep rest of app working without steps, unavailable sensor or denied access.
2. Fix consent/state: iOS does not expose reliable read-authorization denial; steps_asked
   is only request history, not proof permission granted. Never claim false connected
   or upload fake zero for denied/no data. Define defensible states and clear UX for no
   readings/revocation. Check platform/plugin docs, avoid overclaiming zero vs unknown.
   Do not re-upload stale data under another user when signed out, switched, or disconnected.
3. Add account-level disconnect/stop-sync and clear instructions to manage OS permissions.
   Withdrawal prevents all future reads/uploads unless user explicitly reconnects; cancel/
   invalidate in-flight work. Account changes and deletion clear account-specific consent.
   Provide management/deletion of stored step data via approved API. Explain retention
   and ensure backend honors consent. Do not promise OS permission can be revoked
   programmatically when platform does not allow it.
4. Provide to P7 exact native changes: Health Connect privacy rationale Activity or handled
   intent that visibly renders the same policy as Play Console, accessible without login;
   support ACTION_SHOW_PERMISSIONS_RATIONALE on older supported Android and
   VIEW_PERMISSION_USAGE/HEALTH_PERMISSIONS on Android 14+. Alias must route to real
   rationale, not generic home. Maintain correct protection/exported flags.
   Confirm only necessary activity/READ_STEPS permissions. Remove unjustified health
   data types/background/history permissions; no HealthKit write claims. Verify purpose
   strings explicitly reflect using steps and app/server sync, with localized text if needed.
5. Validate date/time zone, dedup/idempotency, denied/missing readings, data provenance,
   zero and negative values, multiple devices and time boundaries. Confirm Health Connect
   install/availability path, no unsupported crashes, no fake steps, clear UI; avoid
   unnecessary long data access. Ensure health data not synced to iCloud, used for ads,
   data brokering/credit decisions, marketing or prohibited purposes. Review SDK/backend
   recipients; do not share device health data with unrelated AI or analytics.
6. Provide screen and API tests for permission grant/denial, partial/missing data, unavailable
   platform, health app absence, revocation, disconnect, account switch, offline/timeouts,
   account deletion, privacy link from system permission screen, data deletion request.
7. Supply store declaration details: Activity & Fitness; Nutrition & Weight Management
   for app's diet/weight features; Health Connect only reads Steps unless implementation
   changes; user-facing purpose and privacy explanation. Map data categories to P9.

Acceptance: permission denial does not break app; accurate optional steps; real privacy
rationale on Android; user can stop sync; no unauthorized health upload or cross-account
data; minimal correct permissions and backend purposes verified.
```

**Policy references:** Apple 5.1.1/5.1.3 and Google Health Content/Health Connect sensitive APIs/User Data; Android Health Connect integration docs.

### P6 — Subscriptions, digital payments and physical product shop

**Findings:** F08, F18, F28.  
**Files:** `screens/subscriptions.dart`, `shop.dart`, new billing module. P7 owns dependencies; P10 profile/menu/model hooks. Require P0 product decision.

```text
Implement P6 only after owner approves release monetization. Confirm current app has no
billing SDK/payment flow; subscription API returns plans and tier; a recorded snapshot
includes free and paid plan but UI says plans cannot be bought yet. Do not pretend an
existing paid subscription flow complies or automatically assume there is external checkout.

OPTION A — FREE-ONLY release, if owner approves:
- Remove unfinished paid plan offers/prices, upgrade prompts, paywall, purchase references,
  dead controls and premium-only gating from all production screens as appropriate. Ensure
  all advertised features actually work for intended free users; remove misleading API
  config/store metadata. Do not misrepresent or revoke already purchased entitlements;
  identify existing subscribers/previous release obligations before any change.
- If app is truly a catalog or free experience, no IAP required merely for displaying
  unrelated physical products. No reviewer-specific hiding. Ensure server and mobile
  release have consistent feature configuration; no unreviewed activation of paid features.

OPTION B — PAID DIGITAL release:
- Implement StoreKit via supported Flutter billing plugin on iOS and Google Play Billing
  on Android (unless a verified country-specific alternative billing/exception is
  deliberately supported and approved). Request dependency change from P7.
- Use configured cross-platform product mapping; validate product IDs and server entitlement
  mapping. Show native localized prices/periods, features, renewal info, trial terms and
  when charged, clear cancellation/management instructions, Privacy Policy and Terms/EULA
  links. No deceptive pricing or missing required consent.
- Real purchase flow: product unavailable, cancel, pending, failed, approved, interrupted,
  offline, refund/revocation, restore purchases on iOS, subscription expiry/grace/renewal,
  Play acknowledgement, restore/reconciliation/reinstall, upgrade/downgrade as applicable.
  Verify receipts/transactions on backend with official APIs, idempotently grant entitlements
  to matching account, consume/acknowledge as required. Never trust client isPremium
  or accept a locally fabricated receipt. Use server notifications and reconciliation.
- Store owner must configure paid agreements, tax/banking, subscription groups/products,
  localizations, review screenshots, pricing and submit relevant first IAP/subscription
  for review with app version; Google products active/test-ready and policies satisfied.
  Include reviewer test instructions. Never create live products or take payment in this task.
- Audit any previous web/third-party plan redemption, login access, legacy purchases, and
  external purchase links/offers against applicable store/market exceptions; do not use an
  external payment route to unlock digital features by default. Record region-specific choice.

SHOP:
- Determine actual products from real backend. Product screen currently displays price/
  availability/description only. If catalog-only, label clearly; don't promise shopping/
  checkout. If owner wants purchase of physical goods, use allowed physical-goods checkout
  (not store digital IAP) with accurate delivery, returns, privacy and payment information.
  If selling digital content, follow digital billing policy, not physical checkout exception.
- Review product claims and rights; no prohibited/restricted items or unsafe health claims.
  Ensure navigation, product list/empty state and external links work.

Acceptance: approved monetization path consistent app/backend/store listing; no unfinished
paywall or unusable upgrade actions; complete native billing and backend verification if paid;
physical catalog or shopping accurately described. Do not mark paid path complete without
real sandbox/review product configuration and later device tests.
```

**Policy references:** Apple 2.1, 3.1.1–3.1.3 and Google Payments/Subscriptions. Standard billing is preferred for this consumer fitness app unless a documented applicable exception exists.

### P7 — Android/iOS native configuration, SDK, permissions and release prerequisites

**Findings:** F10, F14, F15, F20–F24, F29, F35.  
**Files:** `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`, `firebase_options.dart` if needed. This is the only part editing native files/dependencies.

```text
Implement P7 source/config fixes. Read actual installed/available Flutter/AGP/Gradle/Kotlin/
Xcode/CocoaPods toolchain metadata and official compatibility docs; do not run builds,
download dependencies or change system SDKs without approval. Keep package/bundle fit.revon.app
and existing Firebase project mapping. Coordinate P5 health rationale native interface,
P2 login/push config and P6 billing dependency.

ANDROID:
- Review android/app/build.gradle.kts: compileSdk 37, minSdk 26, targetSdk delegated
  to Flutter. Google Play new mobile apps/updates require target API 36+ since Aug 31 2026;
  do not confuse compileSdk with targetSdk. Set/verify supported actual target using compatible
  toolchain and document later merged release manifest proof. Confirm edge-to-edge/
  permissions/back navigation behavior for target SDK, 64-bit/ABI compatibility and 16 KB
  native library/page alignment (verify final AAB later; source cannot prove it). Review
  AGP/Gradle/Kotlin/NDK/Java compatibility and official SDK availability.
- Release build presently falls back to debug key if key.properties missing. Make release
  fail clearly without owner-approved upload signing config; do not expose keys or
  passwords. Confirm Play App Signing, upload/release SHA-1/SHA-256 fingerprints added to
  correct Firebase project for Google login, backend Firebase token project matching,
  versionCode/versionName increment relative to console, no debug/test endpoints.
- Implement proper Health Connect rationale handler per P5; keep minimal supported
  permissions and package visibility. Justify ACTIVITY_RECOGNITION if required by real
  health implementation. Validate READ_STEPS, POST_NOTIFICATIONS, permission prompts and
  denial. For occasional profile-photo upload use system picker, avoid READ_MEDIA_IMAGES/
  READ_MEDIA_VIDEO broad permissions; check merged manifest once authorized. Check camera
  usage, no unnecessary background location/storage/all-files/query-all/exact alarms/
  accessibility/SMS/call-log. Check exported components/intent guards, backup, secure
  network policy, only justified permissions. Do not remove required SDK/launcher components.
- Firebase config client IDs exist; verify Android OAuth setup in production, app signature
  fingerprints, matching Google services file and server client ID. FCM notification icon
  resource valid; test runtime permissions later.
- Check Android App Bundle release settings, 64-bit native libraries, launcher icons,
  permissions declarations and current Play developer account requirements. No actual build.

IOS:
- Runner Info.plist currently lacks GIDClientID and CFBundleURLTypes; configure matching
  iOS OAuth client ID from legitimate project (or supported init clientId) and required
  reversed client ID URL scheme. Confirm URL callback/SceneDelegate compatibility.
  GoogleService-Info.plist exists but not referenced in PBX resources; include only where
  integrated SDK requires it, keeping Dart FirebaseOptions consistent. Verify target
  membership and proper resource handling. Never duplicate/mismatch Firebase projects.
- Verify Sign in with Apple entitlement and provider enabled in correct Developer/Firebase
  accounts. HealthKit entitlement and read-only Steps capability must match actual feature.
  Check NSHealthShareUsageDescription (clear server sync explanation where appropriate),
  NSHealthUpdateUsageDescription/Health plugin requirements without requesting unused write
  types, camera/photo library purpose strings; localize purpose messages where needed.
  Review all SDK permissions including transitive; no ATT prompt unless tracking actually
  qualifies under Apple policy; do not track/fingerprint without applicable permission.
- Verify iOS target deployment compatibility, real Xcode 26+ and iOS/iPadOS 26+ SDK
  submission requirement (since Apr 28 2026; deployment target is separate). iPhone/iPad
  DEVICE_FAMILY is 1,2, portrait lock and declared orientations must be tested and
  metadata/screenshots consistent. Check launch assets, Swift/SceneDelegate and native
  compatibility. Do not arbitrarily disable iPad to evade review.
- Runner.entitlements currently declares aps-environment development. Ensure actual
  distribution signing/provisioning results in production APNs entitlement; do not
  hardcode production into debug or alter signing credentials. Verify APNs key configured
  in Firebase, Apple Team, bundle ID and provisioning capabilities, remote-notification
  background mode justified for real push.
- Podfile platform iOS 15 commented; set explicit compatible minimum after reading
  SDK requirements. User previously reported Firebase/CoreOnly 12.19.3 CocoaPods spec
  resolution then HTTP2 CDN framing error. Diagnose CDN/network vs unsupported versions
  using current official release compatibility; prepare a non-destructive repair plan.
  Do not downgrade randomly, fabricate podspec or delete lock/cache indiscriminately.
- Audit ALL resolved native SDK dependencies and privacy manifests/signatures:
  Flutter framework, Firebase, GoogleSignIn, image picker, health, shared_preferences,
  link/share/video/cache/timezone and transitive dependencies. Uploaded source has no
  app-owned PrivacyInfo.xcprivacy; inspect SDK-provided manifests when available, add
  valid app-required reason API declarations and data-collection declarations only
  where accurate. Match actual usage/reason codes; verify required listed SDK manifests
  and signatures in final archive later. Do not copy fake blanket reason codes.
- Info.plist ITSAppUsesNonExemptEncryption=false needs validation based on actual
  cryptography/SDKs and distribution markets; don't change/claim exemption without
  verification. Provide any App Store Connect export compliance answer to P9.
- Verify iOS icon assets/1024px icon not alpha, orientations, bundle display name, version,
  minimum deployment and no developer placeholder assets.

BOTH:
- Check real release HTTPS endpoint, no debug mode or test secrets, no duplicate package IDs
  or unauthorized SDKs; resolve dependency compatibility/security advisories.
- Produce native permissions matrix, changes and P9 data/SDK evidence; final artifact
  checks remain pending until owner authorizes build and tests. Do not run a build now.
```

**Policy references:** Apple SDK minimum requirements, privacy manifests/required reason APIs/SDK signatures, 2.4, 2.5, 4.8, 5.1; Google target API, minimum permissions, 16 KB page sizes; official platform plugin documentation. If SDK/build demands change, record updated official requirements.

### P8 — Full-feature QA hardening, safe content, UI and security checks

**Findings:** F17, F19, F25–F30, F34.  
**Files:** nonshared screens and widget/helper files identified in P0. Report integration requests for app/root/home/profile/shared models.

```text
Implement P8: independently review all screens and actual API contract, not just the list
of previous issues. Preserve English/Spanish app design. Focus on real approval experience
and actual user safety. Do not run a build or live mutations.

- Account onboarding and home: document fail-safe startup if Firebase initialization fails,
  offline/lost network, invalid token, backend outage, first launch, empty data, large
  titles/avatars, keyboard, orientation, text scaling, light/dark behavior if supported.
  Submit main.dart/home/onboarding/profile changes to P10/P2. Review required profile
  fields, valid/invalid ranges, adult/teen eligibility and server validation.
- Workouts/exercises/videos: validate media URLs, unsupported video format, error/retry
  states, rights to photos/videos and third-party playback; safe exercise guidance and
  cautions; no false calories or misleading measurements. Workout timing, completion/
  cancellation, history and favorite persistence; empty and malformed API responses.
- Diet, metrics and nutrition: no unsupported medical claims or harmful recommendations;
  reliable wellness/nutrition disclaimer that does not vanish if API metadata is missing;
  validate numeric units/ranges and data provenance, no unsafe guidance to minors,
  no guarantees or diagnosis. Review water, weight and step history; handle zero/null
  targets, extreme values, dates, invalid server JSON, and accurate labels/units.
- Schedule and reminders: create/edit/delete, timezones, cancellation, DST/local dates,
  completed states, coach-assigned vs user-owned plans, notification permission denial,
  server scheduler availability. No misleading local-notification claim if server push
  is actual implementation. Notification history must be consistent and private.
- Blogs, search, shop, assigned content, bookmarks and other lists: meaningful
  production content; handle no results and errors, links and media; no lorem ipsum,
  placeholder demo brands, fake features, dead buttons or inaccessible pages; don't
  remove legitimate functionality just to get past review. Verify legal/support link
  access and account-independent content where appropriate (coordinate P1).
- Inspect `core/api.dart`, shared models/casts, cached images, transient auth and all
  async flows for malformed payloads/date/numbers, loading timeouts, race conditions,
  cancellation, mounted checks and consistent errors. Ensure bearer authentication
  only sent to validated HTTPS service routes, no insecure production API override,
  no leaking auth tokens or private data in logs/URL params, no sensitive file/cache
  persistence across accounts. Inspect actual backend if available for auth/ACL,
  authorization on IDs, rate limiting, file validation, storage access, abuse prevention,
  input sanitization, consistent deletion and secure data at rest. Mark absent backend
  evidence BLOCKED; neither HTTPS nor Firebase alone establishes security.
- UI: verify small phone/large Android, iPhone and iPad; status/nav insets, scroll,
  keyboard, back navigation, tablet orientation/multitasking if supported, accessible
  contrast/text scaling, labels/semantics, tap targets and localized strings. Fix
  deterministic code issues, provide real-device matrix for later QA. Check
  settings/profile/root shared screens through P10.
- Confirm no monetization/ads/third-party links/content or hidden capabilities outside
  documented scope. Assess App Store minimum functionality (4.2), spam/template
  similarity and Google functionality policy: app contains genuine native tracking,
  schedule, workout/diet and AI/community features, but actual production content and
  meaningful distinction from purchased template require owner evidence.
- Add deterministic regression tests with sanitized fixtures; do not claim tests run.
  Audit existing tests for missing flows, mocks falsely accepting requests, real user
  data in recorded fixtures; provide safe fixture cleanup requests to P10.
- Produce checklist for every screen and affected policy with pass/source-only/pending
  status and real-device acceptance steps. Do not over-promise runtime correctness.

Acceptance: no known deterministic crash/dead action, complete meaningful features,
safe wellness content, clean error/denial paths and cross-device QA plan. Mark anything
dependent on live backend, actual content quality or distribution binary unverified.
```

### P9 — Accurate Data Safety, App Privacy, health declarations, store review package

**Findings:** F01, F08, F15, F17–F24, F28–F35.  
**Ownership:** docs only; must reconcile with final merged code, SDKs and actual backend. See sections 3–4 for draft form map.

```text
Implement P9 documentation only. Read all code, resolved dependencies/native merged manifest
when available, P0-P8 reports, and actual backend/provider policy/config if authorized.
Prepare store-declarations.md and data-inventory.md based on section 3; explicitly separate
provisional answers from verified final answers. Never fill a form using guesses, blindly
choose No, or hide collection just because an SDK processes it.

1. For every data category identify source, off-device transfer, destination, link to account,
   required/optional collection, purpose, retention, security, sharing/processor exception,
   deletion, tracking (Apple definition), and proof. Include Firebase Auth/Core/Messaging,
   Firebase Installations and Google Sign-In, SDK data, first-party API, image/media, health,
   workout/diet history, AI/conversations, push registrations, public community and account
   deletion; verify actual backend logs/diagnostics and other processors.
2. Google Play: draft App content forms: Privacy Policy URL; Data Safety including Device or
   other IDs and health/fitness; deletion URL; Health Apps declaration (Activity & Fitness,
   Nutrition & Weight Management if retained); Health Connect read Steps + purpose,
   data-use/management/permissions; Ads; App access; target audience; IARC; sensitive
   permissions only as actual manifest requires; category; any applicable government,
   financial, child safety/social or other special declarations. No GPS/contacts/SMS etc
   merely because permissions are a common checklist item.
3. Apple: prepare App Privacy answers per data type, purposes/linked/tracking; privacy URL;
   support URL; age rating including health/wellness/UGC/AI/controllable content; actual
   device family screenshots; review contact/credentials/notes; privacy manifest and
   SDK reasons as P7 verifies; export compliance; HealthKit description and use;
   subscription products if relevant; Sign in with Apple and deletion; distribution/
   content rights, trader/region obligations if applicable.
4. Prepare reviewer walkthrough: working pre-verified demo account with full intended
   access, no OTP/MFA/paywall obstacles, example location-neutral test data, how to reach
   deletion, terms, UGC report/block, AI report/consent, health Connect (allow/deny and
   explanation if simulator has no steps), physical catalog/payments if applicable.
   Do not commit real credentials; give private owner checklist for entry in console.
   Keep live reviewer backend available all review period.
5. Validate listing: actual name/logo/version/feature scope, fitness category, accurate
   screenshots for supported devices and locales, no false subscription/payment claims,
   no medical/health guarantees, no copied text/images/screenshots, no competitor
   trademarks. Confirm app owner/content provider account, CodeCanyon license and asset
   rights, distinct features and original content; keep evidence for reviewer requests.
6. Determine if personal Google developer account is subject to closed test (new personal
   accounts created after Nov 13, 2023: check currently required 12 testers/14 days and
   production access). Verify developer identity/contact, terms/tax/bank if paid, signed
   app ownership, developer verification and current store requirements.
7. Require per-field evidence or mark VERIFY/BLOCKED; revise after P10 final merge and final
   binary/SDK inspection. Do not submit forms, create products, publish listings or upload.
```

### P10 — Integration, regression verification and release gate (run last)

```text
Integrate P0-P9 work carefully. Check current git status and review branch diffs; merge
nonconflicting tasks one by one, resolve shared modules explicitly. Review all changes
against actual requirement IDs F01-F35 and official linked policies. Preserve unrelated
changes. Coordinate backend integration separately on the real backend and do not deploy.

- Wire shared models and agreed paths/contracts, app/root lifecycle/consent gates,
  home health Connect, onboarding and age validation, settings legal/support/account
  deletion/blocked users/health disconnect, profile subscription route/shop decisions,
  shell/navigation, AI entrypoints, feature visibility, localization EN and ES, sanitized
  fixtures and integration tests. Ensure all alternate routes enforce the same behavior.
- Integrate P7 native dependency/manifest/plist requirements and actual platform compatibility.
  Do not modify Firebase project ID, signing identity, store product IDs arbitrarily.
- Run a new whole-source audit for all F-IDs and anything introduced by fixes. Search all
  SDKs, endpoints, permission requests, package/bundle, AI/health/content/upload/payment
  paths, hardcoded secrets, debug flags, policy/terms/support links and all store form
  mappings. Confirm no bypass, no disconnected feature, no fake success, no reviewer-only
  condition. If backend missing, do not declare the corresponding feature compliant.
- Produce release-readiness report with each finding status, evidence/proposed tests,
  backend/console blockers and residual reviewer risks. Update P9 draft DATA SAFETY and
  APP PRIVACY from final merged code and SDK/backend facts.
- Phase A: no-build static validation only; authorize any dependency install, static
  analyzer or tests that compile before executing. Do NOT make app release builds in
  this task. Return clear NO-GO if critical unknowns remain. Ensure test code is meaningful.
- Phase B: separately after owner's explicit approval, execute flutter analyze/test,
  native dependency resolution, real-device/test-track QA and release build inspection.
  Use section 5 gate; do not upload or publish unless separately authorized. Inspect
  actual release merged permissions/target SDK, ABI/16 KB, iOS privacy report/
  manifests/signature/capabilities, production auth/notifications, final metadata.
  If failure, fix source and re-test; never just bypass a failing policy requirement.
- Produce private reviewer credentials instructions, no secrets in repo; final console
  sign-off by owner required. State what was tested and what wasn't; distinguish
  source-complete from verified on device from submitted/approved.

Acceptance: every applicable F-ID resolved or explicitly justified N/A with evidence,
all critical backend/product/console dependencies verified, regression and device tests
pass after authorized execution, and release forms exactly match final artifact.
No build or upload in this current implementation phase.
```

---

## 3. Store privacy declarations — provisional code-to-form mapping

**Important:** This is a working worksheet, not final console answers. Use current field names in each console and actual final declared SDK/backend processing. A collection is generally off-device transmission under store definitions; OS permission or local-only data alone does not automatically mean collected. Google “shared” has specific transfer exceptions (e.g., a qualifying service provider); Apple “linked” and “tracking” have separate definitions. Do not answer either based solely on a library name. Explicitly include account data, installation identifiers and health/fitness when collected. Mark optional only where a real user choice prevents collection; do not claim temporary/ephemeral processing for data that is retained.

| Data actually used / possible data | Source / destination evidence | Google Data Safety candidate | Apple App Privacy candidate | Purpose / required vs optional / proof |
|---|---|---|---|---|
| Name | Email signup, Google/Apple auth, Laravel auth/session, edit profile; community authors | Personal info: Name | Contact Info: Name | Account management/app functionality; required as implemented where name mandatory; public within community if displayed. |
| Email | Firebase Auth/provider and backend AppUser | Personal info: Email address | Contact Info: Email Address | Account management, authentication, password reset/communication if used; verify relay email handling. |
| Firebase UID / internal account ID | Firebase ID token and backend user ID | Personal info: User IDs | Identifiers: User ID | Authentication, account management, secure authorization; linked. Do not disclose password itself unless actually collected by qualifying service flow per SDK/form definitions. |
| DOB / age, gender, profile goals | Mandatory onboarding POST profile/onboarding and profile update | Personal info: Other info; health/fitness where appropriate | Other Data Types / Sensitive Info only where applicable to actual definition; Health/Fitness as applicable | Personalization; presently required for onboarding; minimize unnecessary fields, verify precise form definitions, age gate. |
| Height, weight, target weight, weight history, dietary and wellness history | Profile, tracking/weight, diet/meal completion, metrics | Health and fitness: Health info and/or Fitness info | Health & Fitness: Health and/or Fitness | Personalized guidance/progress; required for selected profile flow, optional logs; linked; sensitive. |
| Steps from HealthKit/Health Connect, date and source | `tracking/steps` read-only server sync | Health and fitness: Fitness info (Health info as actual data fits) | Health & Fitness: Fitness | Activity progress; must be optional and disclosed; linked; no ad/tracking/restricted processing. |
| Workout/exercise completion, sets/reps, calories estimate, water, schedule/reminder data | tracking/workout/exercise/schedule/reminders endpoints | Fitness info / App activity / Other user-generated content as appropriate | Fitness / User Content / Other Data Types as applicable | Workout, schedules, activity and personalization; optional input unless feature requires it; no device calendar/contact access observed. |
| Profile photo | image_picker → POST profile/photo; network avatar | Photos and videos: Photos | User Content: Photos or Videos | Optional; app functionality/public profile/UGC; photo deletion/moderation; no need to declare video upload from playback alone. |
| Public posts/comments, usernames, report/block/bookmark interactions | community endpoints and recorded fixtures | App activity: Other user-generated content, App interactions; Personal info as applicable | User Content: Other User Content; Usage Data: Product Interaction if collected | UGC, moderation, community functionality; optional; public scope and sharing classification must be verified. |
| AI prompts/conversation messages and history | ai/conversations/{id}/messages, history stored on server | Messages: Other in-app messages / Other user-generated content as defined | User Content: Other User Content; Messages if definition applicable | Optional AI feature; linked if stored by account; backend/provider recipient, retention, training use and consent must be proven. Do not misclassify as peer messaging. |
| FCM token / Firebase installations ID or equivalent device/app instance identifiers | Firebase Messaging `getToken`, POST devices, token refresh; Firebase SDK | Device or other IDs | Identifiers: Device ID if collected under definition | Notifications/account association/app functionality; SDK collection may occur independent of permission choice. Verify auto-init behavior. Do not omit device IDs just because no advertising SDK. |
| Locale / timezone | session preferences + Laravel auth/session timezone | Other info/app activity per relevant definition | Other Data Types / Product Interaction where applicable | Localization/scheduling. Timezone is not necessarily GPS/precise location; do not declare location without evidence of actual collection. |
| Subscriptions/purchase status/transaction data | subscription endpoint; no billing now; future IAP receipts if paid | Financial info: Purchase history if collected; payment info only if actually collected | Purchases: Purchase History; Financial Info if collected | Entitlements/account management; paid path conditional. Native store handles payment credentials unless app/backend actually receives them. |
| Search queries | API search/q category queries | App activity: In-app search history if collected | Search History, if collected under definition | App functionality. Inspect storage/log retention, not merely request parameter existence. |
| Diagnostics, crash/performance data, service logs, IP and SDK telemetry | No direct Analytics/Crashlytics dependency; server/SDK/transitive processing unknown | App info and performance: Crash logs, Diagnostics, Other app performance data; additional fields as applicable | Diagnostics: Crash Data/Performance Data/Other Diagnostic Data | Only if actually collected; verify SDK docs/resolved versions, server and network observation; diagnostics often linked differently. |
| Financial transactions for physical goods | Catalog only at baseline | N/A or purchase history/payment info if implemented and collected | N/A or Purchases/Financial Info if collected | Do not declare checkout/payment methods not present. |
| Location, contacts, SMS, audio recordings, ad ID, extensive files, background location | Not observed in app code at baseline | N/A — verify actual SDK/backend/final permissions | N/A — verify actual SDK/backend | Do not add gratuitous permissions/data collection. If SDK collects additional categories, disclose accurately; IP may be treated differently depending on actual use. |

### 3.1 Google-specific form rules (before final submission)

- **Does app collect/share required types?** The source explicitly transmits account/profile/health/fitness/UGC/AI and device token data. Determine actual “collected” and “shared” flags for each type, including backend/provider/SDK usage. Do not answer blanket No, do not assume Firebase or AI provider is always exempt from sharing; verify contracts and actual transfer. Public content may be covered by specific user-directed transfer exceptions; evaluate policy rather than blanket assumptions.
- **Encrypted in transit?** Default API HTTPS seen. Confirm all production APIs, redirect/media endpoints and SDK/third-party data paths actually use modern encryption before answering Yes.
- **Deletion request:** Answer Yes only after complete real deletion workflow verified. Submit a working public URL and disclose retention exceptions if applicable. In-app deletion alone is insufficient for Play's outside-app path requirement.
- **Required/optional, purpose:** Health/AI features should be genuinely optional when corresponding consent is refused. Authenticate and manage accounts for required account data, app functionality for workouts/notifications/community and other real purposes. Advertising/marketing, analytics, personalization, fraud/security choices must match actual usage—do not tick every purpose.
- **Health Apps declaration**: At minimum the current feature set maps to Activity and Fitness, and Nutrition and Weight Management. Review actual questionnaire wording; no medical diagnosis/clinical service/medical device declaration unless functionality actually qualifies.
- **Health Connect**: Read Steps (only), explain daily activity progress and account/server sync, optional permissions, privacy link and withdrawal, deletion/retention. No write/background/history access unless real feature justifies it. Other wellness profile values are entered in the app, not read from Health Connect.
- **Photo/video permission**: Occasional profile photo should use system picker rather than broad read access. Check release merged manifest and complete restricted permission form only if actually required and approved.

### 3.2 Apple-specific form rules

- App Privacy must cover first-party and third-party app data including data collected by integrated SDKs. For the obvious account/profile/health/AI/community data, determine whether linked to identity (likely yes for account-stored data; verify). Do not choose not linked purely because backend stores an internal ID.
- Tracking is Apple's specific cross-company advertising/data-broker tracking definition, not all personalization or account-linked data. No tracking shown directly; verify actual SDK/backend behavior/third parties. ATT only if tracking occurs under Apple rules; no unnecessary prompt.
- Data collected for app functionality/account management, personalization, analytics or other categories should match real purposes. Verify any advertising or developer marketing uses. Distinct privacy manifests and required reason APIs must also match actual binary; App Privacy labels are not substitutes.
- Account deletion, HealthKit use, privacy URL, support URL and contact are functional obligations, not merely label questions.
- Final App Privacy answers must be reconciled with final server/provider and actual resolved SDK data practices.

---

## 4. Full store-console review checklist (owner action)

### 4.1 Google Play Console — app setup, policy and release

| Check | Proposed answer/action for Revon Fit AI | Evidence before marking done |
|---|---|---|
| Developer account / app identity | Verified real business or personal developer; app identifier `fit.revon.app`, publisher accurate | Ownership/license/company proof if requested; verified developer contact and required account verification |
| App access | Restricted login features; provide reviewer with real functional, pre-verified email/password or approved access and step-by-step instructions | Reviewer can reach all core features; no extra MFA/OTP/paywall; no expired account |
| Privacy policy | Real HTTPS Revon policy URL (README proposes /privacy) | Opens without login/geoblock; accurate accessible in app; not editable by public, not a placeholder; owner/legal review |
| Data Safety | Use final data inventory (section 3) | Reconcile SDK/all API/backend data, purposes, third-party sharing, security, deletion and IDs |
| Account deletion | Actual public request URL (README proposes /delete-account); in-app path Settings | Real request processed, associated data deleted, exceptions disclosed; URL identifies app/developer |
| Health Apps | Activity & Fitness + Nutrition & Weight Management based on features | If new features change questionnaire, revise; accurate medical/non-medical scope |
| Health Connect sensitive permissions | READ_STEPS read access; actual user-facing sync use, declaration and clear privacy rationale | Runtime permission/correct privacy rationale UI, deny/disconnect, permission review proof if requested |
| Permissions declaration | Only actual declared/used restricted/sensitive permissions | Inspect **merged release manifest** not just source; justify each and avoid broad media/file access |
| Ads | No direct ad SDK found; likely no ads if final app/backend confirm | No ad display/paid promotion/advertising SDK or other policy-relevant ads omitted; answer accordingly |
| Target audience and IARC | Truthful actual age groups; current UI allows 13+; UGC and AI interactions disclosed as appropriate | P0 age choice enforced; no deceptive adult-only or kids answers; complete IARC actual content |
| Category / tags | Health & Fitness, if actual primary purpose unchanged | Exact listing classification and functionality; conditional Social Child Safety if applicable |
| Child and family safety | Assess actual target age/market and social category; no inappropriate targeting | Age safeguards, moderation, child safety contact/standards if required; Families policy if aimed at children |
| Financial features / government apps / other App content questions | Not indicated by current fitness functionality; complete actual current questions truthfully | If payments include purchases, distinguish goods billing from financial services; no affiliations invented |
| AI-generated content | AI assistant enabled in recorded fixture; implement report action and content safeguards, complete declarations if prompted | Real flagging/reporting and guardrails; listing accurate |
| Payments/subscriptions | Free-only or correctly configured Play Billing digital products; physical goods exempt from digital billing rule | P0/P6 decision, active test products, sandbox/entitlement tests, correct renew/restore/manage paths |
| Store listing | App name, short/full description, original feature graphic/icon, actual screenshots, accurate Health & Fitness purpose | English/Spanish consistency; no keyword stuffing/misleading medical claims/royalty issues/dead features |
| Release metadata | VersionCode above any previous uploaded version; release notes; target API >=36 at review date; current account requirements | Signed production AAB, release certificate, inspect target SDK, native libraries, 64-bit and 16 KB support |
| Developer account testing | If qualifying personal account created after Nov 13 2023, check production access prerequisites (12 opted-in closed testers continuously 14 days per current guidance) | Console production eligibility confirmed; appropriate testing track, no fake testing |
| Pre-launch report | Resolve all actual crashes/ANRs/device/permission issues | After separate release build authorization, review report and attach QA evidence |
| Content/IP/spam | License and original experience/content, not a set of cloned listings | Owner evidence, licensed exercise photos/videos/fonts/assets/content and distinct app features |
| Submission | Complete required App content sections and current notices | No unresolved red flags; owner approves submission and final form values |

### 4.2 App Store Connect — app info, privacy, review and release

| Check | Proposed answer/action | Evidence before marking done |
|---|---|---|
| App ownership and identity | `fit.revon.app`, accurate legal entity, Health & Fitness category | Matching Developer account/content provider with template license and brand rights; no fabricated name/company |
| Privacy Policy URL + in-app access | Public Revon privacy URL; visible before relevant collection and accessible from app | Valid legal text/actual processing, support contact, opt-outs, deletion |
| App Privacy | Final data types/purposes/linked identity/tracking per section 3 | Actual SDK/server evidence + privacy report; no unsupported blanket No |
| Age rating | Complete questionnaire incl. UGC, AI, health/wellness, access controls, other actual content | P0 age range and real safeguards; updated questions since 2026; use result/appropriate age restriction |
| App Review contact | Real contact details, reviewer notes, demo login and instructions entered privately | Tested fresh installed app with reviewer credentials, backend/live access, no OTP or hidden features |
| Sign in with Apple | Visible and working if Google login offered; provider configured | Sign-in, relay emails/reauth, token revocation and deletion tested |
| Account deletion | Settings → Delete my account; delete entire account/data with correct retry | Product/backend/Firebase/provider proof |
| HealthKit | Read-only Steps; clear rationale/purpose, real opt-in and health policy compliance | Proper capabilities, privacy, no unsupported health use/tracking; optional use |
| Push Notifications | Optional, production APNs, privacy-safe payload | Firebase APNs configuration, entitlements, deny, account switch/logout verified |
| App completeness (2.1) | All advertised features functional; no subscriptions “coming soon” unfinished offers | Backend available; complete digital billing or free-only launch decision |
| IAP/subscriptions if paid | Paid agreement, tax/bank, correct products/groups, localized description/pricing, durations, terms/privacy, review screenshots, renewal/manage/restore and first IAP submission with app | Sandbox validated backend receipts/entitlements; owner configuration, products submitted appropriately |
| Metadata | Real app name, subtitle/description/keywords, support URL, marketing URL if used, copyright, version descriptions | Accurate English/Spanish as supported; no misleading claims, no copied assets |
| Screenshots/app previews | Real in-app UI/device sizes requested in current console; iPhone and iPad because target family 1,2 | Test supported sizes, no fake UI/screenshots, no visible private data |
| Build configuration | Xcode >=26 with iOS/iPadOS >=26 SDK (current upload requirement); compatible deployment minimum and version/build increment | Archive inspection + validation only once authorized; correct team/capabilities/signing |
| Privacy manifests/SDK signatures | Actual required reason API usage; listed SDK manifests/signatures | Xcode app privacy report and final archive inspection; no invalid manifest |
| Export compliance | Verify `ITSAppUsesNonExemptEncryption=false` reflects real SDK/crypto and markets | Owner validates official questionnaire/exemption, docs if required |
| Content rights & distribution | Rights to all videos/photos/fonts/templates, auth/content providers; declare third-party content truthfully | License/authorization, export/regional/trader/availability obligations when applicable |
| Minimum functionality / spam | Apple 4.2.6/4.3: actual content-provider submission and distinctive useful app | Genuine feature/content changes, original branding, rights; cannot guarantee reviewer similarity judgment |
| Final submission | Correct build/review details; all applicable agreements/notifications and issues cleared | Owner approves final forms and submission; no automated upload in audit |

---

## 5. Final acceptance tests and stop/go gates

### Gate A — Before generating any release build

- [ ] P0 decisions approved and actual feature set documented.
- [ ] All P0/critical **FIX** items resolved in merged code; all remaining issues tracked with concrete evidence needs.
- [ ] Backend required changes implemented/reviewed, not merely mocked; production deployment handled separately by owner.
- [ ] Privacy/terms/support/deletion content verified and consistent with real data processing.
- [ ] UGC terms, reporting (user/post/comment), blocking and moderation complete if community enabled.
- [ ] AI report/consent/safety and provider contract complete if AI enabled.
- [ ] Health read-only rationale, optional consent, account-safe disconnect and data deletion complete if enabled.
- [ ] Deletion workflow handles server/Firebase/provider and external request path.
- [ ] Approved monetization path complete; no unfinished purchase offers; catalog purpose honest.
- [ ] Native fixes and version/signing/SDK requirements prepared; no release debug signing fallback.
- [ ] No obvious new unsafe permission, false privacy claim, secret, unrelated changes or reviewer bypass.
- [ ] Code review complete; static analysis/unit/widget tests prepared. Execute analysis/test/dependency resolution only after explicit approval when they may compile/download.
- [ ] Draft store-form values ready; unknown fields marked VERIFY/BLOCKED.
- [ ] Owner approves proceeding to a separate build/test phase.

**Do not build first and fix known policy gaps afterward.** If required feature/backend decisions are unresolved, stop before build.

### Gate B — After authorized test execution and release artifact creation, before upload

| Flow | Test scenario | Pass condition |
|---|---|---|
| Install/startup | Fresh install, already signed-in, no internet, backend unavailable, invalid Firebase config | No crash/blank screen, clear recovery or retry |
| Auth | Email create/login/verify/reset, Google Android+iOS, Apple iOS, cancellation, invalid auth | Correct identity and clean errors; reviewer login real and pre-verified |
| Consent/legal | Signed-out access, new version terms, opt-in/out, localization, account switch | Accurate legal information; required terms enforced; optional consent truly optional |
| Profile/age | Bad data, age restrictions, DOB, edits, photo selection/denial/cancel, remove photo | Real validation, minimal access, truthful public-photo scope and no crash |
| Delete account | Email/Google/Apple, cancel, wrong password, backend failure, provider failure, retry, re-login | Correct reauth, no false success, all eligible data/credentials deleted, no silent recreation |
| Public deletion URL | Open from web without installed app | Real deletion request and clear retention/account verification |
| Community | Post, comment, report post/comment/user, block/unblock, bookmarks, own deletion, moderated content | Terms gate, all endpoints work, no unwanted content from blocked users, actionable moderation |
| AI | First-use consent, disable/deny, send question, timeout/retry, report response, unsafe requests | No unauthorized transfer; safe/accurate responses; flag handling and backend guardrails |
| Health | Android Health Connect unavailable/install/allow/deny/revoke; Android rationale link; iOS HealthKit read; no steps; disconnect/switch accounts | Steps only when permitted/available, truthful state, no cross-user uploads, privacy link works |
| Workouts | List/search/detail/video; complete exercise/workout, rest timer, favorites, history | Accurate functionality, licensed content, no crashes or false data |
| Diet/metrics | View real meal plans, log meals, weight/water/step charts, empty results/errors | Accurate safe content, units and disclaimer, no broken missing-data view |
| Schedule/reminders | Create/edit/delete, notification grant/deny, delivery while closed, time zone and account logout | Correct schedule/reminder behavior, optional access, no sensitive or prior-account notifications |
| Shop | Catalog view/search/details or real physical checkout if enabled | Accurate scope, no dead checkout, no misleading digital payment path |
| Digital purchases (if approved) | Native sandbox purchase/cancel/pending/error, restore, renewal, expiry/refund, reinstall | Real store product + backend validated entitlements, no missing purchase or restore |
| Device/UI | Small phones, Android modern OS/API 36+, iPhone and iPad, keyboard, back, rotation, text scaling, EN/ES | No clipping, unreadable labels, unhandled gestures, inaccessible required controls |
| Security | Cross-account resource IDs, disabled accounts, network errors, token refresh, private media/cache | Server ACLs enforced; no other-account access or sensitive leakage |
| Native release | Inspect Android merged manifest/target/16 KB libs/signing; inspect iOS archive SDK/entitlements/privacy manifests/signature | Correct production identity, minimal permissions, current required SDK support |
| Store reviewer | Fresh reviewer install, provided credentials, full walkthrough and backend live | Complete access and transparent real features; no review-only code |

- [ ] Verify actual **Android release** signing/Play App Signing, target SDK, native ABI and 16 KB support using appropriate tools. Confirm upload key fingerprint and actual Google Play signing fingerprint in Firebase.
- [ ] Verify actual **iOS archive** built with currently required SDK, signed distribution capabilities, privacy report/SDK manifests/reasons/signatures, app icon, bundle/version and export compliance.
- [ ] Validate resolved dependencies, no debug/test endpoint, no hardcoded secrets or private test data; review dependency security issues.
- [ ] Complete all actual applicable Play/iOS forms with final code/backend evidence, and check current console warnings.
- [ ] Live demo account and backend uptime tested, no published private credentials.
- [ ] Verify original content-provider submission, license and branding proof.
- [ ] Owner explicitly authorizes upload. Do not automatically publish.

### Gate C — Submission and release (separately authorized)

- [ ] Choose correct app version and release artifacts; submit accompanying first IAP/subscription if applicable.
- [ ] Ensure metadata/screenshots match the exact binary and production backend, across supported locales and devices.
- [ ] Attach concise factual review notes and reviewer credentials through console only, with support contact.
- [ ] Keep review backend/content moderation/notifications/product services available through review.
- [ ] Monitor both stores' policy warnings/review response; do not claim approval until actual status confirms it.

## 6. Suggested reviewer notes (draft; complete after fixes)

```text
Revon Fit AI is a health and fitness app with workout plans, nutrition guidance,
activity/weight tracking, schedules and reminders [plus community and AI features if retained].

Review access: [enter private working test-account details in App Review/App Access fields]
No additional verification is required for this test account [confirm].
Privacy policy: [verified URL]. Support: [verified contact/URL].

To review: sign in; open Home, Diet, Schedule and Profile.
For account deletion: Profile > Settings > Delete my account.
For health syncing: Home > Steps > Connect; the app reads steps only and explains optional
server sync [only say if verified]. Users can decline/disconnect and continue [confirm].
For community: open Community, accept community rules, use post/comment/user menu to report
or block [confirm exact navigation].
For AI: open the assistant, review first-use disclosure/consent and report a response
[confirm exact UI and data use].
Monetization: [accurate free-only model OR explain configured native subscription products,
restore and management; do not claim unsupported payment options].
Shop: [accurate catalog-only or physical goods purchase model].
```

Never include actual passwords in this repository/Markdown. Supply them securely via the store's dedicated reviewer fields.

---

## 7. Official policy and technical references

Policies verified/referenced for this audit; current on the review date to the extent accessible. Verify official pages and any account-specific console notices again before submission.

### Apple
- [App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) — 1.2 (UGC and generated content), 1.4 (physical harm/health), 1.5 (developer contact), 2.1 (completeness), 2.3 (metadata), 2.4–2.5 (hardware/software), 3.1 (purchases/subscriptions), 4.2/4.3 (minimum functionality/template/spam), 4.5.4 (notifications), 4.8 (login), 5.1 (privacy/health), 5.2 (IP).
- [Offering account deletion](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion/)
- [Sign in with Apple account deletion and token revocation](https://developer.apple.com/documentation/technotes/tn3194-handling-account-deletions-and-revoking-tokens-for-sign-in-with-apple)
- [App Privacy details/data definitions](https://developer.apple.com/app-store/app-privacy-details/)
- [Third-party SDK privacy/signature requirements](https://developer.apple.com/support/third-party-SDK-requirements/)
- [Privacy manifest files](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files)
- [Required reason APIs](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)
- [Upcoming requirements](https://developer.apple.com/support/upcoming-requirements/) — current SDK requirement Xcode 26+ and SDK 26+ since April 28, 2026.
- [Age rating questionnaire](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/)
- [Export compliance](https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance)
- [Submitting apps to the App Store](https://developer.apple.com/app-store/submitting/)

### Google Play / Android
- [Developer Program Policies](https://play.google.com/about/developer-content-policy/)
- [Prepare your app for review / App content](https://support.google.com/googleplay/android-developer/answer/9859455)
- [User Data](https://support.google.com/googleplay/android-developer/answer/10144311)
- [Prominent disclosure and consent best practices](https://support.google.com/googleplay/android-developer/answer/11150561)
- [Data Safety form](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Account deletion requirements](https://support.google.com/googleplay/android-developer/answer/13327111)
- [UGC policy](https://support.google.com/googleplay/android-developer/answer/9876937)
- [AI-generated content policy](https://support.google.com/googleplay/android-developer/answer/13985936)
- [Child Endangerment](https://support.google.com/googleplay/android-developer/answer/9878809) and [Child Safety Standards scope](https://support.google.com/googleplay/android-developer/answer/14747720) — conditional based on category and functionality.
- [Health Content and Services](https://support.google.com/googleplay/android-developer/answer/16679511)
- [Health Apps declaration](https://support.google.com/googleplay/android-developer/answer/14738291)
- [Permissions and APIs that access sensitive information, including Health Connect](https://support.google.com/googleplay/android-developer/answer/16558241)
- [Health Connect integration and privacy rationale](https://developer.android.com/health-and-fitness/health-connect/get-started)
- [Restricted permissions and minimum-scope alternatives](https://support.google.com/googleplay/android-developer/answer/16935362)
- [Payments](https://support.google.com/googleplay/android-developer/answer/9858738)
- [Functionality, Content and User Experience](https://support.google.com/googleplay/android-developer/answer/9898783)
- [Spam / repetitive content](https://support.google.com/googleplay/android-developer/answer/9899034)
- [Content Ratings](https://support.google.com/googleplay/android-developer/answer/9898843)
- [Target API requirements](https://support.google.com/googleplay/android-developer/answer/11926878) — API 36+ for new mobile apps/updates since Aug 31, 2026.
- [16 KB page-size compatibility](https://developer.android.com/guide/practices/page-sizes) — validate final artifact and current applicable timeline; do not infer from compileSdk.
- [New personal account testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Google Sign-In iOS plugin configuration](https://pub.dev/packages/google_sign_in_ios) — client ID/URL scheme requirements.

## 8. Final sign-off template

| Area | Owner | Source status | Backend verification | Device/artifact evidence | Console status |
|---|---|---|---|---|---|
| Privacy, consent, age | P1 | Pending | Pending | Pending | Pending |
| Auth, deletion, notifications | P2 | Pending | Pending | Pending | Pending |
| Community safety | P3 | Pending | Pending | Pending | Pending |
| AI safety and privacy | P4 | Pending | Pending | Pending | Pending |
| Health and permissions | P5 | Pending | Pending | Pending | Pending |
| Monetization/catalog | P6 | Pending | Pending | Pending | Pending |
| Native release/SDKs | P7 | Pending | Conditional | Pending | Pending |
| Features/UI/security | P8 | Pending | Pending | Pending | Pending |
| Store disclosures/metadata | P9 | Draft | Pending | Pending | Pending |
| Integration/final QA | P10 | Pending | Pending | Pending | Pending |

**Release decision:** GO only when all applicable requirements are verified and owner has approved submission. Any unresolved critical issue, missing backend enforcement, incomplete store declaration or unknown release artifact behavior must be marked **NO-GO** until addressed.

**Reminder:** The goal is compliant, functional software for all users, not merely to bypass a review. Completing this plan reduces preventable rejection risk; neither store guarantees acceptance.
