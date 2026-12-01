// Show on screen (port of rn_legacy/app/(tabs)/doctor/show.tsx) — the same summary model in large, high-contrast
// type (body 20/28, quotes 26/34, ink on white), for handing the phone across the desk. It covers the whole
// screen, tab bar included: like the RN route hosting a full-screen Modal, this route draws its content into the
// root overlay (the tab bar lives in the shell, which a nested tab route can't cover). The screen stays awake while
// it's open. Wren never appears here.
import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../blocs/doctor_bloc.dart';
import '../../../blocs/show_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/page_title.dart';
import '../../components/doctor/document_view.dart';
import '../../components/kit/kit.dart';
import 'questions_screen.dart' show backToDoctor;

class ShowScreen extends StatelessWidget {
  const ShowScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider<DoctorBloc>.value(value: locator<DoctorBloc>()),
      ChangeNotifierProvider<ShowBloc>(create: (_) => locator<ShowBloc>()),
    ],
    child: WebPageTitle(title: 'doctor.title'.tr(), child: const _ShowHost()),
  );
}

/// Keeps the screen awake while open; never throws (no wake lock on some browsers / in tests).
void _keepAwake(bool on) {
  unawaited(
    Future.sync(() => on ? WakelockPlus.enable() : WakelockPlus.disable())
        .catchError((Object _) {}),
  );
}

class _ShowHost extends StatefulWidget {
  const _ShowHost();

  @override
  State<_ShowHost> createState() => _ShowHostState();
}

class _ShowHostState extends State<_ShowHost>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  @override
  void initState() {
    super.initState();
    _keepAwake(true);
    // OverlayPortalController.show must not run during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _portal.show();
      // RN: slide up on phones, no animation on web.
      if (kIsWeb || MediaQuery.disableAnimationsOf(context)) {
        _t.value = 1;
      } else {
        _t.forward();
      }
    });
  }

  @override
  void dispose() {
    _keepAwake(false);
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _portal,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (_) => SlideTransition(
        position: Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _t, curve: Curves.easeOutCubic)),
        child: const _ShowView(),
      ),
      child: const ColoredBox(color: ZColors.surface, child: SizedBox.expand()),
    );
  }
}

class _ShowView extends StatelessWidget {
  const _ShowView();

  @override
  Widget build(BuildContext context) {
    final empty = context.select((DoctorBloc b) => b.doc.empty);
    return ColoredBox(
      color: ZColors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _DoneBar(),
            Expanded(
              child: empty
                  ? EmptyState(message: 'doctor.nothing_to_share'.tr())
                  : const _Document(),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Done bar is a solid strip above the document (never floating over it); a hairline appears under it once
/// the document has scrolled beneath.
class _DoneBar extends StatelessWidget {
  const _DoneBar();

  @override
  Widget build(BuildContext context) {
    final scrolled = context.select((ShowBloc b) => b.scrolled);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ZSpace.md,
        vertical: ZSpace.xs,
      ),
      decoration: BoxDecoration(
        color: ZColors.surface,
        border: Border(
          bottom: BorderSide(
            color: scrolled ? ZColors.hairline : const Color(0x00000000),
          ),
        ),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Button(
          label: 'doctor.done'.tr(),
          icon: 'x',
          variant: ButtonVariant.secondary,
          semanticsLabel: 'doctor.close_show_a11y'.tr(),
          padding: const EdgeInsets.symmetric(horizontal: ZSpace.xl),
          onPressed: () => backToDoctor(context),
        ),
      ),
    );
  }
}

class _Document extends StatelessWidget {
  const _Document();

  @override
  Widget build(BuildContext context) {
    final doc = context.select((DoctorBloc b) => b.doc);
    final pageWidth = math.min(
      MediaQuery.sizeOf(context).width,
      ZLayout.maxContentWidth,
    );
    final show = context.read<ShowBloc>();
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.depth == 0) show.setScrolled(n.metrics.pixels > 2);
        return false;
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: ZSpace.xxxl),
        child: Center(
          child: DocumentView(
            doc: doc,
            variant: DocVariant.large,
            width: pageWidth,
          ),
        ),
      ),
    );
  }
}
