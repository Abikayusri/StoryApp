import 'dart:typed_data';

import 'package:image/image.dart' as img;

const maxPhotoSize = 1000000;

List<int> compressImage(List<int> bytes) {
  if (bytes.length <= maxPhotoSize) return bytes;

  final image = img.decodeImage(Uint8List.fromList(bytes))!;
  var quality = 100;
  List<int> result;

  do {
    quality -= 10;
    result = img.encodeJpg(image, quality: quality);
  } while (result.length > maxPhotoSize && quality > 10);

  return result;
}
