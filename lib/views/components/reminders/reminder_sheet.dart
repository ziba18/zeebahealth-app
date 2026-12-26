// The one form for a reminder: add or change a medicine time or an appointment. Built to be the shortest
// possible path: the time is already set (the next round hour), the day is already "Today", so a medicine
// reminder is saved with one tap on Save. No native pickers (as everywhere in the app): chips and a stepper.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/reminders_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../kit/kit.dart';
import '../kit/kit_dates.dart';
import 'reminder_words.dart';

/// Opens the form. [existing] = change that reminder (its kind cannot change); otherwise a new one of [kind].
Future<void> showReminderSheet(
  BuildContext context, {
  ReminderKind kind = ReminderKind.medicine,
  Reminder? existing,
  String label = '',
  String? date,
}) => showZSheet(
  context,
  title:
      (existing != null
              ? 'reminders.edit_title'
              : kind == ReminderKind.medicine
              ? 'reminders.add_medicine'
              : 'reminders.add_appointment')
          .tr(),
  builder: (context, close) => ReminderForm(
    kind: existing?.kind ?? kind,
    existing: existing,
    label: label,
    date: date,
    onDone: close,
  ),
);

class ReminderForm extends StatefulWidget {
  const ReminderForm({
    super.key,
    required this.kind,
    required this.onDone,
    this.existing,
    this.label = '',
    this.date,
  });

