// App-wide (singleton in the locator). Port of rn_legacy/lib/captureStore.ts.
//
// One capture sheet for the whole app, mounted by the tab shell (owned by the Today / capture work). Any
// screen opens it with `context.read<CaptureBloc>().openCapture(...)`: Today hero + starter chips, Timeline
// "+", the DaySheet's "Add a note for this day" (with `date`), and "Add more" links.
import 'package:flutter/scheduler.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

enum CaptureMode { speak, type }

/// What she came to log, when the button she pressed already says it (the period tracker's "Log this day", a
/// button on the home-screen widget). The log pages then open with that row ticked, on the page that asks
/// about it, in place of the first page. Back still goes to the first page.
enum LogStart { pain, bleeding, path, note }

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

  /// See [LogStart]. Null: the first page, "what to log".
  final LogStart? start;

  const CaptureOptions({
    this.date,
    this.tag,
    this.mode,
    this.startRecording = false,
    this.words,
    this.start,
  });
}

class CaptureBloc extends BaseBloc {
  CaptureBloc(super.dataManager);

  bool open = false;
  CaptureOptions options = const CaptureOptions();

  /// The pages have stepped aside for a form opened from them (the log's "Something else"), with everything
  /// on them kept. [resumeCapture] brings the same pages back; [closeCapture] lets them go.
  bool suspended = false;

  /// The pages are back from [suspended]: the same pages as she left them, not a new log.
  bool resuming = false;

  void openCapture([CaptureOptions options = const CaptureOptions()]) {
    open = true;
    suspended = false;
    resuming = false;
    this.options = options;
    notify();
  }

  Duration _closedFrame = Duration.zero;
  DateTime? _closedAt;

  /// The log pages have only just gone. The second tap of a quick double tap on Save lands on the + under it and
  /// opened an empty log, as if nothing had been saved (a test on 26 Dec 2026): that tap is not for the +.
  bool get justClosed {
    final at = _closedAt;
    if (at == null) return false;
    const window = Duration(milliseconds: 400);
    final frames = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    return DateTime.now().difference(at) < window &&
        frames - _closedFrame < window;
  }

  void closeCapture() {
    _closedAt = DateTime.now();
    _closedFrame = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    open = false;
    suspended = false;
    resuming = false;
    options = const CaptureOptions();
    notify();
  }

  /// Out of the way, nothing saved and nothing thrown away. (19 Dec 2026, two testers: "Something else" used
  /// to save what was ticked on the way to the form, so a pain number or a bleeding day went on her record
  /// without her pressing Save.)
  void suspendCapture() {
    if (!open) return;
    open = false;
    suspended = true;
    notify();
  }

  /// The pages that stepped aside come back as she left them. False when none had.
  bool resumeCapture() {
    if (!suspended) return false;
    suspended = false;
    resuming = true;
    open = true;
    notify();
    return true;
  }
}
