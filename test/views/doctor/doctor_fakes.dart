// Fakes for the For my doctor tests: a DoctorPdf that records calls instead of rendering, and a MilestonesBloc
// that counts reportShared().
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';
import 'package:zeebahealth/blocs/milestones_bloc.dart';
import 'package:zeebahealth/blocs/path_bloc.dart';
import 'package:zeebahealth/blocs/records_bloc.dart';
import 'package:zeebahealth/blocs/user_bloc.dart';
import 'package:zeebahealth/utils/locator.dart';
import 'package:zeebahealth/utils/platform/doctor_pdf.dart';
import 'package:zeebahealth/utils/platform/shared_pdf.dart';

import '../../support/app_harness.dart';

class FakeDoctorPdf extends DoctorPdf {
  int shares = 0;
  int prints = 0;
  int texts = 0;
  DoctorDoc? lastDoc;
  Object? shareError;
  TextShareResult textResult = TextShareResult.copied;
  Object? textError;

  @override
  Future<void> share(
    DoctorDoc doc,
    String title,
    VoidCallback onReady, {
    Rect? sharePositionOrigin,
  }) async {
    shares++;
    lastDoc = doc;
    if (shareError != null) throw shareError!;
    onReady();
  }

  @override
  Future<void> print(DoctorDoc doc) async {
    prints++;
    lastDoc = doc;
  }

  @override
  Future<TextShareResult> shareText(
    DoctorDoc doc, {
    Rect? sharePositionOrigin,
  }) async {
    texts++;
    lastDoc = doc;
    if (textError != null) throw textError!;
    return textResult;
  }
}

class SpyMilestones extends MilestonesBloc {
  SpyMilestones(super.dataManager, super.records, super.user);
  int shared = 0;

  @override
  void reportShared() => shared++;
}

/// Sam's seed plus one note that touches the private "Sex & intimacy" section (the seed has none), so the
/// sensitive-section rules can be checked.
Buckets seedWithSensitive() {
  final b = sampleBuckets();
  b.symptom.last.data
    ..impacts = [...?b.symptom.last.data.impacts, 'Sex']
    ..bleedingAfterSex = true;
  return b;
}

/// Preview mode (today pinned to 2026-09-24, Sam's seed) with the fakes registered. [seed] false = no records.
Future<({FakeDoctorPdf pdf, SpyMilestones milestones})> setUpDoctor({
  bool seed = true,
}) async {
  await setUpTestApp(preview: true);
  final pdf = FakeDoctorPdf();
  locator
    ..unregister<DoctorPdf>()
    ..registerSingleton<DoctorPdf>(pdf);
  final spy = SpyMilestones(
    locator(),
    locator<RecordsBloc>(),
    locator<UserBloc>(),
  );
  locator
    ..unregister<MilestonesBloc>()
    ..registerSingleton<MilestonesBloc>(spy);
  locator<RecordsBloc>()
    ..records = seed ? seedWithSensitive() : const Buckets()
    ..loadedFor = 'preview-sam';
  // The preview's made-up daily answers are in the report too: without them, nothing at all is recorded.
  if (!seed) await locator<PathBloc>().clear();
  return (pdf: pdf, milestones: spy);
}
