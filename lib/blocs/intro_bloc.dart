// Page bloc for the three intro pages (rn_legacy/app/(auth)/intro.tsx): which page is showing.
import 'package:zeeba_shared/zeeba_shared.dart';

class IntroBloc extends BaseBloc {
  IntroBloc(super.dataManager);

  static const pageCount = 3;
  int page = 0;

  bool get last => page == pageCount - 1;

  void next() {
    if (last) return;
    page++;
    notify();
  }

  /// Steps back a page. False on the first page (the view leaves the screen).
  bool back() {
    if (page == 0) return false;
    page--;
    notify();
    return true;
  }
}
