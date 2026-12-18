# Revon Fit AI · P0 API contracts and implementation handoff

**Backend sign-off: BLOCKED.** The client, EN/ES fixtures and anonymous config read are available. Laravel routes, database, admin workflows, Firebase console and authoritative schemas are unavailable. The owner decisions in [baseline.md](baseline.md) govern each optional feature. Only the recorded catalog below describes previously observed operations. Everything under **Proposed contracts** requires backend review and version negotiation before clients use it.

## Recorded API catalog

Paths are relative to https://revon.fit/api/v1/. Both fixture files have the same 83 method/path keys. The table shows the recorded top-level data shape (first item for nonempty lists). It omits values, including profile and device data. An empty response/list cannot establish an element schema. Bodies, authorization, errors and retention cannot be inferred from a successful recording alone. Some catalog entries, e.g. PUT profile/goal and GET products/{id}, are recorded independently of the current screen's implementation.

The client sends Accept-Language and an available Firebase ID token as a bearer credential. core/api.dart:48–134 uses JSON, multipart POST for photo, success/data/message/meta and code/message/errors on failure. Lists use page and meta.pagination.last_page where paginated. It refreshes a token and replays once on token_expired. core/session.dart:67 sends name, locale and timezone when available. Anonymous access was verified only for GET config. See lib/screens and core/{session,push,steps}.dart for client call sites, and test/support/fixtures-{en,es}.json for nested response fields.

