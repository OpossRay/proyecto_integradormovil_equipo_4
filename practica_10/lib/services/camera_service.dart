import 'package:image_picker/image_picker.dart';

class CameraService {
  final ImagePicker _picker = ImagePicker();

  // Open the device camera and capture a photo.
  Future<String?> takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (photo == null) {
        return null;
      }

      return photo.path;
    } catch (error) {
      throw Exception('Could not capture photo: $error');
    }
  }
}
