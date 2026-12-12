import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import 'screen_header_actions.dart';

/// Shared top bar so support + notifications sit in the same place everywhere.
class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    super.key,
    this.leading,
    this.title,
    this.largeTitle = false,
    this.showBack = false,
    this.onSupport,
    this.onNotifications,
  });

  /// Optional content before the title (logo, language chip, …).
  final Widget? leading;

  final String? title;

  /// Tab screens use a bigger left-aligned title.
  final bool largeTitle;

  final bool showBack;
  final VoidCallback? onSupport;
  final VoidCallback? onNotifications;

  static const EdgeInsets padding = EdgeInsets.fromLTRB(16, 8, 16, 4);
  static const double height = 44;

  @override
  Widget build(BuildContext context) {
    final titleStyle = TextStyle(
      fontWeight: FontWeight.w900,
      fontSize: largeTitle ? 28 : 20,
      color: AppColors.primaryDeep,
      height: largeTitle ? 1.1 : null,
    );

    return Padding(
      padding: padding,
      child: SizedBox(
        height: largeTitle ? 48 : height,
        child: Row(
          children: [
            if (showBack)
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                color: AppColors.primaryDeep,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: height,
                  height: height,
                ),
              ),
            if (leading != null) leading!,
            if (leading != null && title != null) const SizedBox(width: 8),
            Expanded(
              child: title == null
                  ? const SizedBox.shrink()
                  : Align(
                      alignment: showBack
                          ? Alignment.center
                          : AlignmentDirectional.centerStart,
                      child: Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign:
                            showBack ? TextAlign.center : TextAlign.start,
                        style: titleStyle,
                      ),
                    ),
            ),
            ScreenHeaderActions(
              onSupport: onSupport,
              onNotifications: onNotifications,
            ),
          ],
        ),
      ),
    );
  }
}