| Recorded method/path | Recorded data |
|---|---|
| `GET config` | object · app_name, logo_url, support_email, languages, currency, daily_steps_target, daily_water_target_ml, ai_enabled, about, terms, privacy, nutrition_disclaimer, options |
| `GET goals` | list of objects · id, name, description, image_url |
| `POST auth/session` | object · id, name, email, email_verified, photo_url, locale, timezone, can_post, onboarding_completed, profile, created_at |
| `POST auth/logout` | null |
| `GET profile` | object · id, name, email, email_verified, photo_url, locale, timezone, can_post, onboarding_completed, profile, created_at |
| `POST profile/onboarding` | object · id, name, email, email_verified, photo_url, locale, timezone, can_post, onboarding_completed, profile, created_at |
| `PUT profile` | object · id, name, email, email_verified, photo_url, locale, timezone, can_post, onboarding_completed, profile, created_at |
| `PUT profile/goal` | object · id, name, email, email_verified, photo_url, locale, timezone, can_post, onboarding_completed, profile, created_at |
| `PUT profile/measurements` | object · id, name, email, email_verified, photo_url, locale, timezone, can_post, onboarding_completed, profile, created_at |
| `POST profile/photo` | object · id, name, email, email_verified, photo_url, locale, timezone, can_post, onboarding_completed, profile, created_at |
| `DELETE profile/photo` | object · id, name, email, email_verified, photo_url, locale, timezone, can_post, onboarding_completed, profile, created_at |
| `GET home` | object · name, photo_url, unread_notifications, today, exercise_categories, equipment_categories, featured_workouts, assigned_workout, assigned_diet, scheduled_today, ai_enabled |
| `GET search` | object · exercises, workouts, diets |
| `GET exercise-categories` | list of objects · id, name, image_url |
| `GET equipment-categories` | list of objects · id, name, image_url |
| `GET exercises` | list of objects · id, name, description, instructions, image_url, video_url, category, equipment, difficulty, calories_estimate, default_sets, default_reps |
| `GET exercises/{id}` | object · id, name, description, instructions, image_url, video_url, category, equipment, difficulty, calories_estimate, default_sets, default_reps |
| `POST exercises/{id}/complete` | null |
| `GET history/exercises` | list of objects · id, exercise_id, name, sets, reps, weight_kg, duration_seconds, completed_on |
| `GET workouts` | list of objects · id, name, description, image_url, goal, difficulty, duration_minutes, days_per_week, is_featured, is_favorite, exercises_count |
| `GET workouts/assigned` | object · id, name, description, image_url, goal, difficulty, duration_minutes, days_per_week, is_featured, is_favorite, exercises_count, days |
| `GET workouts/{id}` | object · id, name, description, image_url, goal, difficulty, duration_minutes, days_per_week, is_featured, is_favorite, exercises_count, days |
| `POST workouts/{id}/complete` | object · id, workout_plan_id, name, day_number, duration_minutes, calories_burned, completed_on, exercises |
| `GET history/workouts` | list of objects · id, workout_plan_id, name, day_number, duration_minutes, calories_burned, completed_on, exercises |
| `GET diet-categories` | list of objects · id, name, image_url |
| `GET diets` | list of objects · id, name, description, image_url, category, is_featured, is_favorite, nutrition |
| `GET diets/assigned` | object · id, name, description, image_url, category, is_featured, is_favorite, nutrition, meals |
| `GET diets/{id}` | object · id, name, description, image_url, category, is_featured, is_favorite, nutrition, meals |
| `PUT meals/{id}/complete` | object · meal_id, date, completed |
| `DELETE meals/{id}/complete` | object · meal_id, date, completed |
| `PUT favorites/{type}/{id}` | object · is_favorite |
| `GET favorites` | object · workouts, diets |
| `DELETE favorites/{type}/{id}` | object · is_favorite |
| `PUT tracking/steps` | object · date, steps, steps_source, steps_target, water_ml, water_target_ml |
| `PUT tracking/water` | object · date, steps, steps_source, steps_target, water_ml, water_target_ml |
| `POST tracking/weight` | object · date, weight_kg |
| `GET tracking` | object · date, steps, steps_source, steps_target, water_ml, water_target_ml |
| `GET metrics` | object · from, to, weight, workouts, daily |
| `GET product-categories` | list of objects · id, name, image_url |
| `GET products` | list of objects · id, name, description, price, currency, is_available, image_url, category |
| `GET products/{id}` | object · id, name, description, price, currency, is_available, image_url, category |
| `GET posts` | empty list |
| `POST posts` | object · id, body, author, likes_count, comments_count, shares_count, is_liked, is_bookmarked, created_at |
| `GET posts/{post}` | object · id, body, author, likes_count, comments_count, shares_count, is_liked, is_bookmarked, created_at |
| `PUT posts/{post}/like` | object · id, body, author, likes_count, comments_count, shares_count, is_liked, is_bookmarked, created_at |
| `DELETE posts/{post}/like` | object · id, body, author, likes_count, comments_count, shares_count, is_liked, is_bookmarked, created_at |
| `PUT posts/{post}/bookmark` | object · id, body, author, likes_count, comments_count, shares_count, is_liked, is_bookmarked, created_at |
| `GET posts/bookmarks` | list of objects · id, body, author, likes_count, comments_count, shares_count, is_liked, is_bookmarked, created_at |
| `DELETE posts/{post}/bookmark` | object · id, body, author, likes_count, comments_count, shares_count, is_liked, is_bookmarked, created_at |
| `POST posts/{post}/share` | object · id, body, author, likes_count, comments_count, shares_count, is_liked, is_bookmarked, created_at |
| `POST posts/{post}/comments` | object · id, body, author, created_at |
| `GET posts/{post}/comments` | list of objects · id, body, author, created_at |
| `POST posts/{post}/report` | null |
| `POST comments/{comment}/report` | null |
| `DELETE comments/{comment}` | null |
| `DELETE posts/{post}` | null |
| `PUT users/{user}/block` | null |
| `GET blocked-users` | list of objects · id, name, photo_url |
| `DELETE users/{user}/block` | null |
| `POST schedule` | object · id, title, notes, date, time, remind_minutes_before, workout_plan_id, day_number, planned_by_coach, completed_at |
| `GET schedule` | list of objects · id, title, notes, date, time, remind_minutes_before, workout_plan_id, day_number, planned_by_coach, completed_at |
| `PUT schedule/{id}` | object · id, title, notes, date, time, remind_minutes_before, workout_plan_id, day_number, planned_by_coach, completed_at |
| `POST schedule/{id}/complete` | object · id, workout_plan_id, name, day_number, duration_minutes, calories_burned, completed_on, exercises |
| `DELETE schedule/{id}` | null |
| `POST reminders` | object · id, type, title, time, days, is_active |
| `GET reminders` | list of objects · id, type, title, time, days, is_active |
| `PUT reminders/{id}` | object · id, type, title, time, days, is_active |
| `DELETE reminders/{id}` | null |
| `GET blog-categories` | list of objects · id, name, image_url |
| `GET blogs` | list of objects · id, title, excerpt, image_url, category, published_at |
| `GET blogs/{id}` | object · id, title, excerpt, content, image_url, category, published_at |
| `GET subscription-plans` | list of objects · id, name, description, price, currency, duration_days, features, is_free |
| `GET subscription` | object · tier, status, plan, starts_at, ends_at |
| `POST devices` | null |
| `GET notifications` | list of objects · id, type, title, message, is_read, created_at |
| `PUT notifications/{id}/read` | null |
| `PUT notifications/read-all` | null |
| `GET ai` | object · enabled, assistant_name, welcome_message, messages_left_today |
| `POST ai/conversations` | object · id, title, updated_at |
| `POST ai/conversations/{id}/messages` | object · question, answer, messages_left_today |
| `GET ai/conversations/{id}/messages` | list of objects · id, role, content, created_at |
| `GET ai/conversations` | list of objects · id, title, updated_at |
| `DELETE profile` | null |

