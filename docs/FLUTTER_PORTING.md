# Flutter port: conventions (branch `flutter`)

The React Native / Expo app is being ported to Flutter, file by file, with the same behaviour, copy and look.
The RN source is in `rn_legacy/` as the reference: **port it faithfully**. Every user-facing string, rule and
comment that explains a decision is carried over (the owner's product rules live in those comments and in
`CLAUDE.md`). Do not invent features, drop features, or reword copy. When something cannot work the same way on a
platform, keep the behaviour as close as possible and leave a short comment saying why.

Targets: **Android, iOS and web**, all features working on each, **smooth at 120 Hz**.

## Architecture (the `material_app` blueprint)

Provider + ChangeNotifier **Blocs** (base class `BaseBloc`) · **GetIt** · **go_router** · **Dio** · **Hive** · **easy_localization**.
Thin app, fat shared package.

```
packages/zeeba_shared/lib/          SHARED (import 'package:zeeba_shared/zeeba_shared.dart')
  src/env.dart                      SharedEnv (apiUrl, isPreview, previewToday) set at bootstrap
  src/models/                       records.dart (SymptomData, Rec, Buckets, RecordKind, recFor…), profile.dart (Profile, AuthUser)
  src/network/                      ApiClient (Dio + auth/refresh, locale, logger interceptors), ApiError, isOfflineError, TokenStore
  src/cache/                        HiveStore (boxes: cache, outbox, chats, prefs), OfflineCache, Outbox
  src/data_manager/data_manager.dart  DataManager: THE door to data (auth, profile, records, chats, prefs, generic get/post)
  src/bloc/bloc.dart                base `BaseBloc`: ChangeNotifier + dataManager + loading + run() (CancelableOperation, cancelled on dispose) + notify()
  src/domain/                       pure Dart logic (records format/summary, algorithms, urgent patterns, capture, timeline feed…)
  src/preview/seed.dart             design-preview seed (Sam)
  zeeba_shared.dart                 barrel: export every new shared file here

lib/                                APP
  main.dart                         bootstrap: SharedEnv → essential setup in parallel → MultiProvider + EasyLocalization + App → background work
  app.dart                          MaterialApp.router
  material_app_child.dart           wraps the navigator (width cap; toast host, privacy cover, fatal error screen)
  blocs/                            ALL ChangeNotifier controllers, flat (NOT next to pages):
                                      app-wide: user_bloc, records_bloc, period_tool_bloc, chat_bloc
                                      page:     today_bloc, timeline_bloc, entry_bloc, doctor_bloc, login_bloc, …
  models/arguments/                 typed route `extra`s (only for values that don't belong in the URL)
  providers/                        rare app-local API helpers
  router/routes.dart                Routes.* path constants (+ helpers for paths with parameters)
  router/app_routes.dart            route builders (pages + StatefulShellRoute tabs) — final; don't restructure
  router/go_router.dart             GoRouterProvider (GoRouter + unauthorized redirect)
  styles/tokens.dart                ZColors, ZType, ZFont, ZSpace, ZRadii, ZHeights, ZShadows, ZMotion, ZLayout, severityColor
  styles/app_theme.dart             ThemeData on the tokens
  utils/locator.dart                GetIt registrations (GetItLocator.setUp)
  utils/main_providers.dart         app-wide providers
  utils/config.dart                 Config (--dart-define), LegalUrls, consentVersion, isPreview, chatEnabled, friendsEnabled
  utils/extensions.dart, utils/locale_loader.dart
  utils/platform/                   platform shims/services: notifications, dictation, social auth, app lock, haptics,
                                    crash guard, pdf share, analytics (conditional imports for web)
  views/pages/<feature>/            screens (the placeholder file + class names already exist: keep them)
  views/components/<domain>/        shared widgets by domain: kit/ (the UI kit), shell/, capture/, timeline/, doctor/, records/, period/, onboarding/, guide/, chat/, auth/
assets/locale/en/<feature>.json     UI strings, one file per feature (see Localization)
```

Path mapping: `rn_legacy/lib/records/format.ts` → `packages/zeeba_shared/lib/src/domain/records/format.dart`;
`rn_legacy/algorithms/x.ts` → `…/src/domain/algorithms/x.dart`; `components/zeeba/capture/infer.ts` (logic) →
`…/src/domain/capture/infer.dart`; `components/zeeba/capture/CaptureSheet.tsx` (UI) →
`lib/views/components/capture/capture_sheet.dart`; `components/zeeba/kit-parts/controls.tsx` →
`lib/views/components/kit/controls.dart`. snake_case file names, Dart naming (`formatStrength`, `worstOf`).

### Data flow

