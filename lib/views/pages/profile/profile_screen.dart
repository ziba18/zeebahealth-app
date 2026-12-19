// Port of rn_legacy/app/(tabs)/profile/index.tsx (page state in blocs/profile_bloc.dart).
// ignore_for_file: unused_local_variable

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/about_bloc.dart';
import '../../../blocs/focus_bloc.dart';
import '../../../blocs/period_tool_bloc.dart';
import '../../../blocs/profile_bloc.dart';
import '../../../blocs/records_bloc.dart';
import '../../../blocs/reminders_bloc.dart';
import '../../../blocs/subscription_bloc.dart';
import '../../../blocs/user_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/config.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/app_appearance.dart';
import '../../components/kit/kit.dart';
import '../../components/records/grouped_rows.dart';
import '../../components/records/records_list.dart';
import '../onboarding/about_screen.dart' show AboutFields;
import '../shell/tab_arrivals.dart';
import 'data_location.dart';

/// Visible tab title (the `from` param HeaderAvatar passes) → the tab's route NAME and shell branch index.
const _tabRoutes = <String, (String, int)>{
  'Today': (RouteNames.today, 0),
  'Evidence': (RouteNames.timeline, 1),
  'Timeline': (RouteNames.timeline, 1),
  'Records': (RouteNames.timeline, 1),
  'Charts': (RouteNames.charts, 2),
  'For my doctor': (RouteNames.doctor, 3),
};

const _recordIcons = <RecordKind, IconName>{
  RecordKind.medicine: 'pill',
  RecordKind.appointment: 'calendar',
  RecordKind.history: 'file-text',
};

