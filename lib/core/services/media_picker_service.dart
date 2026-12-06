import 'package:image_picker/image_picker.dart';

enum MediaSource { camera, gallery }

/// Lets the user pick an image; returns its file path or `null` if cancelled.
abstract class MediaPickerService {
  Future<String?> pickImage(MediaSource source);
}

class ImagePickerMediaService implements MediaPickerService {
  ImagePickerMediaService(this._picker);

  final ImagePicker _picker;

  @override
  Future<String?> pickImage(MediaSource source) async {
    final file = await _picker.pickImage(source: _toImageSource(source));
    return file?.path;
  }

  ImageSource _toImageSource(MediaSource source) {
    return switch (source) {
      MediaSource.camera => ImageSource.camera,
      MediaSource.gallery => ImageSource.gallery,
    };
  }
}
