// The doctor report as a PDF / print job (port of the PDF half of rn_legacy/components/zeeba/doctor/share.ts).
// The page is the SAME HTML the RN app printed (summaryToHtml, byte-identical to RN), so it looks the same:
//   iOS / Android  printing's convertHtml renders that HTML in the platform WebView (WKWebView / Android WebView),
//                  exactly what expo-print did, into A4 PDF bytes. shared_pdf.dart then saves + shares or prints
//                  them (it owns the temporary file and deletes the last one).
//   web            no PDF bytes are made: like the RN web build, the document HTML is printed from a hidden
//                  iframe, and the browser's print window can "Save as PDF" (printing has no HTML renderer on
//                  web, and printing the PDF bytes would need a second, different layout).
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:printing/printing.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import 'doctor_print_web.dart';
import 'shared_pdf.dart' as shared;

/// A4 in pt.
const _a4W = 595.0, _a4H = 842.0;

// iOS ignores @page margins when rendering HTML to PDF; it takes them here instead (≈14 mm / 12 mm), as
// expo-print did. Android's WebView print honours the @page margins in the HTML, so it gets none here.
const _iosMargins = (top: 40.0, bottom: 34.0, left: 40.0, right: 40.0);

/// File name of the shared PDF.
const doctorPdfFileName = 'Zeeba Health summary.pdf';

/// Share / print / text for the doctor report. One instance (GetIt singleton, see locator/doctor_blocs.dart);
/// tests swap in a fake.
class DoctorPdf {
  const DoctorPdf();

  /// The report as A4 PDF bytes (iOS / Android). Throws where the platform can't render HTML (web).
  Future<Uint8List> build(DoctorDoc doc) async {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final format = PdfPageFormat(
      _a4W,
      _a4H,
      marginTop: ios ? _iosMargins.top : 0,
      marginBottom: ios ? _iosMargins.bottom : 0,
      marginLeft: ios ? _iosMargins.left : 0,
      marginRight: ios ? _iosMargins.right : 0,
    );
    // convertHtml is marked deprecated by the package (it isn't on every platform), but on iOS and Android it is
    // the only way to print the same HTML as the RN app; the pure-Dart `pdf` route would be a second layout.
    // ignore: deprecated_member_use
    return Printing.convertHtml(html: summaryToHtml(doc), format: format);
  }

  /// Make the PDF and open the share sheet (web: the print window). [onReady] fires once the file exists
  /// (success haptic + toast), before the share sheet opens. Throws on failure.
  Future<void> share(
    DoctorDoc doc,
    String title,
    VoidCallback onReady, {
    Rect? sharePositionOrigin,
  }) async {
    if (kIsWeb) {
      if (!printHtmlOnWeb(summaryToHtml(doc))) {
        throw StateError('print unavailable');
      }
      onReady();
      return;
    }
    final bytes = await build(doc);
    await shared.shareSummaryPdf(
      bytes,
      doctorPdfFileName,
      title,
      onReady,
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  /// System print dialog for the document only. Throws on failure.
  Future<void> print(DoctorDoc doc) async {
    if (kIsWeb) {
      if (!printHtmlOnWeb(summaryToHtml(doc))) {
        throw StateError('print unavailable');
      }
      return;
    }
    final bytes = await build(doc);
    await shared.printSummary(bytes, name: doctorPdfFileName);
  }

  /// The summary as plain text (summaryToText): share sheet on phones, browser share or clipboard on web.
  Future<shared.TextShareResult> shareText(
    DoctorDoc doc, {
    Rect? sharePositionOrigin,
  }) => shared.shareSummaryText(
    summaryToText(doc),
    doc.title,
    sharePositionOrigin: sharePositionOrigin,
  );
}