## Proposed contracts · for review only

Retain the v1 JSON envelope and existing clients' field types. Negotiate additions with explicit server capabilities and document minimum supported clients, migration and rollback before changing behavior of a recorded operation. Unknown capability, unavailable policy or stale optional permission prevents the affected operation. Required access to legal information, deletion, existing membership and unrelated features must remain available.

**Common wire rules.** All routes below are proposed relative to /api/v1 unless explicitly called a website route. Public routes have no account data. Other app requests use a server-verified Firebase ID token (signature, issuer, project audience, validity, revocation/disabled status). Derive subject from token. Scope every lookup, nested object, media link and retry to that subject or an authorized role. Use separate scoped admin credentials and audit staff access. No private content or tokens in logs or analytics. Preserve existing localized success/message fields. Success 200/201 or 202 for pending jobs, including data. Failure envelope: success=false, code, localized message, optional errors keyed by field. Define 401 unauthenticated/token_expired, 403 forbidden/feature_disabled/consent_required, 404 not_found for inaccessible objects, 409 version_conflict/idempotency_conflict, 422 validation_failed, 429 rate_limited with Retry-After and 503 temporarily_unavailable. A timeout leaves completion unknown.

Use a client-generated Idempotency-Key for creation, reports, external forwarding and asynchronous mutations. Persist request digest, subject, operation and outcome atomically, replay identical requests and reject changed payload on key reuse. PUT/DELETE target a desired state and can be repeated safely. Use an expected revision for competing consent updates; revocation wins over stale retries. Singletons, commands and job status are unpaginated. For proposed collection reads use page >= 1, per_page 1–50, stable timestamp/ID ordering, meta.pagination with current_page and last_page. Keep existing list envelopes compatible.

