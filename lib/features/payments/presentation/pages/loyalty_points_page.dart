import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../profile/presentation/widgets/profile_subpage_header.dart';
import '../providers/loyalty_points_provider.dart';

part 'loyalty_invite_card.dart';
part 'loyalty_points_hero.dart';
part 'loyalty_rewards.dart';

/// Figma "Loyalty Point" — balance from `/auth/me`, settings from `/loyalty`.
class LoyaltyPointsPage extends ConsumerWidget {
  const LoyaltyPointsPage({super.key});

  String _tierLabel(AppLocalizations l10n, DriverLoyaltyTier tier) =>
      switch (tier) {
        DriverLoyaltyTier.bronze => l10n.loyaltyTierBronze,
        DriverLoyaltyTier.silver => l10n.loyaltyTierSilver,
        DriverLoyaltyTier.gold => l10n.loyaltyTierGold,
        DriverLoyaltyTier.platinum => l10n.loyaltyTierPlatinum,
      };

  String _tierShort(AppLocalizations l10n, DriverLoyaltyTier tier) =>
      switch (tier) {
        DriverLoyaltyTier.bronze => l10n.loyaltyTierBronzeShort,
        DriverLoyaltyTier.silver => l10n.loyaltyTierSilverShort,
        DriverLoyaltyTier.gold => l10n.loyaltyTierGoldShort,
        DriverLoyaltyTier.platinum => l10n.loyaltyTierPlatinumShort,
      };

  String _rewardTitle(AppLocalizations l10n, LoyaltyRewardOffer reward) =>
      switch (reward.id) {
        'aed10' => l10n.loyaltyRewardAed10,
        'aed20' => l10n.loyaltyRewardAed20,
        _ => reward.title,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final l10n = context.l10nFor(locale);
    final async = ref.watch(loyaltyPointsProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: ProfileSubpageHeader(
                title: l10n.loyaltyPointTitle,
                onSupport: () => context.push(RoutePaths.helpSupport),
                onNotifications: () => context.push(RoutePaths.notifications),
              ),
            ),
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('$e', textAlign: TextAlign.center),
                  ),
                ),
                data: (data) {
                  final ptsFmt = NumberFormat('#,###');
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(loyaltySettingsProvider);
                      ref.invalidate(loyaltyPointsProvider);
                      await ref.read(loyaltyPointsProvider.future);
                    },
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
                      children: [
                        _PointsHero(
                          pointsLabel: l10n.loyaltyYourPoints,
                          pointsValue:
                              '${ptsFmt.format(data.points)} ${l10n.loyaltyPointsUnit}',
                        ),
                        const SizedBox(height: 12),
                        _LevelCard(
                          levelLabel: l10n.loyaltyYourLevel(
                            _tierLabel(l10n, data.level.tier),
                          ),
                          progress: data.level.progress,
                          nextHint: data.level.nextTier == null
                              ? l10n.loyaltyMaxLevel
                              : l10n.loyaltyPointsToNext(
                                  '${data.level.pointsToNext}',
                                  _tierShort(l10n, data.level.nextTier!),
                                ),
                        ),
                        const SizedBox(height: 12),
                        _InviteCard(
                          title: l10n.loyaltyInviteTitle,
                          body: l10n.loyaltyInviteBody,
                          condition: l10n.loyaltyInviteCondition(
                            '${data.settings.minCompletedOrdersForInvite}',
                          ),
                          inviteCode: data.inviteCode,
                          copiedLabel: l10n.loyaltyInviteCopied,
                        ),
                        const SizedBox(height: 22),
                        _SectionHeader(
                          title: l10n.loyaltyRedeemTitle,
                          action: l10n.loyaltySeeAllRewards,
                          onAction: () => ScaffoldMessenger.of(context)
                              .showSnackBar(
                            SnackBar(content: Text(l10n.comingSoon)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (var i = 0; i < data.rewards.length; i++) ...[
                              if (i > 0) const SizedBox(width: 10),
                              Expanded(
                                child: _RewardCard(
                                  title: _rewardTitle(l10n, data.rewards[i]),
                                  costLabel: l10n.loyaltyPtsCost(
                                    ptsFmt.format(data.rewards[i].pointsCost),
                                  ),
                                  action: l10n.loyaltyRedeem,
                                  onRedeem: () => ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    SnackBar(content: Text(l10n.comingSoon)),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 22),
                        _SectionHeader(
                          title: l10n.loyaltyHistoryTitle,
                          action: l10n.loyaltyViewAll,
                          onAction: () => ScaffoldMessenger.of(context)
                              .showSnackBar(
                            SnackBar(content: Text(l10n.comingSoon)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (data.history.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 22,
                            ),
                            decoration: _cardDeco(),
                            child: Text(
                              l10n.loyaltyHistoryEmpty,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.grey500,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        else
                          ...data.history.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _HistoryTile(item: item),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
