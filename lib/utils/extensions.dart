// Small helpers shared by views.
import 'package:flutter/widgets.dart';

extension ContextSize on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  EdgeInsets get safePadding => MediaQuery.paddingOf(this);
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}
