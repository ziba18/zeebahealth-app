// Port of rn_legacy/components/zeeba/onboarding/Scaffold.tsx.
// The frame every first-run screen shares: a top bar (Back on the left), the content, and a bottom bar that
// never scrolls away, so the main button is always in the same place and always reachable.
// When the keyboard opens (name question) the bottom bar rides up with it.
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../auth/auth_warmer.dart';
import '../kit/kit.dart' hide BigButton;
import 'backdrop.dart';

/// Main buttons on these screens are 56 tall (the audience needs big targets); plain ones 48.
const double flowBig = 56;
const double flowPlain = 48;

/// The height left for a screen once the status bar and the home indicator are taken off. Layout choices
/// ("is this a short phone?") use this, not the raw window height: an iPhone 15 is 852 tall but only about
/// 760 of that is ours. (RN `useUsableHeight`.)
double usableHeight(BuildContext context) {
  final h = MediaQuery.sizeOf(context).height;
  final p = MediaQuery.paddingOf(context);
  return h - p.top - p.bottom;
}

/// The kit Button at first-run size (RN `BigButton` in Scaffold.tsx; renamed because the kit already exports a
/// legacy `BigButton`). `variant: text` is the plain alternative under a main button.
class FlowButton extends StatelessWidget {
  const FlowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.disabled = false,
    this.loading = false,
    this.semanticsLabel,
    this.semanticsHint,
    this.small = false,
    this.alignStart = false,
  });

  final String label;
  final VoidCallback onPressed;
  final ButtonVariant variant;
  final IconName? icon;
  final bool disabled;
  final bool loading;
  final String? semanticsLabel;
  final String? semanticsHint;

  /// Plain variant only: a quieter 15 pt label, for two links side by side.
  final bool small;

  /// Sits at the start instead of filling the row (RN `alignSelf: 'flex-start'`).
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    final big =
        variant == ButtonVariant.primary || variant == ButtonVariant.secondary;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: big ? flowBig : flowPlain),
      child: Button(
        label: label,
        small: small,
        onPressed: onPressed,
        variant: variant,
        icon: icon,
        disabled: disabled,
        loading: loading,
        semanticsLabel: semanticsLabel,
        semanticsHint: semanticsHint,
        alignStart: alignStart,
      ),
    );
  }
}