/// Switch to a tab, keeping that tab's own stack (RN `tabs.navigate(name)`). Outside the shell (tests): go.
void _goTab(BuildContext context, (String, int) tab) {
  final shell = StatefulNavigationShell.maybeOf(context);
  if (shell != null) {
    shell.goBranch(tab.$2);
  } else {
    context.pushNamed(tab.$1);
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<ProfileBloc>(),
    child: const _ProfileView(),
  );
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  final _signOutKey = GlobalKey();
  final _deleteKey = GlobalKey();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    tabArrivals.addListener(_onArrived);
  }

  @override
  void dispose() {
    tabArrivals.removeListener(_onArrived);
    _scroll.dispose();
    super.dispose();
  }

  /// Opened from a tab's avatar: from its top. (The page is kept alive between visits, and came back
  /// scrolled to wherever she had left it. Coming back from one of its own pages keeps her place.)
  void _onArrived() {
    if (tabArrivals.tab != profileTab || !mounted) return;
    if (_scroll.hasClients && _scroll.offset != 0) _scroll.jumpTo(0);
  }

  String get _from {
    String? raw;
    try {
      raw = GoRouterState.of(context).uri.queryParameters['from'];
    } catch (_) {}
    return raw != null && _tabRoutes.containsKey(raw.trim())
        ? raw.trim()
        : 'Today';
  }

  // Profile is reached from a tab's avatar: jump straight back to the tab it was opened from (keeping that
  // tab's own stack), rather than always returning to the first tab.
  void _goBack() => _goTab(context, _tabRoutes[_from]!);

  void _openList(RecordKind kind) => context.pushNamed(
    RouteNames.records,
    pathParameters: {'kind': kindInfo[kind]!.slug},
  );

  // Scrolls an in-page confirm card into view once it has laid out.
  void _scrollToCard(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = key.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.1,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : ZMotion.base,
      );
    });
  }

  // "Show me around again": back to Today, where Wren's tour starts by itself.
  void _showAround() {
    context.read<ProfileBloc>().replayTour();
    _goTab(context, _tabRoutes['Today']!);
  }

  Future<void> _signOut() async {
    await context.read<ProfileBloc>().signOut();
    if (mounted) context.pushNamed(RouteNames.welcome);
  }

  Future<void> _deleteAccount() async {
    final ok = await context.read<ProfileBloc>().deleteAccount();
    if (!mounted) return;
    if (ok) {
      context.pushNamed(RouteNames.welcome);
    } else if (!context.read<ProfileBloc>().deleting) {
      showToast('profile.delete_failed'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProfileBloc>();
    final confirmingSignOut = context.select(
      (ProfileBloc b) => b.confirmingSignOut,
    );
    final plusAvailable = context.select((SubscriptionBloc b) => b.available);
    final confirmingDelete = context.select(
      (ProfileBloc b) => b.confirmingDelete,
    );
    final preview = SharedEnv.isPreview;
    return ScreenLarge(
      grouped: true,
      title: 'profile.title'.tr(),
      // Profile staggers its own groups: no second fade on top of them.
      rise: false,
      scrollController: _scroll,
      back: ScreenBack(_from, onPressed: _goBack),
      children: [
        // Who is signed in: one big, obvious card.
        const Rise(index: 0, child: _MeCard()),

        // Settings: where every other app keeps them. The headings are plain words, as on Settings,
        // Reminders and the tracker (they had an icon each, here alone; the rows under them have theirs).
        Rise(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GroupHeading(title: 'profile.settings'.tr(), top: ZSpace.xl),
              TourTargetBox(
                target: TourTarget.profileSettings,
                child: _SettingsGroup(onShowAround: _showAround),
              ),
            ],
          ),
        ),

        // Optional tools. The period tracker is off for women who don't have periods.
        Rise(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GroupHeading(title: 'profile.tools'.tr(), top: ZSpace.xl),
              const TourTargetBox(
                target: TourTarget.profileTools,
                child: _ToolsGroup(),
              ),
            ],
          ),
        ),

        Rise(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GroupHeading(title: 'profile.my_records'.tr(), top: ZSpace.xl),
              _RecordsGroup(onOpen: _openList),
            ],
          ),
        ),

        Rise(
          index: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GroupHeading(title: 'profile.privacy'.tr(), top: ZSpace.xl),
              Group(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(ZSpace.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Txt(
                          'profile.where_kept'.tr(),
                          variant: TxtVariant.headline,
                        ),
                        for (final line in dataLines) ...[
                          const SizedBox(height: ZSpace.xs),
                          Txt(line, variant: TxtVariant.secondary),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              // The words have a card of their own and the rows have theirs, as everywhere else: one card
              // held a block of words and then three rows under a line (a tester, 19 Dec 2026).
              const SizedBox(height: ZSpace.sm),
              Group(
                children: [
                  const _ExportRow(),
                  GroupRow(
                    icon: 'file-text',
                    label: 'profile.privacy_policy'.tr(),
                    onPressed: () => bloc.openLegal(LegalUrls.privacy),
                  ),
                  GroupRow(
                    // Its own picture: the privacy policy over it has the sheet of paper.
                    icon: 'scroll-text',
                    label: 'profile.terms'.tr(),
                    onPressed: () => bloc.openLegal(LegalUrls.terms),
                  ),
                ],
              ),
            ],
          ),
        ),

        Rise(
          index: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GroupHeading(title: 'profile.account'.tr(), top: ZSpace.xl),
              Group(
                children: [
                  if (plusAvailable) const _PlusRow(),
                  GroupRow(
                    icon: 'log-out',
                    label: 'profile.sign_out'.tr(),
                    chevron: false,
                    onPressed: () {
                      bloc.askSignOut();
                      _scrollToCard(_signOutKey);
                    },
                  ),
                  if (!preview)
                    GroupRow(
                      icon: 'trash-2',
                      danger: true,
                      label: 'profile.delete_account'.tr(),
                      chevron: false,
                      onPressed: () {
                        bloc.askDelete();
                        _scrollToCard(_deleteKey);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),

        if (confirmingSignOut)
          Padding(
            key: _signOutKey,
            padding: const EdgeInsets.only(top: ZSpace.xl),
            child: ConfirmCard(
              title: 'profile.sign_out_title'.tr(),
              message: 'profile.sign_out_message'.tr(),
              actions: [
                ConfirmAction(
                  label: 'profile.sign_out'.tr(),
                  variant: ButtonVariant.primary,
                  onPressed: _signOut,
                ),
                ConfirmAction(
                  label: 'profile.cancel'.tr(),
                  variant: ButtonVariant.text,
                  onPressed: bloc.cancelSignOut,
                ),
              ],
            ),
          ),

        if (confirmingDelete)
          Padding(
            key: _deleteKey,
            padding: const EdgeInsets.only(top: ZSpace.xl),
            child: _DeleteCard(onDelete: _deleteAccount),
          ),

        const SizedBox(height: ZSpace.xxl),
        const SafetyLine(),
        const SizedBox(height: ZSpace.sm),
        Txt(
          'profile.private_line'.tr(),
          variant: TxtVariant.secondary,
          textAlign: TextAlign.center,
        ),

        // Development builds only (never in a release build): walk the first-run flow again.
        if (kDebugMode) ...[
          const SizedBox(height: ZSpace.xl),
          const _ReplayOnboarding(),
        ],
        if (preview) ...[
          const SizedBox(height: ZSpace.xl),
          const _SampleDataButton(),
        ],
      ],
    );
  }
}

class _MeCard extends StatelessWidget {
  const _MeCard();

  @override
  Widget build(BuildContext context) {
    final rawName = context.select((UserBloc b) => b.profile?.displayName);
    final email = context.select((UserBloc b) => b.user?.email);
    final name = isHumanName(rawName) ? rawName!.trim() : '';
    final hasEmail = email != null && email.isNotEmpty;
    final source = name.isNotEmpty ? name : (hasEmail ? email : 'A');
    final initial = (source.isEmpty ? 'A' : source[0]).toUpperCase();
    final who =
        '${name.isNotEmpty ? name : 'profile.your_details'.tr()}${hasEmail ? ', $email' : ''}';
    return PressScale(
      onPressed: () => context.pushNamed(RouteNames.editProfile),
      haptic: PressHaptic.selection,
      to: 0.98,
      semanticsLabel: 'profile.me_a11y'.tr(namedArgs: {'who': who}),
      child: Container(
        padding: const EdgeInsets.all(ZSpace.md),
        decoration: groupDecoration,
        child: Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: ZColors.surface,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Txt(
                  initial,
                  style: ZFont.roundedBold.copyWith(
                    fontSize: 28,
                    height: 34 / 28,
                    color: ZColors.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(width: ZSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Txt(
                    name.isNotEmpty ? name : 'profile.your_details'.tr(),
                    variant: TxtVariant.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (hasEmail)
                    Txt(
                      email,
                      variant: TxtVariant.secondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 2),
                  Txt(
                    'profile.edit_my_details'.tr(),
                    variant: TxtVariant.secondary,
                    color: ZColors.accent,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZSpace.md),
            ZIcon('chevron-right', size: 20, color: ZColors.ink3),
          ],
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.onShowAround});
  final VoidCallback onShowAround;

  @override
  Widget build(BuildContext context) {
    final reminderOn = context.select(
      (UserBloc b) =>
          b.profile?.json['daily_log_reminder_enabled'] as bool? ?? false,
    );
    final reminderTime = context.select(
      (UserBloc b) => b.profile?.json['daily_log_reminder_time'] as String?,
    );
    final lockAvailable = context.select((ProfileBloc b) => b.lockAvailable);
    final lockOn = context.select((ProfileBloc b) => b.lockOn);
    String reminderLabel = 'profile.off'.tr();
    if (reminderOn) {
      final t = reminderTime == null || reminderTime.length <= 5
          ? reminderTime
          : reminderTime.substring(0, 5);
      final match = reminderTimes.where((r) => r.value == t).firstOrNull;
      reminderLabel = match?.label.split(' · ')[0] ?? 'profile.on'.tr();
    }
    return Group(
      children: [
        const _FocusRow(),
        const _AboutRow(),
        GroupRow(
          icon: 'bell',
          label: 'profile.reminders'.tr(),
          value: reminderLabel,
          onPressed: () => context.pushNamed(RouteNames.settings),
          semanticsLabel: reminderOn
              ? 'profile.reminders_a11y_on'.tr(
                  namedArgs: {'time': reminderLabel},
                )
              : 'profile.reminders_a11y_off'.tr(),
        ),
        if (lockAvailable)
          GroupSwitchRow(
            icon: 'lock',
            label: 'profile.app_lock'.tr(),
            detail: 'profile.app_lock_detail'.tr(),
            value: lockOn,
            onChanged: (v) => context.read<ProfileBloc>().setAppLock(v),
          ),
        if (friendsEnabled)
          GroupRow(
            icon: 'users',
            label: 'profile.friends'.tr(),
            detail: 'profile.friends_detail'.tr(),
            onPressed: () => context.pushNamed(RouteNames.friends),
          ),
        // Light, dark, or whatever the phone is set to. One tap moves to the next. Not offered while the app is
        // light only (owner, 20 Nov 2026).
        if (AppAppearance.darkModeEnabled)
          ValueListenableBuilder<AppearanceMode>(
            valueListenable: AppAppearance.instance.mode,
            builder: (context, mode, _) {
              final value = 'profile.appearance_${mode.name}'.tr();
              return GroupRow(
                icon: ZTheme.dark ? 'moon' : 'sun',
                label: 'profile.appearance'.tr(),
                value: value,
                chevron: false,
                onPressed: AppAppearance.instance.cycle,
                semanticsLabel: 'profile.appearance_a11y'.tr(
                  namedArgs: {'value': value},
                ),
              );
            },
          ),
        GroupRow(
          icon: 'play',
          label: 'profile.show_around'.tr(),
          detail: 'profile.show_around_detail'.tr(),
          chevron: false,
          onPressed: onShowAround,
        ),
      ],
    );
  }
}

/// Account → Zeeba Health Plus. Only built when the build sells the plan (a hidden child would leave a divider).
class _PlusRow extends StatelessWidget {
  const _PlusRow();

  @override
  Widget build(BuildContext context) {
    final isPlus = context.select((SubscriptionBloc b) => b.isPlus);
    return GroupRow(
      icon: 'star',
      label: 'plus.row'.tr(),
      value: (isPlus ? 'plus.row_plus' : 'plus.row_free').tr(),
      onPressed: () => context.pushNamed(RouteNames.plus),
    );
  }
}

class _ToolsGroup extends StatelessWidget {
  const _ToolsGroup();

  @override
  Widget build(BuildContext context) {
    final on = context.select((PeriodToolBloc b) => b.isOn);
    final reminders = context.select((RemindersBloc b) => b.state.items.length);
    return Group(
      children: [
        // Her own alarms for a medicine time or an appointment (this phone only). A clock: the bell is the
        // daily reminder's, in Settings.
        GroupRow(
          icon: 'clock',
          label: 'reminders.row'.tr(),
          detail: 'reminders.row_detail'.tr(),
          value: reminders > 0
              ? 'reminders.row_count'.tr(namedArgs: {'n': '$reminders'})
              : null,
          onPressed: () => context.pushNamed(RouteNames.reminders),
        ),
        GroupRow(
          icon: 'droplet',
          label: 'profile.period_tracker'.tr(),
          detail: on
              ? 'profile.period_on_detail'.tr()
              : 'profile.period_off_detail'.tr(),
          value: on ? 'profile.on'.tr() : 'profile.off'.tr(),
          // The tracker lives under Evidence; its back button names Profile (a route value, not display text).
          onPressed: () => context.pushNamed(
            RouteNames.periodTracker,
            queryParameters: {'from': 'Profile'},
          ),
        ),
        // Designs her record unlocks as it grows (the count of days and the brand only, never what she recorded).
        GroupRow(
          icon: 'image',
          label: 'guide.pictures_title'.tr(),
          detail: 'guide.pictures_detail'.tr(),
          onPressed: () => context.pushNamed(RouteNames.pictures),
        ),
      ],
    );
  }
}

class _RecordsGroup extends StatelessWidget {
  const _RecordsGroup({required this.onOpen});
  final ValueChanged<RecordKind> onOpen;

  @override
  Widget build(BuildContext context) {
    final medicine = context.select(
      (RecordsBloc b) => b.records.medicine.length,
    );
    final appointment = context.select(
      (RecordsBloc b) => b.records.appointment.length,
    );
    final history = context.select((RecordsBloc b) => b.records.history.length);
    final counts = {
      RecordKind.medicine: medicine,
      RecordKind.appointment: appointment,
      RecordKind.history: history,
    };
    return Group(
      children: [
        for (final kind in recordDataKinds)
          GroupRow(
            icon: _recordIcons[kind],
            label: kindInfo[kind]!.listTitle,
            value: counts[kind]! > 0 ? '${counts[kind]}' : 'profile.none'.tr(),
            onPressed: () => onOpen(kind),
            semanticsLabel:
                '${kindInfo[kind]!.listTitle}. ${savedLabel(counts[kind]!)}',
          ),
      ],
    );
  }
}

class _DeleteCard extends StatelessWidget {
  const _DeleteCard({required this.onDelete});
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final deleting = context.select((ProfileBloc b) => b.deleting);
    // Deleting the account cannot cancel a store subscription: say so while she can still act on it.
    final isPlus = context.select((SubscriptionBloc b) => b.isPlus);
    return ConfirmCard(
      destructive: true,
      title: 'profile.delete_title'.tr(),
      message: isPlus
          ? '${'profile.delete_message'.tr()}\n\n${'plus.delete_note'.tr()}'
          : 'profile.delete_message'.tr(),
      actions: [
        ConfirmAction(
          label: deleting
              ? 'profile.deleting'.tr()
              : 'profile.delete_account'.tr(),
          variant: ButtonVariant.destructive,
          onPressed: onDelete,
        ),
        ConfirmAction(
          label: 'profile.cancel'.tr(),
          variant: ButtonVariant.text,
          onPressed: context.read<ProfileBloc>().cancelDelete,
        ),
      ],
    );
  }
}

/// Settings → "My goals" (9 Dec 2026; goals since 14 Dec): the answer she gave to onboarding's goals question,
/// up to three, changeable here without running onboarding again. Same store as onboarding (FocusBloc: kept on
/// this phone). Her name and date of birth are under her
/// card at the top; "Do you have periods?" is Tools → Period tracker; the daily reminder is the next row.
class _FocusRow extends StatelessWidget {
  const _FocusRow();

  @override
  Widget build(BuildContext context) {
    final areas = context.select((FocusBloc b) => b.areas);
    final chosen = [
      for (final a in focusAreas)
        if (areas.contains(a.value)) a.label,
    ];
    return GroupRow(
      icon: 'heart',
      label: 'profile.focus'.tr(),
      // A goal is a whole phrase: the first one, then a count of the others.
      detail: chosen.isEmpty
          ? 'profile.focus_none'.tr()
          : chosen.length == 1
          ? chosen.first
          : 'profile.focus_more'.tr(
              namedArgs: {'first': chosen.first, 'n': '${chosen.length - 1}'},
            ),
      onPressed: () => _open(context),
    );
  }

  void _open(BuildContext context) {
    final focus = context.read<FocusBloc>();
    // Only goals the list still has (an older choice may hold values it no longer does).
    var picked = [
      for (final a in focusAreas)
        if (focus.areas.contains(a.value)) a.value,
    ];
    // What is saved now, to tell whether anything changed: the pill is grey "No changes to save" until
    // something does, as on "My details" and the forms (19 Dec 2026, a tester: a black "Save" with
    // nothing to save).
    final before = {...picked};
    showZSheet(
      context,
      title: 'profile.focus'.tr(),
      builder: (sheetContext, close) => StatefulBuilder(
        builder: (_, setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Txt('profile.focus_lede'.tr(), variant: TxtVariant.secondary),
            const SizedBox(height: ZSpace.md),
            ChipGroup.multi(
              semanticsLabel: 'profile.focus'.tr(),
              options: [
                for (final a in focusAreas) ChipOption(a.value, label: a.label),
              ],
              values: picked,
              exclusive: const [],
              // Up to three: a fourth tap changes nothing until one is taken off.
              onChanged: (v) => setState(() {
                if (v.length <= maxGoals) picked = v;
              }),
            ),
            const SizedBox(height: ZSpace.xl),
            BigPill(
              key: const ValueKey('focus-save'),
              label:
                  (picked.length == before.length && before.containsAll(picked)
                          ? 'records.no_changes'
                          : 'profile.focus_save')
                      .tr(),
              enabled:
                  !(picked.length == before.length &&
                      before.containsAll(picked)),
              onPressed: () {
                // In the order of the list, as onboarding saves them.
                focus.set([
                  for (final a in focusAreas)
                    if (picked.contains(a.value)) a.value,
                ]);
                close();
                showToast('profile.focus_saved'.tr());
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Settings → "About you" (11 Dec 2026): her life stage, gender and age group from onboarding, changeable here.
/// Same store as onboarding (AboutBloc: kept on this phone, sent nowhere).
class _AboutRow extends StatelessWidget {
  const _AboutRow();

  @override
  Widget build(BuildContext context) {
    final about = context.watch<AboutBloc>();
    final chosen = [
      for (final v in [about.lifeStage, about.gender, about.ageGroup])
        if (v != null) 'about.${aboutKey(v)}'.tr(),
    ];
    return GroupRow(
      icon: 'user',
      label: 'about.title'.tr(),
      detail: chosen.isEmpty ? 'about.none'.tr() : chosen.join(', '),
      onPressed: () => _open(context, about),
    );
  }

  void _open(BuildContext context, AboutBloc about) {
    var lifeStage = about.lifeStage;
    var gender = about.gender;
    var ageGroup = about.ageGroup;
    showZSheet(
      context,
      title: 'about.title'.tr(),
      builder: (sheetContext, close) => StatefulBuilder(
        builder: (_, setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Txt('about.hint'.tr(), variant: TxtVariant.secondary),
            const SizedBox(height: ZSpace.md),
            AboutFields(
              lifeStage: lifeStage,
              gender: gender,
              ageGroup: ageGroup,
              onLifeStage: (v) => setState(() => lifeStage = v),
              onGender: (v) => setState(() => gender = v),
              onAgeGroup: (v) => setState(() => ageGroup = v),
            ),
            const SizedBox(height: ZSpace.xl),
            // Grey "No changes to save" until an answer is different, as the goals sheet and "My details".
            BigPill(
              key: const ValueKey('about-save'),
              label:
                  (lifeStage == about.lifeStage &&
                              gender == about.gender &&
                              ageGroup == about.ageGroup
                          ? 'records.no_changes'
                          : 'about.save')
                      .tr(),
              enabled:
                  !(lifeStage == about.lifeStage &&
                      gender == about.gender &&
                      ageGroup == about.ageGroup),
              onPressed: () {
                about.set(
                  lifeStage: lifeStage,
                  gender: gender,
                  ageGroup: ageGroup,
                );
                close();
                showToast('about.saved'.tr());
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Privacy → "Export my records" (9 Dec 2026): a sheet with her three files (notes and bleeding, periods, care
/// records) and the way to the PDF report. Each file is made on the phone; the share sheet (or the browser's
/// download) is the only way it leaves. A file with nothing in it says so and does nothing.
class _ExportRow extends StatelessWidget {
  const _ExportRow();

  @override
  Widget build(BuildContext context) => GroupRow(
    // Files that leave by the share sheet (it had the picture of a list, which Records' button has).
    icon: 'share-2',
    label: 'profile.export'.tr(),
    detail: 'profile.export_detail'.tr(),
    onPressed: () => _open(context),
  );

  void _open(BuildContext context) {
    final bloc = context.read<ProfileBloc>();
    final router = GoRouter.of(context);
    var toReport = false;
    showZSheet(
      context,
      title: 'profile.export'.tr(),
      builder: (sheetContext, close) => ListenableBuilder(
        listenable: bloc,
        builder: (_, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Txt('profile.export_lede'.tr(), variant: TxtVariant.secondary),
            const SizedBox(height: ZSpace.md),
            Group(
              children: [
                for (final f in CsvFile.values)
                  GroupRow(
                    key: ValueKey('export-${f.name}'),
                    icon: switch (f) {
                      CsvFile.notes => 'pen-line',
                      CsvFile.periods => 'droplet',
                      CsvFile.care => 'stethoscope',
                    },
                    label: 'profile.export_${f.name}'.tr(),
                    detail: bloc.exporting == f
                        ? 'profile.export_making'.tr()
                        : bloc.exportRows(f) == 0
                        ? 'profile.export_none'.tr()
                        : 'profile.export_${f.name}_detail'.tr(),
                    chevron: false,
                    onPressed: () async {
                      if (bloc.exportRows(f) == 0) return;
                      final done = await bloc.exportCsv(
                        f,
                        'profile.export_${f.name}_title'.tr(),
                      );
                      if (done == null) {
                        showToast('profile.export_failed'.tr(), notice: true);
                      } else if (done == CsvExport.copied) {
                        showToast('profile.export_copied'.tr());
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: ZSpace.md),
            Group(
              children: [
                GroupRow(
                  icon: 'file-text',
                  label: 'profile.export_pdf'.tr(),
                  detail: 'profile.export_pdf_detail'.tr(),
                  onPressed: () {
                    toReport = true;
                    close();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      // The sheet leaves with an animation and then removes the top route: go only once it has gone.
    ).then((_) {
      if (toReport) router.pushNamed(RouteNames.doctor);
    });
  }
}

/// Development builds only: see the first-run flow again while signed in. "From the welcome screen" shows
/// welcome → intro → sign-up (do not submit that form: it would make a real account); "From the first
/// question" walks name → what to record → last period → reminders → ready, and those steps SAVE what is
/// entered to the signed-in account, as they do for a new user (name, the default cycle lengths, a period
/// day if a date is given, the reminder time).
class _ReplayOnboarding extends StatelessWidget {
  const _ReplayOnboarding();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Txt(
        'profile.dev_onboarding'.tr(),
        variant: TxtVariant.caption,
        textAlign: TextAlign.center,
      ),
      Button(
        key: const ValueKey('dev-onboarding-welcome'),
        label: 'profile.dev_onboarding_welcome'.tr(),
        variant: ButtonVariant.text,
        onPressed: () => context.pushNamed(RouteNames.welcome),
      ),
      Button(
        key: const ValueKey('dev-onboarding-questions'),
        label: 'profile.dev_onboarding_questions'.tr(),
        variant: ButtonVariant.text,
        onPressed: () => context.pushNamed(RouteNames.onboardingName),
      ),
    ],
  );
}

/// Design preview only: clear / restore Sam's sample data.
class _SampleDataButton extends StatelessWidget {
  const _SampleDataButton();

  @override
  Widget build(BuildContext context) {
    final cleared = context.select((ProfileBloc b) => b.sampleCleared);
    return Button(
      label: cleared
          ? 'profile.sample_restore'.tr()
          : 'profile.sample_clear'.tr(),
      variant: ButtonVariant.text,
      onPressed: () {
        final restored = context.read<ProfileBloc>().toggleSampleData();
        showToast(
          restored
              ? 'profile.sample_restored'.tr()
              : 'profile.sample_cleared'.tr(),
        );
      },
    );
  }
}