| Operation and access | Proposed fields, response and enforcement | Acceptance / owner |
|---|---|---|
| **GET legal/current** public, EN/ES | Return documents [{kind,version,locale,url,effective_at}], support_url or email, deletion_url, approved audience/region rules and supported capabilities. Kinds include privacy notice, terms, community rules and purpose-specific disclosures. Serve immutable reviewed versions with HTTPS URLs. Fail unavailable for missing required copy; signed-out app offers vetted static legal links. | P1/admin: fresh install, offline fallback, language switch and stale version. Privacy notice access does not require accepting optional processing. |
| **GET me/consents**, **PUT me/consents/{purpose}** authenticated | Purpose enum terms, community_rules, health_sync, third_party_ai, optional marketing_push. Return {purpose,version,state,revision,updated_at} per record. PUT {version,locale,state,expected_revision} with accepted/declined/withdrawn as applicable. Server timestamps audit record per UID, version, purpose and disclosure; validate active version, recipient/scope and permitted transitions. Missing record means ungranted. Required terms may gate only applicable use. | P1 owns service; P2 binds/reset by account. Re-prompt for material changes. Reject concurrent stale grants. Demonstrate withdrawal, fresh sign-in and two independently optional purposes. |
| **POST account/deletions** authenticated, recent reauth; **GET account/deletions/{id}** restricted status | Create {provider,apple_authorization_code?} after fresh provider reauth, server verifies auth_time/provider. Never accept a password. Return 202 {id,state,submitted_at,status_receipt}; status yields {id,state,updated_at,next_action?}. Short-lived revocable receipt authorizes only that job status after sign-out. Return existing pending job on retry. Use non-enumerable IDs, throttle, no-store. | P2/backend owns deletion job. Prevent new auth/session upsert for identity while deletion is pending. Migrate recorded DELETE profile to same orchestration, including explicit handling for older clients that otherwise treat acceptance as completion. |
| **POST /delete-account/requests** public website proposal outside API | Input account contact, locale, anti-abuse and CSRF proof. Generic 202 irrespective of account existence. Verify ownership via expiring single-use challenge before initiating the same job; require fresh provider authorization where needed. Web page explains retention, contact and status. | Web/backend: exercise without app installed on test account; no destructive action on anonymous submission. |
| **POST users/{id}/report** authenticated; extend recorded **POST posts/{post}/report** and **POST comments/{comment}/report** | Accept existing reason compatibly; proposed category enum and optional bounded detail (e.g. 500 chars). Server derives reporter, subject and context. Return {report_id,status,created_at}; same logical report deduplicated. Never return reporter identity to target. Enforce current community rules on post, comment, public profile name/photo writes; allow safety reports and blocks without requiring new terms. | P3/P1/backend: reject unauthorized writes, handle duplicate reports, test old clients and version change. |
| Recorded **PUT/DELETE users/{user}/block**, **GET blocked-users** · strengthen server behavior | Empty body for desired blocked/unblocked state. For existing response keep null data; list only current viewer's blocked users. Reject self-block. Enforce visibility on feed, details, replies, bookmarks, search and interactions. Filter before pagination; then reset/invalidate client lists. | P3: verify two accounts, stale links and unblock. |
| **GET admin/moderation/reports**, **PATCH admin/moderation/reports/{id}** staff only | Paginated queue filtered by status, category and severity; fields id,target_type,target_id,status,assigned_to,created_at. PATCH {expected_revision,status,action,reason} → {id,status,revision,updated_at}. Restrict transitions and assignments, idempotent audited actions and escalation. Scan/filter text and images on publish; quarantine pending reviews. | P3/admin: named owner, published rules/contact, triage deadlines by severity, escalation for imminent harm and child safety, resolution and appeal process. Test receipt through removal/ban and visibility. |
| Recorded **GET ai**, **POST ai/conversations/{id}/messages**, **GET ai/conversations/{id}/messages** · gated extensions | GET ai adds named provider/subprocessors, allowed fields, purposes, retention/training notice, policy version and report capability. Message accepts message + optional exercise_id; validate nonempty length and authorized exercise/context. Require enabled service and current third_party_ai grant before any forwarding. Disallow device health, identifiers, metrics and profile enrichment by default. Validate both input/output, apply age/fitness safety controls and rate limits. Retain stable, account-scoped assistant IDs for old/new messages, including after retry. | P4/backend: prove actual outbound field allowlist with sanitized evidence, disable/deny/revoke before provider call, no duplicate generation on timeout. If legacy IDs cannot be resolved, backend owner must provide migration before enabling. |
| **POST ai/conversations/{id}/messages/{message_id}/reports**, **DELETE ai/conversations/{id}** authenticated | Report {category,detail?} → {report_id,status}; reference existing owned assistant message, no transcript re-upload, same limits/deduplication as UGC. Staff-only review intake. DELETE → {job_id,state}; purge conversation/messages, approved downstream copies and index/cache, define justified restricted safety-record retention. | P4: test old/new answers, wrong conversation, duplicate, provider deletion failure and recovery. |
| Recorded **PUT tracking/steps** · extension; **DELETE me/health/steps** authenticated | Accept {date,steps,source,consent_revision}; validate real local date, approved timezone/window, nonnegative integer, supported source (apple_health/health_connect), active health_sync grant. Do not trust caller UID. Upsert daily aggregate, disallow stale revisions, prevent duplicate counts across sources; approve deterministic source precedence. DELETE → 202 {job_id,state}; purge derived aggregates/cache, disclose any justified retention. | P5: stop collection/queued uploads on withdrawal or session change, require fresh grant to resume. Reject stale in-flight writes at commit. Disconnect and erase history are distinct choices. Preserve unrelated weight/water rows. |
| **GET me/data-jobs/{id}** authenticated | Return {id,kind,state,updated_at,next_action?} only for own health/AI purge job. Pending/running/complete/retry_required; completion requires downstream confirmations. No private content. | P4/P5/backend: retry same job without recreating deleted data; confirm retention/backup expiry separately. |
| **POST billing/transactions**, recorded **GET subscription** · paid branch only | Verified UID posts {store,product_id,purchase_token_or_signed_transaction}; verify server-to-store authenticity, app ID, environment, account binding, product allowlist, expiry and revocations. Never trust client price/tier. Uniquely bind store transaction to entitled account. Return {entitlement_id,status,product_id,valid_until,verified_at}; retain existing membership fields on GET. Restore routes through same verification. Pending result grants no new access. | P6/store owner: supply real products, storefront prices, migration mapping, sandbox purchase/pending/restore/renew/cancel/refund and account-switch evidence. |
| **POST billing/events/apple**, **POST billing/events/google** server-to-server, paid branch | Validate Apple signed payload or authenticated Google Pub/Sub delivery and configured project/topic. Verify state with store; persist event ID and authoritative transaction version. Ack verified durable intake, retry transient failures, ignore duplicate/older state. Restrict credentials to backend. | P6/backend: replay and reorder events in sandbox; cancellations retain paid-through rights, revocations and refunds follow verified store status. |

