import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

const _maxImageSizeMb = 10;

class PickedImageResult {
  const PickedImageResult({
    required this.file,
    required this.fileName,
    required this.sizeMb,
  });

  final File file;
  final String fileName;
  final double sizeMb;

  bool get exceedsLimit => sizeMb > _maxImageSizeMb;
}

abstract class ImagePickerService {
  Future<PickedImageResult?> pickImage();
}

@LazySingleton(as: ImagePickerService)
class ImagePickerServiceImpl implements ImagePickerService {
  ImagePickerServiceImpl(this._picker);

  final ImagePicker _picker;

  @override
  Future<PickedImageResult?> pickImage() async {
    final xFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxHeight: 2048,
      maxWidth: 2048,
      imageQuality: 90,
    );

    if (xFile == null) return null;

    final file = File(xFile.path);
    final sizeInBytes = await file.length();
    final sizeInMb = sizeInBytes / (1024 * 1024);

    return PickedImageResult(
      file: file,
      fileName: xFile.name,
      sizeMb: sizeInMb,
    );
  }
}
