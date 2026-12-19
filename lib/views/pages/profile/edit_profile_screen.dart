// Port of rn_legacy/app/(tabs)/profile/edit-profile.tsx (state in blocs/edit_profile_bloc.dart).
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../blocs/edit_profile_bloc.dart';
import '../../../blocs/period_tool_bloc.dart';
import '../../../styles/tokens.dart';
import '../../../utils/locator.dart';
import '../../../utils/platform/haptics.dart';
import '../../components/kit/kit.dart';
import '../../components/records/grouped_rows.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => locator<EditProfileBloc>(),
    child: const _EditProfileView(),
  );
}

class _EditProfileView extends StatelessWidget {
  const _EditProfileView();

  Future<void> _save(BuildContext context) async {
    if (await context.read<EditProfileBloc>().save()) {
      Haptics.success();
      showToast('profile.details_saved'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<EditProfileBloc>();
    final periodToolOn = context.select((PeriodToolBloc b) => b.isOn);
    final error = context.select((EditProfileBloc b) => b.error);
    final saving = context.select((EditProfileBloc b) => b.saving);
    final dirty = context.select((EditProfileBloc b) => b.dirty);
    final leaving = context.select((EditProfileBloc b) => b.leaving);
    final asking = context.select((EditProfileBloc b) => b.asking);
    void leave() {
      if (context.canPop()) context.pop();
    }

    // The phone's Back, or a swipe: held while something is changed, and asked about first.
    return PopScope(
      canPop: !dirty || leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || asking) return;
        bloc.requestBack();
      },
      child: _page(
        context,
        bloc: bloc,
        periodToolOn: periodToolOn,
        error: error,
        saving: saving,
        dirty: dirty,
        asking: asking,
        leave: leave,
      ),
    );
  }

  Widget _page(
    BuildContext context, {
    required EditProfileBloc bloc,
    required bool periodToolOn,
    required String error,
    required bool saving,
    required bool dirty,
    required bool asking,
    required VoidCallback leave,
  }) {
    return ScreenLarge(
      grouped: true,
      title: 'profile.my_details'.tr(),
      back: ScreenBack(
        'profile.title'.tr(),
        onPressed: () {
          if (bloc.requestBack()) leave();
        },
      ),
      // The one wide pill of the log pages and the forms, pinned (19 Dec 2026: it was a button with a tick and
      // a shadow under the last card, the only Save on the signed-in pages that looked like that). Grey, and
      // saying why, while nothing is changed: as on a saved record's form.
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error.isNotEmpty) ...[
            InlineError(message: error.tr()),
            const SizedBox(height: ZSpace.xs),
          ],
          BigPill(
            key: const ValueKey('details-save'),
            label: (dirty ? 'profile.save_details' : 'records.no_changes').tr(),
            enabled: dirty,
            loading: saving,
            onPressed: () => _save(context),
          ),
          // Leaving with something changed: the one question sheet, in the one wording.
          AskSheet(
            visible: asking,
            title: 'records.discard_title'.tr(),
            message: 'log.discard_text'.tr(),
            keepLabel: 'records.keep_editing'.tr(),
            onKeep: bloc.keepEditing,
            actLabel: 'records.discard'.tr(),
            onAct: () {
              bloc.discard();
              leave();
            },
          ),
        ],
      ),
      children: [
        FieldGroup(
          children: [
            ZTextField(
              label: 'profile.your_name'.tr(),
              value: bloc.name,
              onChanged: bloc.setName,
              textCapitalization: TextCapitalization.words,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FieldLabel(label: 'profile.dob'.tr(), optional: true),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 10,
                      child: _DigitsField(
                        label: 'profile.day'.tr(),
                        initial: bloc.day,
                        maxLength: 2,
                        onChanged: bloc.setDay,
                      ),
                    ),
                    const SizedBox(width: ZSpace.xs),
                    Expanded(
                      flex: 10,
                      child: _DigitsField(
                        label: 'profile.month'.tr(),
                        initial: bloc.month,
                        maxLength: 2,
                        onChanged: bloc.setMonth,
                      ),
                    ),
                    const SizedBox(width: ZSpace.xs),
                    Expanded(
                      flex: 14,
                      child: _DigitsField(
                        label: 'profile.year'.tr(),
                        initial: bloc.year,
                        maxLength: 4,
                        onChanged: bloc.setYear,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            // Asked only of women who use the period tracker; the saved values are sent unchanged otherwise.
            if (periodToolOn) ...[
              _DigitsField(
                label: 'profile.cycle_label'.tr(),
                hint: 'profile.cycle_hint'.tr(),
                initial: bloc.cycle,
                maxLength: 2,
                onChanged: bloc.setCycle,
                subLabel: false,
              ),
              _DigitsField(
                label: 'profile.period_label'.tr(),
                initial: bloc.period,
                maxLength: 2,
                onChanged: bloc.setPeriod,
                subLabel: false,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// A number box that keeps digits only (RN `v.replace(/\D/g, '')` on every change). The kit text field takes no
/// input formatters, so the field owns its controller and strips anything else as it is typed.
class _DigitsField extends StatefulWidget {
  const _DigitsField({
    required this.label,
    required this.initial,
    required this.maxLength,
    required this.onChanged,
    this.hint,
    this.subLabel = true,
  });
  final String label;
  final String initial;
  final int maxLength;
  final ValueChanged<String> onChanged;
  final String? hint;
  final bool subLabel;

  @override
  State<_DigitsField> createState() => _DigitsFieldState();
}

class _DigitsFieldState extends State<_DigitsField> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits != v) {
      _c.value = TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
    }
    widget.onChanged(digits);
  }

  @override
  Widget build(BuildContext context) => ZTextField(
    label: widget.label,
    hint: widget.hint,
    subLabel: widget.subLabel,
    controller: _c,
    onChanged: _onChanged,
    keyboardType: TextInputType.number,
    maxLength: widget.maxLength,
  );
}
