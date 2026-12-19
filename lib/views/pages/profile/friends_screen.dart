// Port of rn_legacy/app/(tabs)/profile/friends.tsx (state in blocs/friends_bloc.dart).
// Friends is off for launch (`friendsEnabled`, utils/config.dart); a stray link lands back on Profile.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

import '../../../blocs/friends_bloc.dart';
import '../../../router/routes.dart';
import '../../../styles/tokens.dart';
import '../../../utils/config.dart';
import '../../../utils/locator.dart';
import '../../components/kit/kit.dart';
import '../../components/records/grouped_rows.dart';
import '../../components/records/redirect_to.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!friendsEnabled) return const RedirectTo(RouteNames.profile);
    return ChangeNotifierProvider(
      create: (_) => locator<FriendsBloc>(),
      child: const _FriendsView(),
    );
  }
}

class _FriendsView extends StatefulWidget {
  const _FriendsView();

  @override
  State<_FriendsView> createState() => _FriendsViewState();
}

class _FriendsViewState extends State<_FriendsView> {
  @override
  void initState() {
    super.initState();
    // RN loaded on focus; here once the page opens (never notify during build).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FriendsBloc>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<FriendsBloc>();
    final loading = context.select((FriendsBloc b) => b.isLoading);
    final loadError = context.select((FriendsBloc b) => b.loadError);
    final pending = context.select((FriendsBloc b) => b.pending);
    final friends = context.select((FriendsBloc b) => b.friends);
    return ScreenLarge(
      grouped: true,
      title: 'profile.friends'.tr(),
      // Friends is switched off (lib/features), so this page is not reached: left in its older frame, whose
      // sentence under the title has the page's whole width.
      logHead: false,
      back: ScreenBack('profile.title'.tr()),
      subtitle: 'profile.friends_subtitle'.tr(),
      children: [
        const _InviteCard(),
        if (loadError.isNotEmpty) ...[
          const SizedBox(height: ZSpace.md),
          InlineError(message: loadError.tr()),
        ],
        if (loading) ...[
          const SizedBox(height: ZSpace.xl),
          Txt('profile.loading'.tr(), color: ZColors.ink2),
        ],
        if (pending.isNotEmpty) ...[
          const SizedBox(height: ZSpace.xxl),
          GroupHeading(title: 'profile.invites_for_you'.tr()),
          for (var i = 0; i < pending.length; i++) ...[
            if (i > 0) const SizedBox(height: ZSpace.sm),
            ZCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Txt(
                    pending[i].otherDisplayName ??
                        pending[i].inviteEmail ??
                        'profile.someone'.tr(),
                    variant: TxtVariant.headline,
                  ),
                  const SizedBox(height: ZSpace.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Button(
                          label: 'profile.decline'.tr(),
                          variant: ButtonVariant.secondary,
                          onPressed: () => bloc.decline(pending[i].id),
                        ),
                      ),
                      const SizedBox(width: ZSpace.sm),
                      Expanded(
                        child: Button(
                          label: 'profile.accept'.tr(),
                          variant: ButtonVariant.secondary,
                          icon: 'check',
                          onPressed: () => bloc.accept(pending[i].id),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
        if (friends.isNotEmpty) ...[
          const SizedBox(height: ZSpace.xxl),
          GroupHeading(title: 'profile.your_friends'.tr()),
          for (var i = 0; i < friends.length; i++) ...[
            if (i > 0) const SizedBox(height: ZSpace.sm),
            _FriendCard(friend: friends[i]),
          ],
        ],
        if (!loading &&
            loadError.isEmpty &&
            pending.isEmpty &&
            friends.isEmpty) ...[
          const SizedBox(height: ZSpace.xl),
          Txt('profile.no_friends'.tr(), color: ZColors.ink2),
        ],
      ],
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<FriendsBloc>();
    final email = context.select((FriendsBloc b) => b.inviteEmail);
    final inviting = context.select((FriendsBloc b) => b.inviting);
    final error = context.select((FriendsBloc b) => b.inviteError);
    final sentTo = context.select((FriendsBloc b) => b.inviteSentTo);
    return ZCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZTextField(
            label: 'profile.friend_email'.tr(),
            placeholder: 'profile.friend_placeholder'.tr(),
            value: email,
            onChanged: bloc.setInviteEmail,
            keyboardType: TextInputType.emailAddress,
            textCapitalization: TextCapitalization.none,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => bloc.sendInvite(),
            error: error.isEmpty ? null : error.tr(),
          ),
          const SizedBox(height: ZSpace.sm),
          Button(
            label: 'profile.send_invite'.tr(),
            icon: 'send',
            loading: inviting,
            onPressed: bloc.sendInvite,
          ),
          if (sentTo.isNotEmpty) ...[
            const SizedBox(height: ZSpace.sm),
            Semantics(
              liveRegion: true,
              child: Txt(
                'profile.invite_sent'.tr(namedArgs: {'email': sentTo}),
                variant: TxtVariant.secondary,
                color: ZColors.saved,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FriendCard extends StatelessWidget {
  const _FriendCard({required this.friend});
  final FriendSummary friend;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<FriendsBloc>();
    final myPhase = context.select((FriendsBloc b) => b.myPhase);
    final removing = context.select(
      (FriendsBloc b) => b.removing == friend.connectionId,
    );
    final math = friend.math;
    final same = myPhase != null && math.hasData && math.phase == myPhase;
    final name = friend.displayName ?? 'profile.friend'.tr();
    final phase = phaseLabel[math.phase]!;
    return ZCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Txt(name, variant: TxtVariant.headline),
          const SizedBox(height: ZSpace.xs),
          Txt(
            math.hasData
                ? 'profile.phase_day'.tr(
                    namedArgs: {'phase': phase, 'day': '${math.cycleDay}'},
                  )
                : 'profile.no_cycle'.tr(),
            variant: TxtVariant.secondary,
          ),
          if (same) ...[
            const SizedBox(height: ZSpace.xs),
            Txt(
              'profile.both_phase'.tr(
                namedArgs: {'phase': phase.toLowerCase()},
              ),
              variant: TxtVariant.secondary,
            ),
          ],
          const SizedBox(height: ZSpace.xs),
          if (removing)
            ConfirmCard(
              destructive: true,
              title: 'profile.remove_title'.tr(namedArgs: {'name': name}),
              actions: [
                ConfirmAction(
                  label: 'profile.remove'.tr(),
                  variant: ButtonVariant.destructive,
                  onPressed: () => bloc.remove(friend.connectionId),
                ),
                ConfirmAction(
                  label: 'profile.keep'.tr(),
                  variant: ButtonVariant.secondary,
                  onPressed: () => bloc.askRemove(null),
                ),
              ],
            )
          else
            Button(
              label: 'profile.remove_friend'.tr(),
              variant: ButtonVariant.destructive,
              alignStart: true,
              onPressed: () => bloc.askRemove(friend.connectionId),
            ),
        ],
      ),
    );
  }
}
