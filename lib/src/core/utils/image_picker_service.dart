import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

const _maxImageSizeMb = 10;

class PickedImageResult {
  const PickedImageResult({
    required this.base64Data,
    required this.fileName,
    required this.sizeMb,
  });

  final String base64Data;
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

    final bytes = await xFile.readAsBytes();
    final sizeInMb = bytes.length / (1024 * 1024);

    return PickedImageResult(
      base64Data: base64Encode(bytes),
      fileName: xFile.name,
      sizeMb: sizeInMb,
    );
  }
}

