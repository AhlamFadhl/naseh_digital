import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:naseh_digital/core/utils/attachment_utils.dart';

enum MediaSource { camera, gallery }

/// Lets the user pick an image or device file; returns its file path or `null` if cancelled.
abstract class MediaPickerService {
  Future<String?> pickImage(MediaSource source);

  Future<String?> pickFile();
}

class ImagePickerMediaService implements MediaPickerService {
  ImagePickerMediaService(this._picker);

  final ImagePicker _picker;

  @override
  Future<String?> pickImage(MediaSource source) async {
    final file = await _picker.pickImage(source: _toImageSource(source));
    return file?.path;
  }

  @override
  Future<String?> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedDocumentExtensions,
    );
    if (result == null || result.files.isEmpty) return null;
    return result.files.single.path;
  }

  ImageSource _toImageSource(MediaSource source) {
    return switch (source) {
      MediaSource.camera => ImageSource.camera,
      MediaSource.gallery => ImageSource.gallery,
    };
  }
}
