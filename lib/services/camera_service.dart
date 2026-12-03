import 'package:image_picker/image_picker.dart';

class CameraService {
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> takePhoto() {
    return _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 75,
      maxWidth: 1600,
    );
  }

  Future<XFile?> selectImage() {
    return _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1600,
    );
  }

  Future<XFile?> recoverLostImage() async {
    final response = await _picker.retrieveLostData();

    if (response.isEmpty) return null;

    if (response.exception != null) {
      throw response.exception!;
    }

    final files = response.files;

    if (files == null || files.isEmpty) {
      return null;
    }

    return files.first;
  }
}
