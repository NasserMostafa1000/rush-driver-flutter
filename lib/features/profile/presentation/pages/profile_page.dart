import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/name_helpers.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_screen_header.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import '../../../payments/presentation/widgets/payout_methods_card.dart';
import '../providers/driver_profile_card_provider.dart';
import '../providers/driver_profile_detail_provider.dart';

part 'profile_page_sections.dart';

/// Bottom-nav Profile — matches Figma "Your profile".
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final l10n = context.l10nFor(locale);
    final user = ref.watch(currentUserProvider);
    final card = ref.watch(driverProfileCardProvider);
    final detail = ref.watch(driverProfileDetailProvider);
    final photoUrl =
        user?.profileImageUrl ?? detail.valueOrNull?.personalPhotoUrl;
    final notifications = ref.watch(notificationsProvider);
    final fullName = (user?.name ?? tr('Captain')).trim();
    final first = NameHelpers.firstName(fullName);
    final initials = _initials(fullName);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final unread = notifications.valueOrNull?.unreadCount ?? 0;

    return ColoredBox(
      color: AppColors.lightBackground,
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(driverProfileCardProvider);
          ref.invalidate(driverProfileDetailProvider);
          await ref.read(driverProfileDetailProvider.future);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(0, 0, 0, 24 + bottom),
          children: [
            AppScreenHeader(
              title: l10n.profileTitle,
              largeTitle: true,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                children: [
                  _ProfileHero(
                    initials: initials,
                    photoUrl: photoUrl,
                    name: fullName.isEmpty ? first : fullName,
                    area: tr(card.valueOrNull?.serviceArea ?? '—'),
                    email: user?.email,
                    verified: card.valueOrNull?.verified ?? false,
                    verifiedLabel: l10n.profileVerifiedDriver,
                    ratingLabel: l10n.profileDriverRating,
                    rating: card.valueOrNull?.rating,
                    ratingsCountLabel: card.valueOrNull?.ratingsCount == null
                        ? null
                        : l10n.profileRatingsCount(
                            card.valueOrNull!.ratingsCount!,
                          ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    children: [
                      _NavTile(
                        icon: Icons.two_wheeler_rounded,
                        title: card.valueOrNull?.vehicleTitle != null
                            ? tr(card.valueOrNull!.vehicleTitle!)
                            : l10n.profileVehicle,
                        subtitle: _vehicleSubtitle(l10n, card.valueOrNull) ??
                            l10n.profileAddVehicleDetails,
                        onTap: () => context.push(RoutePaths.editVehicle),
                      ),
                      const SizedBox(height: 10),
                      _NavTile(
                        icon: Icons.edit_outlined,
                        title: l10n.profileEditProfile,
                        subtitle: l10n.profileEditProfileSubtitle,
                        onTap: () => context.push(RoutePaths.editProfile),
                      ),
                      const SizedBox(height: 10),
                      _NavTile(
                        icon: Icons.tune_rounded,
                        title: l10n.profileEditVehicle,
                        subtitle: l10n.profileEditVehicleSubtitle,
                        onTap: () => context.push(RoutePaths.editVehicle),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    children: [
                      _NavTile(
                        icon: Icons.account_balance_wallet_outlined,
                        title: tr('My Wallet'),
                        subtitle: tr('Balance, payouts and history'),
                        onTap: () => context.push(RoutePaths.wallet),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const PayoutMethodsCard(),
                  const SizedBox(height: 4),
                  const SizedBox(height: 12),
                  _SectionCard(
                    children: [
                      _NavTile(
                        icon: Icons.description_outlined,
                        title: l10n.profileDocuments,
                        trailing: card.valueOrNull?.verified == true
                            ? _MiniBadge(label: l10n.profileVerified)
                            : null,
                        onTap: () => context.push(RoutePaths.documents),
                      ),
                      const SizedBox(height: 10),
                      _NavTile(
                        icon: Icons.stars_rounded,
                        title: l10n.loyaltyPointTitle,
                        subtitle: l10n.loyaltyProfileSubtitle,
                        onTap: () => context.push(RoutePaths.loyaltyPoints),
                      ),
                      const SizedBox(height: 10),
                      _NavTile(
                        icon: Icons.star_outline_rounded,
                        title: l10n.profileRatingsFeedback,
                        onTap: () => context.push(RoutePaths.ratingsFeedback),
                      ),
                      const SizedBox(height: 10),
                      _NavTile(
                        icon: Icons.notifications_none_rounded,
                        title: l10n.profileNotifications,
                        trailing: unread > 0
                            ? _MiniBadge(
                                label: l10n.profileUnreadNew(unread),
                              )
                            : null,
                        onTap: () => context.push(RoutePaths.notifications),
                      ),
                      const SizedBox(height: 10),
                      _NavTile(
                        icon: Icons.headset_mic_outlined,
                        title: l10n.profileHelpSupport,
                        onTap: () => context.push(RoutePaths.helpSupport),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    children: [
                      _NavTile(
                        icon: Icons.language_rounded,
                        title: l10n.preferredLanguage,
                        subtitle: locale.languageCode == 'ar'
                            ? l10n.arabicDirectionHint
                            : l10n.englishDirectionHint,
                        onTap: () => _toggleLanguage(context, ref),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(authControllerProvider.notifier).signOut();
                      if (!context.mounted) return;
                      context.go(RoutePaths.login);
                    },
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: Text(l10n.logout),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.grey900,
                      side: const BorderSide(color: AppColors.grey200),
                      minimumSize: const Size.fromHeight(50),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => context.push(RoutePaths.deleteAccount),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    child: Text(tr('Delete account')),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.profileAppVersion('2.4.0'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.grey500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _vehicleSubtitle(AppLocalizations l10n, DriverProfileCard? card) {
    if (card == null) return null;
    final parts = <String>[];
    final kind = card.transportation?.trim().toLowerCase();
    if (kind == 'motorcycle') {
      parts.add(l10n.vehicleKindMotorcycle);
    } else if (kind == 'car') {
      parts.add(l10n.vehicleKindCar);
    }
    final color = card.vehicleColor?.trim();
    if (color != null && color.isNotEmpty) parts.add(color);
    final plate = card.plateTail?.trim();
    if (plate != null && plate.isNotEmpty) {
      parts.add(l10n.profilePlateLabel(plate));
    }
    return parts.isEmpty ? null : parts.join(' · ');
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'R';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Future<void> _toggleLanguage(BuildContext context, WidgetRef ref) async {
    final err = await ref.read(appLanguageControllerProvider).toggle();
    if (!context.mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    final locale = ref.read(localeProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10nFor(locale).languageChanged)),
    );
  }
}
