# Home-screen widget (iOS)

`ZeebaWidget.swift` is the whole widget: small, medium and (iOS 16+) lock-screen sizes, light and dark. It shows
the next medicine and appointment reminders the app hands it through `flow_widget`
(`lib/utils/platform/home_widget.dart`). It never shows anything from the record.

**Buttons (13 Dec 2026):** the medium size has the same three buttons as the Android widget (Pain, Note,
Bleeding). Each opens `zeebahealth://widget/<action>`; the app takes it in `ios/Runner/SceneDelegate.swift`
and the tabs shell acts on it (`lib/utils/platform/quick_actions.dart`). The small size keeps one tap target
(an iOS limit) and opens the app. The app side is in the build already; the widget itself type-checks but has
never run, because the target is not in the project.

It is **not in the Xcode project yet**. A widget is a second app inside the app: it needs its own App ID and
profile, and the app's profile must gain the App Group. Until those exist on the Apple account (team
`5MZF6USVHW`), adding the target would stop the release build from signing.

## What the account holder does first (developer.apple.com → Certificates, IDs & Profiles)

1. **Identifiers → App Groups → +**: `group.com.zeebahealth.app`.
2. **Identifiers → `com.zeebahealth.app`**: tick *App Groups*, choose that group. Its App Store profile becomes
   invalid: regenerate and download it.
3. **Identifiers → + → App IDs**: `com.zeebahealth.app.ZeebaWidget`, with *App Groups* and the same group.
4. **Profiles → +**: an *App Store* profile for `com.zeebahealth.app.ZeebaWidget`, same distribution certificate.

## Then, on the build Mac

```sh
cd ios
ruby ZeebaWidget/add_widget_target.rb          # adds the target and the App Group; run once
```

- Install both profiles. In Xcode → ZeebaWidget → Signing & Capabilities → Release, choose the widget profile.
- `ExportOptions.plist` → `provisioningProfiles`: update the app's entry and add
  `com.zeebahealth.app.ZeebaWidget` → the widget profile's UUID.
- Build as usual. On a phone: long-press the home screen → + → Zeeba Health.

Until this is done the app works as before on iOS; it simply has no widget to offer. Android needs none of
this: its widget is already in the build.

## Before it ships

A home screen can be read by anyone holding the phone. By default the widget says only "Medicine" or
"Appointment" and a time; names appear only if she switches "Show names" on. The privacy page
(`backend/app/routers/legal.py`) and the DPIA must say that reminders exist, stay on the phone, and can be shown
on the home screen, in the same release.
