
import '../../src.dart';
@lazySingleton
class ImagePickerService{
  late final ImagePicker _picker;

  ImagePickerService({required ImagePicker picker}) : _picker = picker;

  // ==================== IMAGE PICKERS ====================

  Future<XFile?> pickImageFromGallery() async {
    return await _picker.pickImage(source: ImageSource.gallery);
  }

  Future<XFile?> pickImageFromCamera() async {
    return await _picker.pickImage(source: ImageSource.camera);
  }

  /// Siqilgan rasm (server cheklovlari uchun: ~2 MB gacha).
  Future<XFile?> pickImage({required bool camera, int quality = 80, double maxWidth = 1600}) {
    return _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: quality,
      maxWidth: maxWidth,
    );
  }

  /// Galereyadan bir nechta siqilgan rasm (chat: ko'pi bilan [limit] ta).
  Future<List<XFile>> pickImages({int limit = 5, int quality = 80, double maxWidth = 1600}) async {
    final files = await _picker.pickMultiImage(imageQuality: quality, maxWidth: maxWidth, limit: limit);
    return files.length > limit ? files.sublist(0, limit) : files;
  }

  // ==================== VIDEO PICKERS ====================

  Future<XFile?> pickVideoFromGallery() async {
    return await _picker.pickVideo(source: ImageSource.gallery);
  }

  Future<XFile?> pickVideoFromCamera() async {
    return await _picker.pickVideo(source: ImageSource.camera);
  }

  // ==================== LOST DATA (ANDROID) ====================

  Future<LostDataResponse> retrieveLostData() async {
    return await _picker.retrieveLostData();
  }


}