# P6 · Fully Free-Only Release — 18 December 2026

**Decision:** Android and iOS release with every intended app feature available without a paid subscription. No Apple In-App Purchase, Google Play Billing, external digital purchase route, reviewer-specific behavior, dormant paid feature, or remotely activated paid mode is authorized. This is the approved release model, not a temporary reviewer configuration.

**Source result:** The profile's subscription entry, the entire paid-plan screen, the subscription plan model, its EN/ES copy, and its screen fixture route and paid-plan responses were removed. No remaining app code calls `GET subscription-plans` or `GET subscription`, checks a premium tier, offers an upgrade, or implements billing. Existing account/profile data handling and the unrelated Shop catalog were left intact. Removal of a read-only membership screen does not delete user data or change any server grant.

## Findings and release gate

| Finding | Source disposition | Remaining dependency |
|---|---|---|
| F08 · subscriptions | Client paid-plan presentation and unfinished purchase notice removed. No billing plugin or purchase flow was added. | **BLOCKED — backend owner.** This repository contains no Laravel backend, admin configuration, plan records, authorization policies, or production account ledger. Disable new paid acquisition and paid-plan API responses for every client, including older versions. Remove all payment-status feature gates and remote flags that could restore paid behavior. Grant the same intended feature access to new free and legacy accounts without erasing historical purchases or manual grants. Verify with real backend tests and redacted network traces. |
| F18 · Shop | Catalog navigation, item prices, stock, and details remain as previously designed; there is no checkout. This decision covers digital subscriptions, not a change to the physical product catalog. | **VERIFY — product/backend/store owner.** Classify live products, confirm the catalog does not list digital unlocks or link to payment, and align store metadata with the actual catalog experience. If Shop is promoted as ordering, its no-checkout state remains an app-completeness blocker. |
| F28 · product/content rights | No change to catalog content. | **BLOCKED — owner/P9.** Verify supplier rights, listing claims and actual products. |

## Backend contract required for this release

1. All intended app feature endpoints must authorize ordinary free accounts and previously entitled accounts equally. Remove payment-tier checks in middleware, policies, jobs, feature flags, AI quotas, configuration and admin-controlled responses. A free account must not receive a paywall, upgrade instruction, paid-only error, or reduced feature set.
2. Retire or make `GET subscription-plans` free-only for all clients. Any remaining `GET subscription` or profile membership data must not advertise paid tiers or imply payment is needed. Existing transaction/grant records must be retained according to the approved retention policy and previous rights honored; do not overwrite or delete them to make the account look free.
3. Disable paid product creation, checkout/redemption links, pricing offers and remote activation in production, including older mobile versions and any web/admin surface that can affect these app features. Prevent a later backend flag change from silently re-enabling a paid release.
4. Supply redacted tests/traces for a new free user and a previously paying user across both platforms, plus a record of active subscribers and any ongoing billing obligations. Historical billing outside this source cannot be assumed canceled by this client change.

There is **no backend source or access in this workspace**, so the above cannot be implemented or verified here. Client source alone cannot ensure server responses or server-side access are free-only. Release remains **NO-GO for F08** until the backend owner supplies this evidence and production configuration is reconciled. No user data or historical right was intentionally modified by this source change.

## Policy check

- [Apple 2.1](https://developer.apple.com/app-store/review/guidelines/): the incomplete paid-plan screen and “cannot be bought yet” text have been removed. Full app completeness still depends on backend and device testing.
- [Apple 2.5.19](https://developer.apple.com/app-store/review/guidelines/): no dormant paid flow remains in client source. Remote/backend behavior must be checked to rule out hidden activation.
- [Apple 3.1.1](https://developer.apple.com/app-store/review/guidelines/): a genuinely free digital feature set requires no IAP. Any real charge or external purchase unlock would invalidate this release model.
- [Google Play Payments](https://support.google.com/googleplay/android-developer/answer/9858738) and [Behavior Transparency](https://support.google.com/googleplay/android-developer/answer/18977446): no in-app digital purchase solicitation remains in app source. Server, listing and old-client behavior must match the free-only offer.

## Source verification

Reviewed `lib/`, `pubspec.yaml`, Android/iOS app source and manifests, tests, and EN/ES localizations. Searched for subscription endpoints, premium-tier gates, purchase/upgrade/paywall copy, billing dependencies and routes after the edits. Parsed both localization files and both fixture files as JSON. No reachable incomplete subscription UI or client payment gate remains. The Shop's displayed catalog prices are separate from subscription pricing and remain subject to F18 classification. Static analysis could not run in this environment: the Flutter wrapper tried to write outside the workspace, and the direct Dart VM aborted on this host. No build, upload, dependency installation, runtime/backend/device test, console edit or deployment was performed.
