import '../../src.dart';

/// Rasm manbai (dizayn E10.2 — "Rasm qo'shish", E10.9 — "Profil rasmi").
enum ImageSourceChoice { camera, gallery, delete }

/// Kamera / galereya (va ixtiyoriy "Rasmni o'chirish") tanlash oynasi.
abstract class ImageSourceSheet {
  /// [hints] — qatorlar ostida izoh ("Hozir suratga olish", "JPG yoki PNG…").
  static Future<ImageSourceChoice?> show(
    BuildContext context, {
    required String title,
    String? subtitle,
    bool showDelete = false,
    bool hints = true,
  }) {
    return showAppSheet<ImageSourceChoice>(
      context,
      builder: (sheetContext) {
        final s = sheetContext.s;
        final c = sheetContext.color;
        void pop(ImageSourceChoice choice) => Navigator.of(sheetContext).pop(choice);
        return AppSheetBody(
          title: title,
          subtitle: subtitle,
          children: [
            SheetActionTile(
              icon: sheetContext.appSvgs.camera,
              title: s.takePhoto,
              subtitle: hints ? s.takePhotoHint : null,
              onTap: () => pop(ImageSourceChoice.camera),
            ),
            SheetActionTile(
              icon: sheetContext.appSvgs.image,
              title: s.pickFromGallery,
              subtitle: hints ? s.pickFromGalleryHint : null,
              onTap: () => pop(ImageSourceChoice.gallery),
            ),
            if (showDelete)
              SheetActionTile(
                icon: sheetContext.appSvgs.delete,
                color: c.danger,
                title: s.deletePhoto,
                titleColor: c.danger,
                trailing: SheetTileTrailing.none,
                onTap: () => pop(ImageSourceChoice.delete),
              ),
            AppButton.tonal(
              label: s.cancel,
              height: 52,
              expand: true,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        );
      },
    );
  }
}

/// Tanlangan manbadan rasm olish (kamera yoki galereya).
Future<XFile?> pickImageFrom(ImageSourceChoice choice) {
  final picker = sl<ImagePickerService>();
  return switch (choice) {
    ImageSourceChoice.camera => picker.pickImageFromCamera(),
    ImageSourceChoice.gallery => picker.pickImageFromGallery(),
    ImageSourceChoice.delete => Future.value(null),
  };
}