  /// What a new one starts with: the medicine or appointment it was opened from.
  final String label;
  final String? date;
  final ReminderKind kind;
  final Reminder? existing;
  final VoidCallback onDone;

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<ReminderForm> {
  final RemindersBloc _bloc = locator<RemindersBloc>();
  late final _label = TextEditingController(
    text: widget.existing?.label ?? widget.label,
  );
  late int _hour, _minute;
  late String _date;
  late ReminderLead _lead;
  bool _pickingDay = false;
  bool _confirmDelete = false;
  bool _saving = false;

  bool get _isAppointment => widget.kind == ReminderKind.appointment;
  String get _time => clock(_hour, _minute);

  @override
  void initState() {
    super.initState();
    final now = _bloc.now;
    final e = widget.existing;
    final c = e == null ? null : parseClock(e.time);
    // New: the next round hour, so "Save" alone already makes sense.
    _hour = c?.hour ?? (now.hour + 1) % 24;
    _minute = c?.minute ?? 0;
    // A new appointment starts on tomorrow: with today, the "1 hour before" alert has usually already passed.
    _date =
        e?.date ??
        widget.date ??
        dayKey(
          _isAppointment ? DateTime(now.year, now.month, now.day + 1) : now,
        );
    _lead = e?.lead ?? ReminderLead.hourBefore;
    final given = e?.date ?? widget.date;
    _pickingDay = given != null && !_isQuickDay(given);
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  String get _today => dayKey(_bloc.now);
  String get _tomorrow {
    final n = _bloc.now;
    return dayKey(DateTime(n.year, n.month, n.day + 1));
  }

  bool _isQuickDay(String d) => d == _today || d == _tomorrow;

  Reminder get _draft => Reminder(
    id: widget.existing?.id ?? 1,
    kind: widget.kind,
    label: _label.text.trim(),
    time: _time,
    date: _isAppointment ? _date : null,
    lead: _lead,
    on: widget.existing?.on ?? true,
  );

  /// An appointment whose alert time is already behind us: say so before she saves.
  String? get _warning {
    if (!_isAppointment) return null;
    final now = _bloc.now;
    if (nextEvent(_draft, now) == null) return 'reminders.warn_past'.tr();
    if (nextAlert(_draft.copyWith(on: true), now) == null) {
      return 'reminders.warn_alert_passed'.tr();
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final e = widget.existing;
    if (e == null) {
      await _bloc.add(
        kind: widget.kind,
        label: _label.text,
        time: _time,
        date: _isAppointment ? _date : null,
        lead: _lead,
      );
    } else {
      await _bloc.update(_draft);
    }
    KitHaptics.selection();
    widget.onDone();
  }

  Future<void> _delete() async {
    await _bloc.remove(widget.existing!.id);
    widget.onDone();
  }

  void _setTime(int h, int m) => setState(() {
    _hour = h;
    _minute = m;
  });

  @override
  Widget build(BuildContext context) {
    final warning = _warning;
    final pastAppointment =
        _isAppointment && nextEvent(_draft, _bloc.now) == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZTextField(
          label:
              (_isAppointment ? 'reminders.who_label' : 'reminders.name_label')
                  .tr(),
          controller: _label,
          optional: true,
          maxLength: 40,
          placeholder:
              (_isAppointment ? 'reminders.who_hint' : 'reminders.name_hint')
                  .tr(),
        ),
        if (_isAppointment) ...[
          const SizedBox(height: ZSpace.lg),
          Txt('reminders.day_label'.tr(), variant: TxtVariant.fieldLabel),
          const SizedBox(height: ZSpace.xs),
          ChipGroup.single(
            semanticsLabel: 'reminders.day_label'.tr(),
            options: [
              ChipOption('today', label: 'reminders.today'.tr()),
              ChipOption('tomorrow', label: 'reminders.tomorrow'.tr()),
              ChipOption(
                'other',
                label: _pickingDay && !_isQuickDay(_date)
                    ? kitFormatDay(_date)
                    : 'reminders.another_day'.tr(),
              ),
            ],
            value: _pickingDay
                ? 'other'
                : _date == _tomorrow
                ? 'tomorrow'
                : 'today',
            onChanged: (v) => setState(() {
              _pickingDay = v == 'other';
              if (v == 'today') _date = _today;
              if (v == 'tomorrow') _date = _tomorrow;
            }),
          ),
          if (_pickingDay) ...[
            const SizedBox(height: ZSpace.sm),
            DayChooser(
              value: _date,
              min: _today,
              max: dayKey(DateTime(_bloc.now.year + 2, 12, 31)),
              onChanged: (d) => setState(() => _date = d),
            ),
          ],
        ],
        const SizedBox(height: ZSpace.lg),
        Txt(
          (_isAppointment
                  ? 'reminders.time_label_appt'
                  : 'reminders.time_label')
              .tr(),
          variant: TxtVariant.fieldLabel,
        ),
        const SizedBox(height: ZSpace.xs),
        if (!_isAppointment) ...[
          ChipGroup.single(
            semanticsLabel: 'reminders.time_label'.tr(),
            options: [
              ChipOption('08:00', label: 'reminders.morning'.tr()),
              ChipOption('13:00', label: 'reminders.midday'.tr()),
              ChipOption('20:00', label: 'reminders.evening'.tr()),
              ChipOption('22:00', label: 'reminders.bedtime'.tr()),
            ],
            value: const ['08:00', '13:00', '20:00', '22:00'].contains(_time)
                ? _time
                : null,
            onChanged: (v) {
              final c = v == null ? null : parseClock(v);
              if (c != null) _setTime(c.hour, c.minute);
            },
          ),
          const SizedBox(height: ZSpace.sm),
        ],
        TimeStepper(hour: _hour, minute: _minute, onChanged: _setTime),
        if (_isAppointment) ...[
          const SizedBox(height: ZSpace.lg),
          Txt('reminders.lead_label'.tr(), variant: TxtVariant.fieldLabel),
          const SizedBox(height: ZSpace.xs),
          ChipGroup.single(
            semanticsLabel: 'reminders.lead_label'.tr(),
            options: [
              for (final l in ReminderLead.values)
                ChipOption(l.name, label: reminderLeadLabel(l)),
            ],
            value: _lead.name,
            onChanged: (v) => setState(
              () => _lead = ReminderLead.values.firstWhere(
                (l) => l.name == v,
                orElse: () => _lead,
              ),
            ),
          ),
        ],
        if (warning != null) ...[
          const SizedBox(height: ZSpace.sm),
          Txt(warning, variant: TxtVariant.caption, color: ZColors.ink2),
        ],
        const SizedBox(height: ZSpace.xl),
        BigPill(
          label: 'reminders.save'.tr(),
          onPressed: _save,
          loading: _saving,
          enabled: !pastAppointment,
        ),
        if (widget.existing != null) ...[
          const SizedBox(height: ZSpace.xs),
          Button(
            label:
                (_confirmDelete
                        ? 'reminders.delete_confirm'
                        : 'reminders.delete')
                    .tr(),
            variant: ButtonVariant.destructive,
            onPressed: () => _confirmDelete
                ? _delete()
                : setState(() => _confirmDelete = true),
          ),
        ],
      ],
    );
  }
}

/// 14 : 30 with a minus and a plus on each side. Hours wrap at midnight; minutes move in fives.
class TimeStepper extends StatelessWidget {
  const TimeStepper({
    super.key,
    required this.hour,
    required this.minute,
    required this.onChanged,
  });
  final int hour, minute;
  final void Function(int hour, int minute) onChanged;

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    // Off-grid minutes (an older value such as 14:32) snap to the grid on the first press.
    int stepMinute(int by) =>
        ((((minute / 5).round() + by) * 5) % 60 + 60) % 60;
    return Semantics(
      container: true,
      label: 'reminders.time_a11y'.tr(namedArgs: {'time': clock(hour, minute)}),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: ZSpace.sm,
          horizontal: ZSpace.xs,
        ),
        decoration: BoxDecoration(
          color: ZColors.sunken,
          borderRadius: BorderRadius.circular(ZRadii.tile),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Step('minus', 'reminders.hour_down'.tr(), () {
                onChanged((hour + 23) % 24, minute);
              }),
              _Digits(two(hour)),
              _Step('plus', 'reminders.hour_up'.tr(), () {
                onChanged((hour + 1) % 24, minute);
              }),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ZSpace.xs),
                child: Txt(':', variant: TxtVariant.metric),
              ),
              _Step('minus', 'reminders.minute_down'.tr(), () {
                onChanged(hour, stepMinute(-1));
              }),
              _Digits(two(minute)),
              _Step('plus', 'reminders.minute_up'.tr(), () {
                onChanged(hour, stepMinute(1));
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _Digits extends StatelessWidget {
  const _Digits(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 56,
    child: ExcludeSemantics(
      child: Txt(text, variant: TxtVariant.metric, textAlign: TextAlign.center),
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step(this.icon, this.label, this.onPressed);
  final String icon, label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSpring(
    semanticsLabel: label,
    onPressed: () {
      KitHaptics.selection();
      onPressed();
    },
    child: Container(
      width: 44,
      height: 44,
      // The kit's round grey button (it was white with an outline).
      decoration: BoxDecoration(
        color: OnGrey.of(context) ? ZColors.surface : ZColors.sunken,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: ZIcon(icon, size: 20, color: ZColors.accent),
    ),
  );
}
