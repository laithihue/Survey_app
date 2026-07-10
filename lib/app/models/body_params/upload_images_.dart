import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:nylo_framework/nylo_framework.dart';

class UploadImagesRequest {
  final XFile imageFile;

  UploadImagesRequest({required this.imageFile});
  Future<FormData> toFormData() async {
    //String fileName = imageFile.path.split('/').last;
    String fileName = imageFile.path;
    return FormData.fromMap({
      'chunkContent': await MultipartFile.fromFile(
        imageFile.path,
        filename: fileName,
      ),
    });
  }
}
