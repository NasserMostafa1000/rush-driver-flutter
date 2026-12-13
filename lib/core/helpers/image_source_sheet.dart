import 'dart:io';

import 'package:flutter/material.dart';

import '../localization/tr.dart';
import '../theme/app_colors.dart';
import 'image_pick_helper.dart';

/// Gallery / camera chooser for driver document uploads.
Future<File?> showImageSourceSheet(BuildContext context) async {
  final choice = await showModalBottomSheet<ImageSourceChoice>(
    context: context,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: AppColors.black,
              ),
              title: Text(
                tr('Gallery'),
                style: const TextStyle(color: AppColors.black),
              ),
              onTap: () => Navigator.pop(ctx, ImageSourceChoice.gallery),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_camera_outlined,
                color: AppColors.black,
              ),
              title: Text(
                tr('Camera'),
                style: const TextStyle(color: AppColors.black),
              ),
              onTap: () => Navigator.pop(ctx, ImageSourceChoice.camera),
            ),
          ],
        ),
      ),
    ),
  );

  if (choice == null) return null;
  return switch (choice) {
    ImageSourceChoice.gallery => ImagePickHelper.fromGallery(),
    ImageSourceChoice.camera => ImagePickHelper.fromCamera(),
  };
}

enum ImageSourceChoice { gallery, camera }