**Deletion and retention lifecycle.** Backend owner must inventory profile/photo/media, metrics and device steps, assignments/history, reminders/schedules, push tokens, UGC, AI data, consent logs, purchases and downstream processors. On acceptance atomically record the request, suspend writes and detach devices; revoke sessions. Capture any Apple authorization material securely before removing credentials, exchange/revoke with Apple and retry failures securely. Revoke applicable provider grants and delete the Firebase identity, purge or anonymize related data under a documented exception schedule, invalidate media/cache links and reconcile processor confirmations. Track individual steps durably across failures. A limited status receipt must remain usable if Firebase is already gone. Close only after defined work succeeds. The owner must specify active, log, dispute and backup retention windows, expiry and restore-time suppression of erased records; indefinite tombstones require justification. Tell users how to manage any ongoing store subscription separately. Never infer backend or provider deletion from client sign-out.

**Legacy and rollout gate.** Preserve existing membership reads and legacy grants under both billing branches, including manual assignments. Reconcile old purchases before changing offers, test reinstall and restore. For a free-only branch suppress acquisition consistently for all users and metadata; no external digital checkout or forced downgrade. For age changes decide handling of existing accounts, deletion and entitlement access before rollout. Keep core features usable when users decline health/AI/marketing. Any feature approved as disabled must be disabled across entry points and backend, including older clients. No reviewer-specific flags.

## Parallel handoff after decisions

The following are proposed typed boundaries, not symbols already shipped. Define feature-owned types inside the named part and hand P10 exact imports/call sites and EN/ES ARB entries. Keep existing representations usable by older fixtures. No shared-file edits in feature branches.

