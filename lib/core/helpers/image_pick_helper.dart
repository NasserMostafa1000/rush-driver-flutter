import 'dart:io';

import 'package:image_picker/image_picker.dart';

/// Thin wrapper around [ImagePicker] for gallery / camera picks.
abstract final class ImagePickHelper {
  static final ImagePicker _picker = ImagePicker();

  static Future<File?> fromGallery() async {
    final x = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 2000,
    );
    return x == null ? null : File(x.path);
  }

  static Future<File?> fromCamera() async {
    final x = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 2000,
    );
    return x == null ? null : File(x.path);
  }

  /// Live selfie: camera only (front lens), never the gallery.
  static Future<File?> selfie() async {
    final x = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 85,
      maxWidth: 1600,
    );
    return x == null ? null : File(x.path);
  }
}
