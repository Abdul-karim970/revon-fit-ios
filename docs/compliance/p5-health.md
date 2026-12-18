# P5 health integration report

## Source status

| Finding | Status | Evidence and acceptance |
|---|---|---|
| F09 | FIXED source gate, BLOCKED integration | `lib/core/steps.dart` now requires an account-scoped, versioned opt-in before a system permission request or sync. `lib/features/health/step_consent.dart` persists the grant. P10 must present the disclosure below before calling `grant(uid)`, then call `connect()` from the Home Connect action. Denial must leave Home and the rest of the app usable. |
| F10 | BLOCKED P7 | Both Android rationale intents currently target MainActivity and do not show the policy. P7 must route each to a dedicated, exported rationale Activity or intent handler with an accessible public privacy page. |
| F11 | FIXED source gate, BLOCKED lifecycle/backend | The device-global `steps_asked` is no longer used. iOS state means an account opt-in and completed HealthKit request, never proof of read authorization. `disconnect()` removes the local grant and request marker. `sync()` rechecks UID, session generation and consent before each upload. P2 must invalidate in-flight uploads on sign-out/account switch, and the backend must reject stale writes at commit. |
| F17/F19 | VERIFY P1/P8 | Audience, required personal data and health content claims require their owners' review. P5 requests only steps. |
| F35 | VERIFY P7 | Confirm merged Android manifest and Health Connect declarations against the read-only Steps use. |

## P10 screen integration request

At the Home Connect button, show localized EN/ES disclosure before system permission. Proposed English copy follows. "Revon reads step totals from Apple Health or Health Connect for today and yesterday. With your permission, we send the date, step count and source to your Revon account to show progress and history. We do not request heart rate, location or permission to write health data. You can stop future syncing in Settings. To remove access on your device, use Apple Health or Health Connect settings. To request deletion of already stored steps, use the account data controls [backend route and retention wording pending approval]." Translate and review the Spanish equivalent in P10 localization. Link the verified public privacy policy. Provide separate **Allow account sync** and **Not now** actions. Only the affirmative action calls `PhoneSteps.consent.grant(session.uid!)` and then `session.steps.connect()`. Do not present an iOS `connected` label as proof of HealthKit access. Provide a Settings **Disconnect step sync** control calling `session.steps.disconnect()`, plus truthful OS permission instructions and a separate server data deletion control once its API is approved. Remove the old `steps_asked` preference during migration or sign-out. The existing Home Connect action directly calls `connect()` and therefore cannot enable syncing until this hook is merged.

P2 should register a cleanup callback for departing UID, remove that account's local grant and request marker on logout/deletion as agreed with the owner, and expose a synchronous account generation guard at the network send boundary. P10 must update `test/support/FakeSteps` for disconnect behavior and wire the Settings control.

## P7 native request

Handle `androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE` on Android 13 and earlier and `android.intent.action.VIEW_PERMISSION_USAGE` with `android.intent.category.HEALTH_PERMISSIONS` on Android 14+. The protected alias must target an Activity that actually opens the same public policy/rationale shown in Play Console, including when signed out. Preserve `android.permission.START_VIEW_PERMISSION_USAGE` on the Android 14+ alias and verify exported flags. Review whether `ACTIVITY_RECOGNITION` is needed by the plugin for this Health Connect only implementation. Keep only `READ_STEPS` among Health Connect data permissions. Review iOS `NSHealthShareUsageDescription` to mention read-only steps and optional account sync, and remove misleading HealthKit write wording if the platform does not require that key. Test rationale launch directly for both intents and signed-out state.

## Backend contract and release blockers

The P0 proposal in `docs/compliance/contracts.md` is unapproved. Backend owner must approve account-scoped health consent with revision and enforce it when accepting the recorded `PUT tracking/steps` route. Reject stale writes after withdrawal or session change at commit. Approve an idempotent daily aggregate strategy for multiple devices and timezone changes. Approve a separate authenticated deletion route that removes stored step aggregates and derivatives without deleting unrelated water/weight records, plus a job status and retention contract. Client deletion action cannot be implemented safely until route/schema are approved. Confirm no step data goes to AI, ads, marketing, brokering, credit decisions or unrelated analytics. P9 should declare Activity & Fitness, the app's Nutrition & Weight Management features, and Health Connect Steps read access based on the final feature set.

## Acceptance plan

Test EN/ES disclosure and signed-out privacy link. Exercise Android Health Connect absent, install, allow, deny and revoke, plus iOS complete request with no readable samples. Verify no zero or negative upload, no stale-account upload after switch, disconnect or deletion, and no upload without a current grant. Test today/yesterday local dates around midnight and timezone changes, multiple devices, duplicate retries, offline/timeout and server rejection. Verify deletion of server step history and derivatives with a backend receipt, and both Android rationale intents on their OS versions. Run these tests and static analysis only in the separately authorized integration phase.

No app build, archive, upload, dependency installation, static analysis, Flutter tests, backend deployment, live account operation or console edit was performed in P5.