| Part · owned implementation | Interface and integration request | Reserved localization prefix · example (EN / ES) |
|---|---|---|
| P1 · new lib/features/compliance/ | LegalService.current(locale), ConsentService.read(purpose), setDecision(purpose,version,state,expectedRevision) returning typed ConsentRecord; LegalLinks widget and ensureConsent(context,purpose) → Future<bool>. P10 mounts signed-out links, onboarding and settings; P2 calls before collection. | legal, consent, ageGate · consentDecline: Decline / Rechazar |
| P2 · core/auth.dart, session.dart, push.dart and screens/auth.dart | Expose authenticated account scope with UID and generation, invalidate synchronously on logout/rejection/deletion/switch. Register cleanup callbacks for health, AI and cached data. Provide deletion state/retry and session-bound push token handling. P10 supplies settings entry and cleanup registration. | accountDeletion, pushPrivacy · accountDeletionPending: Deletion requested / Eliminación solicitada |
| P3 · screens/community.dart and features/community/ | CommunityActions.report(target,category,detail?), setBlocked(userId,blocked); await P1 gate on publish, refresh affected views after block. P10 wires settings blocked-users list and profile moderation gate. | communitySafety · communitySafetyReportUser: Report user / Denunciar usuario |
| P4 · screens/chat.dart and features/ai/ | AiSafety.report(conversationId,messageId,category); await P1 consent before sending, bind outstanding calls to scope. Request P10 add nullable id to ChatMessage in core/models.dart; require real ID for reporting. Coordinate consistent entry-point flags with P8 and P10. | aiPrivacy, aiReport · aiReportResponse: Report response / Denunciar respuesta |
| P5 · core/steps.dart and features/health/ | Extend StepSource with disconnect and eraseSyncedSteps; bind state/connect/sync to P2 account generation and current P1 grant. P10 wires home, settings and fake implementation. P7 owns manifest/plist rationale handling. | healthSync · healthSyncDisconnect: Disconnect step sync / Desconectar la sincronización de pasos |
| P6 · screens/subscriptions.dart, shop.dart and features/billing/ | Entitlements.current(), restore() for paid branch; separate catalog classification and display from digital offers. P10 integrates profile membership; submit exact chosen billing plugin/version and platform setup to P7 only after branch approval. | billing, shopScope · billingRestore: Restore purchases / Restaurar compras |
| P7 · android/, ios/, pubspec manifests, firebase_options.dart if needed | Owns dependency/platform merge, callback schemes, rationale intent routing, signed release configuration and privacy manifest audit. Supply P10 initial-route and startup-error requirements. | platformSetup · platformSetupUnavailable: Service unavailable / Servicio no disponible |
| P8 · plan-listed content screens, widgets/, core/api.dart | Validate response shapes, localized recoverable errors and no sensitive caches; preserve existing pagination/error envelopes. Coordinate idempotency headers and optional fields with backend/P10. | contentSafety · contentSafetyRetry: Try again / Reintentar |
| P9 · store-declarations.md and data-inventory.md | Read-only evidence reconciliation after owner approval and after merge. Keep credentials in private console fields. | Store copy in EN/ES; no client keys. |
| P10 · shared integration last | Owns app.dart, main.dart, config.dart, core/models.dart, screens/settings, profile, onboarding, home and shell, l10n/, existing test/support/ and cross-feature tests. Apply agreed imports, dependency injection, flags, keys and fixture migrations together. | Merge both ARBs and review placeholders before generation. |

Each P1–P8 owner supplies isolated test/compliance/pX_* cases or a test plan for their rows, proposed request/error fixtures and a shared-file patch request. Backend integration owner must approve route names, schemas, migrations, RBAC, old-client compatibility and operational ownership before implementation is treated as available. Release owner signs the decision matrix and supplies staging, sanitized data, provider/store configuration and moderation coverage. No backend implementation, feature activation or acceptance-test execution occurred in P0.
