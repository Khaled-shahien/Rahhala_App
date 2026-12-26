import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/services/image_picker_service.dart';

/// Asks where a photo should come from. Returns null when the sheet is closed.
Future<AppImageSource?> showPhotoSourceSheet(BuildContext context) =>
    showModalBottomSheet<AppImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(context.l10n.editProfileTakePhoto),
              onTap: () => Navigator.pop(context, AppImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.editProfileChooseGallery),
              onTap: () => Navigator.pop(context, AppImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
