# P3 community compliance report

Date: 18 December 2026. Scope: P3 only. Source status is **NO-GO** pending P1, backend moderation, integration and runtime verification. The source review covered posts, comments, public author names/photos, bookmarks, sharing, report and block operations. No Laravel source or approved P1 consent service exists in this workspace.

| Finding | Status | Evidence and acceptance |
|---|---|---|
| F03 terms before UGC | **FIXED source gate; BLOCKED integration/server** | `lib/screens/community.dart:104,433` now checks both terms and community rules through `CommunityActions.ensureConsent` before post/comment submission. The adapter defaults to absent, so publication fails closed until P1 supplies a current, server-verified acceptance check. Laravel must independently reject stale/missing acceptance on post, comment, name and photo writes. |
| F04 reports | **FIXED source for existing content reports; BLOCKED user reports/backend** | Post/comment reports retain their recorded routes and send stable target IDs plus only a reason. A distinct Report User menu references the author ID and gives a support/legal route while no approved user-report operation exists. `CommunityActions.submitUserReport` is an integration point, not an assumed live endpoint. Reasons come from config; English/Spanish fallback uses the five values recorded in both fixtures and verified from public config on 18 December. Per-session duplicate submissions are suppressed, and failures permit retry. Server deduplication and moderation intake remain required. |
| F04 block and visibility | **FIXED source for immediate local suppression; BLOCKED server proof** | Successful `PUT users/{id}/block` locally hides the author in feed, bookmarks, comments and open detail, and refreshes server lists through session revision. Detail reads the server on open/refresh. Existing settings unblock remains available. Laravel must filter both directions, all routes and pagination, reject direct/stale access and enforce interaction restrictions. |
| F20 public profile content | **BLOCKED P10/backend** | Names and photos render in post/comment cards. P10 must gate profile upload/edit with P1 consent, add truthful public audience disclosure and ensure moderation. Backend must scan/quarantine objectionable names and images before publication, revoke unsafe media links and process reports against user identity/photo. |
| F17 teens | **BLOCKED owner/backend** | Current onboarding permits age 13+. Owner must choose audience and teen safety rules. Enforce age and content access on server; verify ratings and minors' safeguards. |
| F28 content rights | **BLOCKED owner** | Obtain rights and moderation policy for user-uploaded content, app assets and underlying product content. Confirm original provider submission separately. |

## Required backend and operations contract

Use the proposed P0 contract in `docs/compliance/contracts.md:111-113` as a negotiation draft. Preserve the current content-report and block routes. Confirm a real authenticated user-report route and response before connecting `submitUserReport`. Reports must derive reporter from the Firebase token, bind to a stable target, deduplicate atomically, hide reporter identity from the subject, rate limit abuse and put accepted reports into a staffed queue. Report and block actions must remain available when posting consent is absent. Name/photo writes and posts/comments need server-enforced current rules acceptance. Filter text and images before publication, quarantine uncertain material, and remove confirmed violations across feeds, details, comments, bookmarks, caches and clients. Ban repeat offenders and reject banned or unverified accounts on every write path. Define moderator lead and backup, severity triage targets, human escalation, appeal and false-positive support routes. Record audit outcomes and test cross-account authorization.

Owner must confirm Play category and actual peer messaging behavior. Current Dart AI screen is assistant-only and community UI has posts/comments with identified authors. If the app is classified as Social, Dating, anonymous or random chat, publish a Revon-specific child abuse prohibition and supply an in-app feedback path, confirmed CSAM handling/reporting process, applicable law compliance and a designated child-safety contact. All apps must prohibit child exploitation.

## Shared merge requests

- **P1/P10** Connect `CommunityActions.ensureConsent = (context, purpose) => ensureConsent(context, purpose)` only after `ensureConsent` proves the current version from the server and records accepted state. Purpose strings are `terms` and `community_rules`. P10 adds reviewed EN/ES ARB keys for all new text currently in `CommunityCopy`, and wires legal/support access to verified URLs/contact.
- **P10/backend** After the real user-report contract is approved and available, connect `CommunityActions.submitUserReport` to that route using `{reason}` and the author ID. Add any required request idempotency support in the shared API layer. Do not connect this adapter to an unconfirmed path.
- **P10** Gate `profile.dart` name/photo upload and edits on current rules, document that names/photos appear publicly, and reconcile blocked-users screen after unblock. Keep server block state authoritative.
- **P2/P10** Clear account-specific lists and media caches on sign-out/account switch. The P3 action cache resets when `Session.user` changes.

## Acceptance cases

1. Fresh account, declined consent, expired rules and config failure cannot post/comment. Valid current acceptance allows each write. Direct API attempts without current server acceptance fail. Repeat after a rules version update.
2. Post and comment report selections use recorded routes, chosen reason and content ID. Simulate config failure and verify fallback reasons. Cancel, duplicate taps, timeout, server rejection and retry. Verify one staffed queue record without reporter disclosure.
3. Report User appears on post and comment author menus. Without a confirmed backend route it explains unavailability and links to support. After integration, report name/photo/behavior, confirm receipt and error recovery.
4. With two accounts, block one author while its post detail and bookmark list are open. Confirm immediate local hiding, refreshed server filtering and direct API denial in both directions. Unblock in settings and verify reappearance only when server allows it.
5. Moderate an existing post/comment/name/photo from admin. Confirm removal across accounts, detail/bookmarks and cached media; test quarantine, ban, repeat offender, disabled/unverified account and appeal handling.
6. Exercise English and Spanish report, error, rules and support flows on small and large screens with assistive technology. Verify public support/legal contacts resolve.
7. Verify app category and teen policy against live Play Console and backend. Test any applicable child-safety escalation end to end.

## Verification and remaining limits

Before the final edits, installed Dart source analysis reported one deprecated-import info, which was corrected. A later source-only analysis request was rejected by automatic approval review because the workspace was out of credits, so final analysis has **not** passed. No test execution, dependency installation, app build, package/archive generation, backend deployment, live Firebase/store change, upload or submission was performed.

Policy references: [Apple 1.2 and 1.5](https://developer.apple.com/app-store/review/guidelines/), [Google UGC](https://support.google.com/googleplay/android-developer/answer/9876937), [Google Child Endangerment](https://support.google.com/googleplay/android-developer/answer/9878809), [Google Child Safety Standards scope](https://support.google.com/googleplay/android-developer/answer/14747720), [Google IP](https://support.google.com/googleplay/android-developer/answer/9888072).
