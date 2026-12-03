import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Reusable camera / upload tile (driver docs, ID, vehicle photos).
class UploadTile extends StatelessWidget {
  const UploadTile({
    super.key,
    required this.title,
    required this.uploaded,
    required this.onTap,
    this.subtitle,
    this.compact = false,
    this.highlighted = false,
    this.icon = Icons.photo_camera_outlined,
    this.previewFile,
    this.uploading = false,
  });

  final String title;
  final String? subtitle;
  final bool uploaded;
  final VoidCallback onTap;
  final bool compact;
  final bool highlighted;
  final IconData icon;
  final File? previewFile;
  final bool uploading;

  @override
  Widget build(BuildContext context) {
    final done = uploaded || previewFile != null;
    final bg = (done || highlighted)
        ? const Color(0xFFDCE9B8)
        : AppColors.primarySoft;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: uploading ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          height: compact ? 118 : 100,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.5),
              width: 1.3,
            ),
          ),
          child: uploading
              ? const Center(
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (previewFile != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          previewFile!,
                          height: compact ? 36 : 40,
                          width: compact ? 56 : 64,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Icon(
                        done ? Icons.check_circle_rounded : icon,
                        color: AppColors.primaryDark,
                        size: 28,
                      ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.primaryDeep.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
