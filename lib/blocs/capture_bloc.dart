// App-wide (singleton in the locator). Port of rn_legacy/lib/captureStore.ts.
//
// One capture sheet for the whole app, mounted by the tab shell (owned by the Today / capture work). Any
// screen opens it with `context.read<CaptureBloc>().openCapture(...)`: Today hero + starter chips, Timeline
// "+", the DaySheet's "Add a note for this day" (with `date`), and "Add more" links.
import 'package:zeeba_shared/zeeba_shared.dart';

enum CaptureMode { speak, type }

class CaptureOptions {
  /// Date key the note is about (YYYY-MM-DD). Defaults to todayKey().
  final String? date;

  /// Hidden starter-chip tag ('Pain today' | 'Something new' | 'Just a quick note'); never shown as Sam's words.
  final String? tag;

  /// 'speak' (default) or 'type'.
  final CaptureMode? mode;

  /// Start recording immediately (Today mic). Ignored where voice is unavailable.
  final bool startRecording;

  /// Sam's words to start from (Today chat → "Save as a note"). She can still edit them.
  final String? words;

  const CaptureOptions({
    this.date,
    this.tag,
    this.mode,
    this.startRecording = false,
    this.words,
  });
}

class CaptureBloc extends BaseBloc {
  CaptureBloc(super.dataManager);

  bool open = false;
  CaptureOptions options = const CaptureOptions();

  void openCapture([CaptureOptions options = const CaptureOptions()]) {
    open = true;
    this.options = options;
    notify();
  }

  void closeCapture() {
    open = false;
    options = const CaptureOptions();
    notify();
  }
}