`View → Bloc → DataManager → (ApiClient/Dio | Hive)`. Blocs never touch Dio, Hive or secure storage directly.
If a page needs an endpoint DataManager doesn't name yet, add a method to DataManager (or use its generic
`get/post/put/patch/delete`). Don't create `repositories/`.

### Blocs (state)

- Every controller is a `*Bloc` extending the shared `BaseBloc`. Constructor takes `DataManager` first, then the
  app-wide blocs it needs (`TodayBloc(DataManager dm, this._records, this._user) : super(dm);`).
- **App-wide** blocs are GetIt lazy singletons, provided once in `mainProviders` with `.value`.
- **Page** blocs are GetIt **factories** (one per route), registered in `GetItLocator._registerPageBlocs()` and
  provided at the top of the page:
  ```dart
  class TodayScreen extends StatelessWidget {
    const TodayScreen({super.key});
    @override
    Widget build(BuildContext context) => ChangeNotifierProvider(
          create: (_) => locator<TodayBloc>(),
          child: const _TodayView(),
        );
  }
  ```
  Route values: `registerFactoryParam<EntryBloc, String, void>((id, _) => EntryBloc(locator(), locator(), id))`
  and `locator<EntryBloc>(param1: id)`.
- Async work that can outlive the page goes through `run(...)` (CancelableOperation, cancelled in dispose). Use
  `notify()` (safe after dispose), not `notifyListeners()`.
- A bloc that reacts to an app-wide bloc listens (`_records.addListener(_onRecords)`) and removes the listener in
  `dispose()`. Derived data (summaries, feeds) is computed in the bloc and cached until inputs change, never on
  every build.
- Blocs never take a `BuildContext`. Navigation, toasts and sheets are done by the view (a bloc method returns a
  result, or exposes an event the view reacts to).

### Views

- Read state with **`context.select((TodayBloc b) => b.field)`** — one select per value, as low in the tree as
  possible. **Never `Selector` or `Consumer`**; no `context.watch` of a whole bloc in a big build method.
- Actions: `context.read<TodayBloc>().save()`.
- Imports: `package:material_ui/material_ui.dart` is Material in this Flutter version (3.50; Material moved to its
  own package). `package:flutter/widgets.dart`, `package:flutter/cupertino.dart` as usual.

### Localization (easy_localization)

- Every UI string in views goes in `assets/locale/en/<feature>.json` (feature = the file name: `today.json`,
  `auth.json`, `kit.json`, …) and is read with `'today.prompt'.tr()` (`tr(namedArgs: {'n': '3'})` for
  placeholders `{n}`; `plural()` where the RN code pluralises). The text is the RN text, character for
  character (curly quotes, en dashes, ellipses included).
- Strings built by shared **domain** code (the GP summary, the doctor document/PDF, urgent wording, record
  formatting) stay in Dart in the shared package: they are content, not UI chrome, and must stay testable without
  Flutter.
- Each agent writes only its own feature's JSON file(s).

### Performance (120 Hz)

- `const` constructors everywhere they apply. Small widgets over big build methods.
- Lists: `ListView.builder` / slivers for anything that can grow (timeline, records, chat).
- Animations: `AnimationController` + `AnimatedBuilder`/`*Transition` with a `child:` so only the animated part
  rebuilds; `RepaintBoundary` around animated or custom-painted areas. No `setState` on a whole screen per frame.
- Charts / rings / body map: `CustomPainter` with a correct `shouldRepaint`.
- Images: `Image.asset(..., cacheWidth:)` sized to what is drawn.
- Respect reduced motion: `MediaQuery.disableAnimationsOf(context)` (RN `useReduceMotion`).

### Platforms

- Web must compile and run: never import `dart:io` in code that web reaches. Use `kIsWeb` /
  `defaultTargetPlatform`, or conditional imports (`if (dart.library.js_interop)`).
- Features with no web equivalent (Face ID lock, local notifications, on-device speech where the browser lacks
  it, Apple sign-in outside Apple devices) degrade gracefully: hidden or a short explanation, never a crash.
- Packages in the app pubspec: go_router, provider, get_it, easy_localization, async, flutter_svg, speech_to_text,
  flutter_local_notifications, timezone, flutter_timezone, local_auth, pdf, printing, share_plus, image_picker,
  file_picker, google_sign_in, sign_in_with_apple, path_provider, wakelock_plus, url_launcher, package_info_plus,
  device_info_plus, flutter_displaymode, intl. Shared: dio, hive_ce, hive_ce_flutter, flutter_secure_storage,
  async, intl. Ask before adding others (the RN app had a "no animation packages" rule: keep it).

### RN → Flutter equivalents

