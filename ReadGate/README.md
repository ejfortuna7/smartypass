# ReadGate — Project Setup

## Targets

| Target | Files | Entitlements |
|---|---|---|
| **ReadGate** (iOS app) | `App/ReadGateApp.swift`, `App/Views/*`, `Shared/ReadGateShared.swift` | Family Controls, App Group `group.com.yourteam.readgate` |
| **ReadGateMonitor** (Device Activity Monitor extension) | `MonitorExtension/ReadGateMonitorExtension.swift`, `Shared/ReadGateShared.swift` | Family Controls, App Group `group.com.yourteam.readgate` |

`Shared/ReadGateShared.swift` must have **target membership in both**.

## Extension Info.plist

```xml
<key>NSExtension</key>
<dict>
    <key>NSExtensionPointIdentifier</key>
    <string>com.apple.deviceactivity.monitor-extension</string>
    <key>NSExtensionPrincipalClass</key>
    <string>$(PRODUCT_MODULE_NAME).ReadGateMonitorExtension</string>
</dict>
```

## Requirements

- The **Family Controls (Distribution)** entitlement requires approval from Apple (developer.apple.com request form). Development builds work with the standard entitlement.
- Physical device required — Screen Time APIs do not function in Simulator.
- Update `ReadGateConfig.appGroupID` and the store name to your team's identifiers.
- `AuthorizationCenter.requestAuthorization(for:)` uses `.individual` for the MVP; switch to `.child` when deploying to a child Apple ID in Family Sharing.

## How bypass resistance works

1. Parent saves a `FamilyActivitySelection` → tokens persisted to App Group defaults; shield applied via named `ManagedSettingsStore`; a repeating 24/7 `DeviceActivity` schedule (`enforcement`) is started.
2. Child hits a 10-streak → app schedules a one-shot 30-minute `rewardWindow` activity **first**, then lifts the shield.
3. `deviceactivityd` runs the monitor extension at `intervalDidEnd(.rewardWindow)` and re-applies the shield from persisted tokens — the main app being force-closed is irrelevant, since no in-memory timer is involved.
4. The daily `enforcement` interval re-asserts the shield as a backstop.
