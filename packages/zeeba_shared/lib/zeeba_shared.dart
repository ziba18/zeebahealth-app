/// Zeeba Health shared layer: models, network, DataManager, base Bloc, domain logic.
library;

export 'src/bloc/bloc.dart';
export 'src/cache/hive_box_manager.dart';
export 'src/cache/hive_store.dart';
export 'src/cache/offline_cache.dart';
export 'src/cache/outbox.dart';
export 'src/cache/storage_keys.dart';
export 'src/data_manager/data_manager.dart';
export 'src/env.dart';
export 'src/models/profile.dart';
export 'src/models/records.dart';
export 'src/network/api_client.dart';
export 'src/network/api_error.dart';
export 'src/network/token_store.dart';
export 'src/preview/path_seed.dart';
export 'src/preview/seed.dart';

// domain/ exports are added as the domain files land (see docs/FLUTTER_PORTING.md).
// Domain (pure Dart). algorithms/date_helpers.dart is internal to algorithms/ (its names clash with records/).
export 'src/domain/algorithms/cycle_phase.dart';
export 'src/domain/algorithms/cycle_phase_log.dart';
export 'src/domain/algorithms/cycle_prediction.dart';
export 'src/domain/js.dart';
export 'src/domain/records/body_map_data.dart';
export 'src/domain/records/charts.dart';
export 'src/domain/records/counts.dart';
export 'src/domain/records/dashboards.dart';
export 'src/domain/records/dates.dart';
export 'src/domain/records/fields.dart';
export 'src/domain/records/format.dart';
export 'src/domain/records/patterns.dart';
export 'src/domain/records/record_kinds.dart';
export 'src/domain/records/records_csv.dart';
export 'src/domain/records/summary.dart';
export 'src/domain/urgent/urgent_wording.dart';
export 'src/domain/auth_routing.dart';
export 'src/domain/capture/draft.dart';
export 'src/domain/capture/holistic.dart';
export 'src/domain/capture/infer.dart';
export 'src/domain/capture/save_moment.dart';
export 'src/domain/chat_payload.dart';
export 'src/domain/doctor/doctor_doc.dart';
export 'src/domain/focus.dart';
export 'src/domain/human_name.dart';
export 'src/domain/learn/pages.dart';
export 'src/domain/milestones.dart';
export 'src/domain/path/next_period.dart';
export 'src/domain/path/path_patterns.dart';
export 'src/domain/path/path_plan.dart';
export 'src/domain/path/path_questions.dart';
export 'src/domain/period/day_log.dart';
export 'src/domain/period/periods.dart';
export 'src/domain/reminder_times.dart';
export 'src/domain/timeline/feed.dart';
export 'src/domain/timeline/session.dart';
export 'src/domain/reminders.dart';
export 'src/domain/tour.dart';
