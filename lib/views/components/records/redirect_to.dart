// RN `<Redirect href=…>` for the record and friends screens: a link that can't be shown (unknown record kind,
// Friends switched off) lands on [to] instead. The jump waits for the first frame (never navigate during build).
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

class RedirectTo extends StatefulWidget {
  const RedirectTo(this.to, {super.key});

  /// A route NAME (RouteNames) that needs no parameters.
  final String to;

  @override
  State<RedirectTo> createState() => _RedirectToState();
}

class _RedirectToState extends State<RedirectTo> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pushNamed(widget.to);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