| RN | Flutter |
|---|---|
| `useRecordsStore((s) => s.records)` | `context.select((RecordsBloc b) => b.records)` (or via the page bloc) |
| `useRecordsStore.getState().create(...)` | injected `RecordsBloc` (`locator<RecordsBloc>()` only in locator.dart / non-widget glue) |
| `useAuthStore` | `UserBloc` |
| `api.get('/x')` | `dataManager.get('/x')` (or a named DataManager method) |
| AsyncStorage key | `dataManager.pref(key)` / `setPref(key, value)` |
| `router.push('/(tabs)/doctor/show')` | `context.push(Routes.doctorShow)` |
| `router.replace(...)` | `context.go(...)` |
| `router.back()` | `context.pop()` |
| `useLocalSearchParams` | page constructor params (wired in app_routes.dart) |
| `<Txt variant="headline">` | `Txt('…', variant: TxtVariant.headline)` from the kit |
| `colors.ink`, `space.md`, `radii.card` | `ZColors.ink`, `ZSpace.md`, `ZRadii.card` |
| `showToast('…')` | `showToast('…')` from `views/components/kit/toast.dart` |
| expo-haptics | `utils/platform/haptics.dart` |
| `Platform.OS === 'web'` | `kIsWeb` |
| `accessibilityLabel` / roles | `Semantics(label:, button: true, header: true, liveRegion: true …)` |
| `textTransform: 'uppercase'` | `.toUpperCase()` on the string |

### Pitfalls already hit (don't repeat them)

- **Never notify listeners during a build** (initState / didUpdateWidget / didChangeDependencies / build). Opening
  a bloc from those: do it in `WidgetsBinding.instance.addPostFrameCallback`. See
  `views/components/bleeding/log_bleeding_sheet.dart` for the pattern.
- Translate with `'feature.key'.tr()` (no context) — not `context.tr()`; tests rely on it.
- In tests, any bloc action that writes Hive (prefs, chats, records cache, outbox) must run inside
  `tester.runAsync(...)`; otherwise Hive's close in tearDown hangs the whole run.
- App-wide blocs (MilestonesBloc saves when records arrive) must be created inside `runAsync` in tests, or the
  first Hive write happens on the test clock and tearDown hangs.
- The toast is global and outlives a test: call `dismissToast()` in tearDown.
- Wren breathes forever, so `pumpAndSettle` never settles unless reduce motion is on
  (`tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: true)`).
- `FieldLabel(optional: true)` renders "Label · Optional" as one text.
- Shared pieces that already exist: `views/components/records/urgent_note.dart` (`UrgentNote`, `textOf`),
  `views/components/bleeding/log_bleeding_sheet.dart` (`LogBleedingSheet`, used by Today, Evidence and the period
  tracker), `blocs/log_bleeding_bloc.dart`.

### Tests (required for every page you port)

Widget tests in `test/views/<feature>/`, using `test/support/app_harness.dart`:
`await tester.runAsync(() => setUpTestApp(adapter: ScriptedAdapter(...)))` registers the real blocs on a
temporary DataManager whose HTTP is scripted (`Reply(200, {...})`, `Reply.offline()`); `pumpInApp(tester, widget)`
pumps it with the real providers, theme, strings and toast host. Bloc tests in `test/blocs/`. Cover each page's
main flows: it renders with the preview seed (`sampleBuckets()`) and with no records (empty state), the main
actions save/navigate correctly, errors and offline states show the RN copy. See
`test/views/log_bleeding_sheet_test.dart` and `test/blocs/records_bloc_test.dart` for the pattern.

### Verify before you finish

`flutter analyze` must report no errors or warnings in your files, and `flutter test` must pass (run it on your folders; other agents may have
transient errors elsewhere). Run `flutter test` for tests you add (shared: `cd packages/zeeba_shared && flutter test`).
Don't commit; the main session reviews and commits. Don't run native builds (disk space is tight).

## Running the Flutter app

Build-time settings are `--dart-define`s (the old `EXPO_PUBLIC_*` variables), read in `lib/utils/config.dart`:
`API_URL`, `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`, `SUPPORT_EMAIL`, `CHAT_ENABLED`, `DESIGN_PREVIEW`.
Keep them in an untracked `dart_defines.json` (git-ignored like `.env`) and pass `--dart-define-from-file=dart_defines.json`.

```
flutter pub get
flutter run -d <device> --dart-define-from-file=dart_defines.json          # iOS / Android
flutter run -d chrome --dart-define=DESIGN_PREVIEW=1                      # design preview (Sam's seed, no login, debug only)
flutter analyze && flutter test && (cd packages/zeeba_shared && flutter test)
flutter build web --release
```

The design preview never talks to the server for records, but sign-in screens still would: never submit them.
Native builds use a lot of disk: delete `build/` after testing.
