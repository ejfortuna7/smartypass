# SmartyPass: Read to Unlock — Project Knowledge Pack

BRAND: The app is sold as "SmartyPass: Read to Unlock" (renamed from ReadGate,
Jul 4 2026). Internal names (folder, targets, types, bundle IDs com.fortuna.readgate*)
remain ReadGate — do NOT rename them. User-facing strings + CFBundleDisplayName
say SmartyPass. Build 2 shipped the rebrand.

ReadGate is the sibling app to MathGate (com.fortuna.mathgate, shipped July 2026).
Kids must correctly identify N sight words IN A ROW to unlock their apps for a
parent-set window; the system then re-locks automatically. This document captures
everything learned building MathGate so new sessions don't re-learn it. Read this
before touching anything.

## What this app does

The device speaks a Dolch sight word (AVSpeechSynthesizer, on-device, no
permissions); the child taps the matching word among four choices. Wrong tap =
streak resets AND the word is spoken again (the miss teaches). Guessing is dead:
4 choices ^ 10 streak ≈ 1 in a million. Difficulty controls distractor
confusability, not word lists — word lists are chosen separately by grade level.

## Architecture (identical to MathGate — proven in production)

Three targets:
- **ReadGate** (app): SwiftUI. PIN-gated parent settings + child challenge view.
- **ReadGateMonitor** (DeviceActivityMonitor extension): re-locks when reward
  windows end. THE critical component.
- **ReadGateWidgets** (WidgetKit extension): Dynamic Island / Lock Screen
  countdown Live Activity.

Bundle IDs: com.fortuna.readgate, .monitor, .widgets. App Group:
group.com.fortuna.readgate (UserDefaults suite = the ONLY cross-process state).

`ReadGateShared.swift` is canonical in ReadGate/ and MUST be byte-identical in
ReadGateMonitor/ and Shared/ (`cp` after every edit — check with diff).
`UnlockActivityAttributes.swift` likewise exists in both ReadGate/ and
ReadGateWidgets/ — ActivityKit matches by TYPE NAME across processes.

Key flow: parent picks apps (FamilyActivityPicker) or Block Everything →
`parentShieldEnabled=true`, shield applied via DEFAULT ManagedSettingsStore →
repeating `.enforcement` DeviceActivity keeps it alive. Kid completes streak →
`grantUnlock()` stops stale monitors, schedules `.rewardWindow` (interval ends at
expiry) AND `.relock` (interval STARTS at expiry — redundant second path), sets
rewardExpiry, lifts shield, starts Live Activity. Extension re-shields on either
callback; app has two more failsafes (refreshUnlockState timer + scenePhase).

## Hard-won lessons — DO NOT rediscover these

1. **Use the DEFAULT ManagedSettingsStore** (`ManagedSettingsStore()`), not named
   stores. Named store was the one difference from Apple's pattern when re-lock
   silently failed for 5 builds.
2. **"All Apps & Categories" in FamilyActivityPicker is a trap** — it returns
   token sets unsuitable for blanket blocking. Block-everything is our own
   `blockAllApps` flag applied with `ShieldSettings.ActivityCategoryPolicy.all()`.
   The settings UI tells parents to use the toggle, not the picker row.
3. **DeviceActivity floor is 15 minutes**; callbacks are best-effort with 0–2 min
   lag. That's why unlock durations start at 15 and why there are four re-lock
   layers. Don't promise instant re-lock.
4. **Live Activity race**: ending old activities with fire-and-forget Task kills
   the NEW activity. `UnlockLiveActivity.start` must `await` all ends BEFORE
   `Activity.request`. (Fixed in MathGate build 10; already correct here.)
5. **NSSupportsLiveActivities** lives in ReadGate/Info.plist, merged via
   INFOPLIST_FILE + GENERATE_INFOPLIST_FILE on the app target.
6. **Extension needs `import FamilyControls`** to touch selection token counts.
7. **parentShieldEnabled intent flag**: every automatic re-shield path checks it,
   so parent "Disable Shield" can't be overridden by an in-flight callback.
   Disable order matters: intent=false FIRST, then lift, then stopAllMonitoring
   (which must include .enforcement or midnight rollover re-shields).
