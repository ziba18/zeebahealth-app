// Port of rn_legacy/components/zeeba/PrivacyCover.tsx.
//
// Plain cover over the whole app while it is not the active app, so the iOS app-switcher snapshot
// (and Control Centre / notification peeks) never shows symptom notes.
//
// With app lock on (Profile), the same cover stays up on launch and after every trip to the
// background until Face ID, Touch ID or the passcode succeeds. Only for a signed-in session: the
// sign-in screens hold nothing private.
//
// Use: wrap the navigator once (MaterialAppChild): `PrivacyCover(child: navigator)`. Web: passes the child
// through untouched (no app switcher snapshot to hide, no device lock).
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../blocs/user_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/platform/app_lock.dart';

class PrivacyCover extends StatelessWidget {
  const PrivacyCover({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return child;
    return Stack(fit: StackFit.expand, children: [child, const _Cover()]);
  }
}

class _Cover extends StatefulWidget {
  const _Cover();

  @override
  State<_Cover> createState() => _CoverState();
}

class _CoverState extends State<_Cover> {
  late final AppLifecycleListener _lifecycle;
  bool _covered = false;
  bool _locked = false;
  bool _prompting = false;

  @override
  void initState() {
    super.initState();
    // Read the saved choice once; a cold start with the lock on begins locked.
    unawaited(
      isAppLockOn().then((on) {
        if (on && mounted) setState(() => _locked = true);
      }),
    );
    appLockOn.addListener(_onLockChoice);
    final state = WidgetsBinding.instance.lifecycleState;
    _covered = state != null && state != AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(onStateChange: _onState);
  }

  void _onLockChoice() => setState(() {});

  void _onState(AppLifecycleState state) {
    setState(() {
      _covered = state != AppLifecycleState.resumed;
      // 'inactive' is also what the Face ID sheet itself causes, so only a real trip to the background locks.
      if ((state == AppLifecycleState.hidden ||
              state == AppLifecycleState.paused) &&
          appLockOn.value) {
        _locked = true;
      }
    });
    _maybePrompt();
  }

  Future<void> _prompt() async {
    if (_prompting) return;
    _prompting = true;
    final ok = await unlockWithDevice();
    _prompting = false;
    if (ok && mounted) setState(() => _locked = false);
  }

  bool get _mustUnlock =>
      _locked && appLockOn.value && context.read<UserBloc>().session != null;

  void _maybePrompt() {
    if (_mustUnlock && !_covered) unawaited(_prompt());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    appLockOn.removeListener(_onLockChoice);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = context.select((UserBloc b) => b.session != null);
    final mustUnlock = _locked && appLockOn.value && signedIn;
    if (mustUnlock && !_covered) {
      // Same as the RN effect on [mustUnlock, covered]: ask as soon as the cover is up and the app is active.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _maybePrompt();
      });
    }
    if (!_covered && !mustUnlock) return const SizedBox.shrink();

    final cover = ColoredBox(
      color: ZColors.canvas,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'privacy.name'.tr(),
              style: ZFont.semibold.copyWith(
                fontSize: 22,
                color: ZColors.ink,
                decoration: TextDecoration.none,
              ),
              textAlign: TextAlign.center,
            ),
            if (mustUnlock && !_covered) ...[
              const SizedBox(height: ZSpace.xl),
              _UnlockButton(onPressed: _prompt),
            ],
          ],
        ),
      ),
    );
    if (!mustUnlock) {
      return IgnorePointer(child: ExcludeSemantics(child: cover));
    } // The opaque ColoredBox takes every touch, so nothing behind it can be used while locked.
    return BlockSemantics(child: cover);
  }
}

/// The kit's primary button look (ink pill, 50 high), kept local so the shell does not wait on the kit.
class _UnlockButton extends StatefulWidget {
  const _UnlockButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  State<_UnlockButton> createState() => _UnlockButtonState();
}

class _UnlockButtonState extends State<_UnlockButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'privacy.unlock'.tr(),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onPressed,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: 200,
            minHeight: ZHeights.primary,
          ),
          padding: const EdgeInsets.symmetric(horizontal: ZSpace.xl),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _pressed ? ZColors.accentPressed : ZColors.accent,
            borderRadius: BorderRadius.circular(ZRadii.pill),
          ),
          child: Text(
            'privacy.unlock'.tr(),
            style: ZType.headline.copyWith(
              color: ZColors.onAccent,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}
