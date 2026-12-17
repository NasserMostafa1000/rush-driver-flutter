import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../profile/presentation/widgets/profile_subpage_header.dart';
import '../providers/legal_content_provider.dart';

/// Remote Terms / Privacy page (CMS via `GET /legal/{audience}/{doc}`).
class LegalDocumentPage extends ConsumerWidget {
  const LegalDocumentPage({
    super.key,
    required this.audience,
    required this.doc,
  });

  final String audience;
  final String doc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final query = LegalDocQuery(audience: audience, doc: doc);
    final async = ref.watch(legalDocumentProvider(query));
    final bottom = MediaQuery.paddingOf(context).bottom;
    final chromeTitle =
        doc == 'privacy' ? tr('Privacy Policy') : tr('Help & support');

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: ProfileSubpageHeader(
                title: chromeTitle,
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$e', textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () =>
                              ref.invalidate(legalDocumentProvider(query)),
                          child: Text(tr('Retry')),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (docData) {
                  final content = docData.forLanguage(locale.languageCode);
                  return RefreshIndicator(
                    onRefresh: () async {
                      final prefs = ref.read(sharedPreferencesProvider);
                      final key = 'legal_doc:$audience:$doc';
                      await prefs.remove(key);
                      await prefs.remove('$key:exp');
                      ref.invalidate(legalDocumentProvider(query));
                      await ref.read(legalDocumentProvider(query).future);
                    },
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottom),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                content.title.isEmpty
                                    ? chromeTitle
                                    : content.title,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.grey900,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Image.asset(
                              doc == 'privacy'
                                  ? 'assets/images/branding/privacy_shield.png'
                                  : 'assets/images/branding/terms_clipboard.png',
                              width: 96,
                              height: 96,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                        if (content.noticeLabel.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            content.noticeLabel,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                        if (content.notice.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            content.notice,
                            style: const TextStyle(
                              color: AppColors.grey600,
                              height: 1.4,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        for (final section in content.sections) ...[
                          Text(
                            section.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.grey900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            section.body,
                            style: const TextStyle(
                              color: AppColors.grey600,
                              height: 1.45,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        const SizedBox(height: 8),
                        if (content.footerTitle.isNotEmpty)
                          Text(
                            content.footerTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        if (content.footerTagline.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            content.footerTagline,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.grey400,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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
