import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';

/// Public loyalty settings from `GET /loyalty`.
class LoyaltySettings extends Equatable {
  const LoyaltySettings({
    required this.aedPerPoint,
    this.inviteRewardPoints = 50,
    this.minCompletedOrdersForInvite = 3,
  });

  final double aedPerPoint;
  final int inviteRewardPoints;
  final int minCompletedOrdersForInvite;

  static const LoyaltySettings fallback = LoyaltySettings(aedPerPoint: 0.1);

  factory LoyaltySettings.fromJson(Map<String, dynamic> json) {
    return LoyaltySettings(
      aedPerPoint: Json.toDouble(json['aed_per_point'], 0.1),
      inviteRewardPoints: Json.toInt(json['invite_reward_points'], 50),
      minCompletedOrdersForInvite:
          Json.toInt(json['min_completed_orders_for_invite'], 3),
    );
  }

  @override
  List<Object?> get props =>
      [aedPerPoint, inviteRewardPoints, minCompletedOrdersForInvite];
}

/// Client-side driver tiers (backend has no level field yet).
enum DriverLoyaltyTier { bronze, silver, gold, platinum }

class DriverLoyaltyLevel extends Equatable {
  const DriverLoyaltyLevel({
    required this.tier,
    required this.points,
    required this.nextTier,
    required this.pointsToNext,
    required this.progress,
  });

  final DriverLoyaltyTier tier;
  final int points;
  final DriverLoyaltyTier? nextTier;
  final int pointsToNext;
  final double progress;

  @override
  List<Object?> get props =>
      [tier, points, nextTier, pointsToNext, progress];

  static const _thresholds = <(DriverLoyaltyTier, int)>[
    (DriverLoyaltyTier.bronze, 0),
    (DriverLoyaltyTier.silver, 500),
    (DriverLoyaltyTier.gold, 1000),
    (DriverLoyaltyTier.platinum, 2000),
  ];

  static DriverLoyaltyLevel fromPoints(int points) {
    var index = 0;
    for (var i = 0; i < _thresholds.length; i++) {
      if (points >= _thresholds[i].$2) index = i;
    }
    final current = _thresholds[index];
    final hasNext = index < _thresholds.length - 1;
    if (!hasNext) {
      return DriverLoyaltyLevel(
        tier: current.$1,
        points: points,
        nextTier: null,
        pointsToNext: 0,
        progress: 1,
      );
    }
    final next = _thresholds[index + 1];
    final span = (next.$2 - current.$2).clamp(1, 1 << 30);
    final into = (points - current.$2).clamp(0, span);
    return DriverLoyaltyLevel(
      tier: current.$1,
      points: points,
      nextTier: next.$1,
      pointsToNext: (next.$2 - points).clamp(0, next.$2),
      progress: into / span,
    );
  }
}

class LoyaltyRewardOffer {
  const LoyaltyRewardOffer({
    required this.id,
    required this.title,
    required this.pointsCost,
  });

  final String id;
  final String title;
  final int pointsCost;
}

class LoyaltyHistoryItem {
  const LoyaltyHistoryItem({
    required this.title,
    required this.date,
    required this.delta,
    required this.kind,
  });

  final String title;
  final DateTime date;
  final int delta;
  final LoyaltyHistoryKind kind;
}

enum LoyaltyHistoryKind { earned, redeemed }

class LoyaltyPointsSnapshot extends Equatable {
  const LoyaltyPointsSnapshot({
    required this.points,
    required this.settings,
    required this.level,
    required this.inviteCode,
    required this.rewards,
    required this.history,
  });

  final int points;
  final LoyaltySettings settings;
  final DriverLoyaltyLevel level;
  final String? inviteCode;
  final List<LoyaltyRewardOffer> rewards;
  final List<LoyaltyHistoryItem> history;

  @override
  List<Object?> get props =>
      [points, settings, level, inviteCode, rewards, history];
}

final loyaltySettingsProvider = FutureProvider<LoyaltySettings>((ref) async {
  try {
    final res = await ref
        .watch(dioProvider)
        .get<Map<String, dynamic>>(ApiConstants.loyalty);
    final body = res.data ?? const <String, dynamic>{};
    final raw = Json.asMap(body['loyalty']);
    if (raw.isEmpty) return LoyaltySettings.fallback;
    return LoyaltySettings.fromJson(raw);
  } catch (_) {
    return LoyaltySettings.fallback;
  }
});

final loyaltyPointsProvider =
    FutureProvider<LoyaltyPointsSnapshot>((ref) async {
  final settings = await ref.watch(loyaltySettingsProvider.future);
  final user = await ref.read(authControllerProvider.notifier).refreshMe() ??
      ref.read(currentUserProvider);

  final points = user?.loyaltyPoints ?? 0;
  final level = DriverLoyaltyLevel.fromPoints(points);

  // Catalog is UI-only until a driver redeem endpoint exists.
  // Titles are localized in the page via [id].
  final rewards = <LoyaltyRewardOffer>[
    const LoyaltyRewardOffer(id: 'aed10', title: 'AED 10 Reward', pointsCost: 1000),
    const LoyaltyRewardOffer(id: 'aed20', title: 'AED 20 Reward', pointsCost: 2000),
  ];

  // No driver points-ledger API yet — keep empty for live data.
  const history = <LoyaltyHistoryItem>[];

  return LoyaltyPointsSnapshot(
    points: points,
    settings: settings,
    level: level,
    inviteCode: user?.inviteCode,
    rewards: rewards,
    history: history,
  );
});