8. **Paywall bypass**: the picker's Done button skips Premium checks unless
   `enforceEntitlementsAfterPicker()` runs on picker dismiss — it parks oversized
   selections, reverts staging, and raises the paywall. `saveAndShield` re-checks
   `PremiumStore.exceedsFreeEntitlements` as the backstop. Keep both.
9. **Free tier** = 1 blocked app, Pre-Primer list only (MathGate: multiplication
   only). Gate: `premium.allows(level)` + `exceedsFreeEntitlements`.
10. **No biometrics on the PIN gate** — on a kid's device, Face ID is the kid.
    PIN (SHA-256 hash) + recovery code (shown once at creation, viewable in
    Parent Settings, entered via "Forgot PIN?").
11. **Diagnostics section in Parent Settings** saved days of debugging: build
    number, shared-storage health, saved scope, intent, window, last
    shield/activity/monitor events. Extension writes breadcrumbs on every
    callback. Keep it.
12. **Xcode scheme vanishes** after external pbxproj edits — the shared scheme at
    ReadGate.xcodeproj/xcshareddata/xcschemes/ReadGate.xcscheme (BlueprintIdentifier
    1A0000000000000000000002) fixes it. If Run/Archive grey out: the Organizer is
    the key window; focus the project window first.
13. **Simulator has no Screen Time** — shared file has targetEnvironment(simulator)
    fallbacks so the demo loop works there. Live Activity DOES work in simulator
    (verified: island shows lock + countdown).
14. Duplicate-question prevention: `recentKeys` window ≥ streak length, capped 40,
    bounded re-roll. Ported to word targets already.

## Current state of this scaffold (created from MathGate, July 4 2026)

Done: full project clone/rename, bundle IDs, App Group, entitlements, scheme,
CURRENT_PROJECT_VERSION reset to 1, ReadChallengeView (tap-the-word + TTS +
Dolch lists, all 5 levels embedded), SightWordLevel replaces MathOperation
throughout, difficulty = distractor confusability, PremiumStore gates to
Pre-Primer, icon (blue shield + lock + open book) in asset catalog.
Legacy `App/` and `MonitorExtension/` folders are stale pre-refactor copies NOT
referenced by the build — ignore them (couldn't delete: sandbox).

Not done yet:
- First build in Xcode (expect minor fixes; check `symbolEffect(.bounce, value:)`
  needs Equatable — WordChallenge is)
- Xcode signing: register new App IDs + App Group with Eric's team (automatic
  signing creates them on first device build)
- **Family Controls (Distribution) entitlement request to Apple for
  com.fortuna.readgate AND com.fortuna.readgate.monitor — SUBMIT THIS EARLY,
  it took multiple days for MathGate** (developer.apple.com → account →
  entitlement request form; development builds work without it)
- ASC: new app record, IAPs (lifetime/monthly/yearly + 7-day trial on yearly —
  product IDs com.fortuna.readgate.premium.* already in code), screenshots,
  privacy labels (all "data not collected"), review notes (copy MathGate's:
  Screen Time API explanation, no accounts, PIN on first use)
- StoreKit: PremiumStore product IDs must match new ASC IAPs
- Paywall copy review (PaywallView strings still say generic Premium)
- QA protocol: rerun MathGate's P1–P13/K1–K8 with word challenges

## Build & ship workflow (what worked 12 times for MathGate)

Edit → cp shared file to both copies → bump CURRENT_PROJECT_VERSION (6
occurrences in pbxproj) → Xcode: Product > Archive (project window must be key)
→ Organizer: Distribute App > App Store Connect > Distribute → TestFlight.
Internal group = instant; external group needs Beta App Review once per version.

## People

Eric Fortuna (ericfortuna1@gmail.com, ASC account holder). Mandy
(mandyfortuna@gmail.com) internal tester + ASC Customer Support role. Daughters
test via external group public link on iPad minis (child Apple IDs — watch
Screen Time auth behavior there; unresolved question as of this writing).
