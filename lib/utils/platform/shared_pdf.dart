// Share PDF / Print for the doctor summary (port of rn_legacy/components/zeeba/doctor/share.ts, file handling
// only; the PDF itself is built elsewhere and handed over as bytes).
// Native: the bytes go to a temporary file, then the share sheet (share_plus) or the system print dialog
// (printing). Web: the browser's print dialog for the document only (it can "Save as PDF"), as the RN web
// build did; no file is written.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'local_files.dart';
import 'web_share.dart';

// The PDF holds the user's health notes. It is not deleted right after the share sheet closes (an
// AirDrop or "Save to Files" may still be reading it), so the previous one is removed the next time
// a PDF is made, and by `deleteLastSharedPdf` at sign-out.
String? _lastPdfPath;

Future<void> deleteLastSharedPdf() async {
  final paths = [_lastPdfPath, _lastCsvPath];
  _lastPdfPath = null;
  _lastCsvPath = null;
  if (kIsWeb) return;
  for (final path in paths) {
    if (path != null) await deleteFileQuietly(path);
  }
}

// The CSV of her notes is kept and removed the same way as the PDF (see above).
String? _lastCsvPath;

/// Her records as a CSV file, through the share sheet (Save to Files, email to herself…). Nothing is sent
/// anywhere unless she picks where. Web: the browser downloads the file; if it will not, the text goes to the
/// browser's share, else to the clipboard (resolves `copied`). Throws on failure.
Future<TextShareResult> shareRecordsCsv(
  String csv,
  String fileName,
  String title, {
  Rect? sharePositionOrigin,
}) async {
  if (kIsWeb) {
    // The byte-order mark again, so a spreadsheet reads the download as UTF-8.
    if (browserDownloadText('\uFEFF$csv', fileName, 'text/csv;charset=utf-8')) {
      return TextShareResult.shared;
    }
    return shareSummaryText(csv, title);
  }
  final old = _lastCsvPath;
  _lastCsvPath = null;
  if (old != null) await deleteFileQuietly(old);
  // A byte-order mark, so a spreadsheet reads her words as UTF-8 (’ and £ would otherwise come out wrong).
  final bytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(csv)]);
  final path = await writeTempFile(bytes, fileName);
  if (path == null) throw StateError('csv unavailable');
  _lastCsvPath = path;
  final res = await SharePlus.instance.share(
    ShareParams(
      files: [XFile(path, mimeType: 'text/csv', name: fileName)],
      title: title,
      subject: title,
      sharePositionOrigin: sharePositionOrigin,
    ),
  );
  if (res.status == ShareResultStatus.unavailable) {
    throw StateError('sharing unavailable');
  }
  return TextShareResult.shared;
}

/// Saves the PDF and opens the share sheet. [onReady] fires once the file exists (success haptic + toast),
/// before the share sheet opens. Throws on failure (caller shows InlineError). [fileName] ends in `.pdf`.
/// [sharePositionOrigin]: iPad anchor for the share popover (the tapped button's rect), optional.
Future<void> shareSummaryPdf(
  Uint8List bytes,
  String fileName,
  String title,
  VoidCallback onReady, {
  Rect? sharePositionOrigin,
}) async {
  if (kIsWeb) {
    await printSummary(bytes, name: fileName);
    onReady();
    return;
  }
  await deleteLastSharedPdf();
  final path = await writeTempFile(bytes, fileName);
  if (path == null) throw StateError('pdf unavailable');
  _lastPdfPath = path;
  onReady();
  final res = await SharePlus.instance.share(
    ShareParams(
      files: [XFile(path, mimeType: 'application/pdf', name: fileName)],
      title: title,
      subject: title,
      sharePositionOrigin: sharePositionOrigin,
    ),
  );
  if (res.status == ShareResultStatus.unavailable) {
    throw StateError('sharing unavailable');
  }
}

/// System print dialog for the document only. Throws on failure.
Future<void> printSummary(
  Uint8List bytes, {
  String name = 'Zeeba Health summary.pdf',
}) async {
  final ok = await Printing.layoutPdf(onLayout: (_) async => bytes, name: name);
  if (!ok && kIsWeb) throw StateError('print unavailable');
}

enum TextShareResult { shared, copied }

/// The summary as plain text (summaryToText) for a GP practice's online form, a patient portal message
/// or an email to herself. Native: the share sheet (which has Copy). Web: the browser's share, else the
/// clipboard. Resolves `copied` when it went to the clipboard; throws on failure (a cancelled browser share
/// rethrows, like the RN AbortError).
Future<TextShareResult> shareSummaryText(
  String text,
  String title, {
  Rect? sharePositionOrigin,
}) async {
  if (kIsWeb) {
    final shared = await browserShareText(text, title);
    if (shared) return TextShareResult.shared;
    await Clipboard.setData(ClipboardData(text: text));
    return TextShareResult.copied;
  }
  await SharePlus.instance.share(
    ShareParams(
      text: text,
      title: title,
      subject: title,
      sharePositionOrigin: sharePositionOrigin,
    ),
  );
  return TextShareResult.shared;
}