/// "‹ Back": a word as well as an arrow, on a soft pill, 48 tall.
class FlowBackButton extends StatelessWidget {
  const FlowBackButton({super.key, this.label, this.onPressed});
  final String? label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final text = label ?? 'auth.back'.tr();
    return PressScale(
      haptic: PressHaptic.none,
      semanticsLabel: label == null
          ? 'auth.go_back'.tr()
          : 'auth.back_to'.tr(namedArgs: {'label': text}),
      onPressed:
          onPressed ??
          () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.pushNamed(RouteNames.welcome);
            }
          },
      child: Container(
        height: flowPlain,
        padding: const EdgeInsets.only(left: ZSpace.xs, right: ZSpace.md),
        decoration: BoxDecoration(
          color: ZColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: ZColors.hairline, width: 0.5),
          boxShadow: const [
            BoxShadow(
              offset: Offset(0, 1),
              blurRadius: 2,
              color: Color(0x0D000000),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZIcon('chevron-left', size: 22, color: ZColors.ink),
            const SizedBox(width: 2),
            Txt(
              text,
              style: ZFont.semibold.copyWith(
                fontSize: 16,
                height: 21 / 16,
                color: ZColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Back as a round button, for the bottom bar of a question screen: it sits to the left of the main button, so
/// going back and going on are always in the same two places, within reach of a thumb. (The pattern of
/// MyFitnessPal's sign-up questions.)
class FlowBackCircle extends StatelessWidget {
  const FlowBackCircle({super.key, this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => PressScale(
    haptic: PressHaptic.none,
    semanticsLabel: 'auth.go_back'.tr(),
    onPressed:
        onPressed ??
        () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.pushNamed(RouteNames.welcome);
          }
        },
    child: Container(
      width: flowPlain,
      height: flowPlain,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ZColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: ZColors.hairline, width: 0.5),
      ),
      child: ZIcon('arrow-left', size: 22, color: ZColors.ink),
    ),
  );
}

/// [top]: what sits in the top bar after Back (the progress bar on question screens).
/// [right]: the top-right corner ("Skip", or "2 of 4").
/// [footer]: pinned to the bottom, above the keyboard when it is open.
/// `scroll: false`: the content fills the space instead (welcome, celebration).
class FlowScreen extends StatelessWidget {
  const FlowScreen({
    super.key,
    this.back = false,
    this.backLabel,
    this.onBack,
    this.top,
    this.right,
    required this.child,
    this.footer,
    this.glow = GlowStrength.soft,
    this.noGlow = false,
    this.scroll = true,
    this.contentPadding,
    this.footerMinHeight,
    this.canPop = true,
  });

  final bool back;
  final String? backLabel;
  final VoidCallback? onBack;
  final Widget? top;
  final Widget? right;
  final Widget child;

  /// The pinned bottom bar's children, stacked (gap 4).
  final List<Widget>? footer;
  final GlowStrength glow;
  final bool noGlow;
  final bool scroll;

  /// Overrides the content column's vertical padding (RN `contentStyle`).
  final EdgeInsets? contentPadding;

  /// RN `footerStyle: { minHeight }`.
  final double? footerMinHeight;

  /// False on steps that must not be swiped or backed away from (RN `gestureEnabled: false`).
  final bool canPop;

  static const _hPad = ZLayout.gutter + ZSpace.xxs;

  /// Full width up to the content width, centred (RN `styles.column`). [fill]: also take the full height.
  Widget _column(Widget child, {bool fill = false}) => LayoutBuilder(
    builder: (context, c) => Align(
      alignment: Alignment.topCenter,
      heightFactor: fill ? null : 1,
      child: SizedBox(
        width: c.maxWidth < ZLayout.maxContentWidth
            ? c.maxWidth
            : ZLayout.maxContentWidth,
        height: fill ? c.maxHeight : null,
        child: child,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final hasBar = back || top != null || right != null;
    // A scrolling screen fades its content out just above the bottom bar; a still screen lets the glow show through.
    final solidFooter = scroll && footer != null;

    final bar = hasBar
        ? _column(
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: ZLayout.gutter,
                  right: ZLayout.gutter,
                  top: ZSpace.xxs,
                ),
                child: Row(
                  children: [
                    if (back) ...[
                      FlowBackButton(label: backLabel, onPressed: onBack),
                      const SizedBox(width: ZSpace.sm),
                    ],
                    Expanded(child: top ?? const SizedBox.shrink()),
                    if (right != null) ...[
                      const SizedBox(width: ZSpace.sm),
                      right!,
                    ],
                  ],
                ),
              ),
            ),
          )
        : null;

    final Widget content;
    if (scroll) {
      final pad =
          contentPadding ??
          EdgeInsets.only(
            top: hasBar ? ZSpace.xs : ZSpace.xl,
            bottom: ZSpace.xl,
          );
      content = Expanded(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
              left: _hPad,
              right: _hPad,
              top: pad.top,
              bottom: pad.bottom,
            ),
            child: _column(
              ConstrainedBox(
                // RN flexGrow: 1 on the content container.
                constraints: BoxConstraints(
                  minHeight: (c.maxHeight - pad.top - pad.bottom).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [child],
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      content = Expanded(
        child: _column(
          Padding(
            padding: EdgeInsets.only(
              left: _hPad,
              right: _hPad,
              top: contentPadding?.top ?? 0,
              bottom: contentPadding?.bottom ?? 0,
            ),
            child: child,
          ),
          fill: true,
        ),
      );
    }

    final footerBox = footer == null
        ? SizedBox(height: insets.bottom)
        : Stack(
            clipBehavior: Clip.none,
            children: [
              if (solidFooter)
                Positioned(
                  left: 0,
                  right: 0,
                  top: -28,
                  height: 28,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            ZColors.canvas.withValues(alpha: 0),
                            ZColors.canvas,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              Container(
                color: solidFooter ? ZColors.canvas : null,
                child: _column(
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: footerMinHeight ?? 0,
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: _hPad,
                        right: _hPad,
                        top: ZSpace.xs,
                        bottom: keyboardOpen
                            ? ZSpace.sm
                            : (insets.bottom > ZSpace.md
                                  ? insets.bottom
                                  : ZSpace.md),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < footer!.length; i++) ...[
                            if (i > 0) const SizedBox(height: ZSpace.xxs),
                            footer![i],
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );

    return AuthWarmer(
      child: PopScope(
        canPop: canPop,
        child: Scaffold(
          backgroundColor: ZColors.canvas,
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              // The drifting pink and peach glows belong to the dark palette only. The light look is a plain
              // white page (owner, 23 Nov 2026; 18 Dec 2026: "I hate the colors we have"), and the rest of the
              // app went white on 18 Dec while every first-run page still glowed pink.
              if (!noGlow && ZTheme.dark) GlowBackdrop(strength: glow),
              Padding(
                padding: EdgeInsets.only(top: insets.top),
                child: Column(children: [?bar, content, footerBox]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Content of a still (`scroll: false`) screen: centred in the space it has, and scrollable only when it does
/// not fit (very short windows, very large text), so nothing is ever cut off.
class FillOrScroll extends StatelessWidget {
  const FillOrScroll({super.key, required this.builder});

  /// Builds the content with the height available (for sizing the picture).
  final Widget Function(BuildContext context, double height) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: c.maxHeight,
          minWidth: c.maxWidth,
        ),
        child: Center(child: builder(context, c.maxHeight)),
      ),
    ),
  );
}
