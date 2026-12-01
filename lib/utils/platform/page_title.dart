// Web only: sets the browser tab title while a screen is shown ("Timeline · Zeeba Health"). No-op on phones.
// (port of rn_legacy/lib/usePageTitle.ts). On web, setApplicationSwitcherDescription writes document.title,
// so no dart:html / js interop is needed.
//
// RN ran this on screen focus (useFocusEffect). Call it from the screen's initState / when its tab becomes
// the visible one, or wrap the screen in [PageTitle].
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

void setPageTitle(String title) {
  if (!kIsWeb) return;
  SystemChrome.setApplicationSwitcherDescription(
    ApplicationSwitcherDescription(
      label: '$title · Zeeba Health',
      primaryColor: 0xFF000000,
    ),
  ).catchError((_) {});
}

/// Sets the tab title when first built and again whenever [title] changes.
class WebPageTitle extends StatefulWidget {
  const WebPageTitle({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  State<WebPageTitle> createState() => _PageTitleState();
}

class _PageTitleState extends State<WebPageTitle> {
  @override
  void initState() {
    super.initState();
    setPageTitle(widget.title);
  }

  @override
  void didUpdateWidget(WebPageTitle old) {
    super.didUpdateWidget(old);
    if (old.title != widget.title) setPageTitle(widget.title);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
