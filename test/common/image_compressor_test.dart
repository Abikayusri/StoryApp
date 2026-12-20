import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:story_app/common/exception.dart';
import 'package:story_app/common/image_compressor.dart';

void main() {
  test('should keep photos that are already small enough', () {
    final bytes = List.filled(1000, 1);

    expect(compressImage(bytes), same(bytes));
  });

  test('should reject large photos in a format it cannot read', () {
    expect(
      () => compressImage(List.filled(maxPhotoSize + 1, 0)),
      throwsA(isA<ServerException>()),
    );
  });

  test('should shrink photos larger than 1 MB to at most 1 MB', () {
    final random = Random(1);
    final image = img.Image(width: 1200, height: 1200);
    for (final pixel in image) {
      pixel.setRgb(
        random.nextInt(256),
        random.nextInt(256),
        random.nextInt(256),
      );
    }
    final bytes = img.encodePng(image);
    expect(bytes.length, greaterThan(maxPhotoSize));

    final result = compressImage(bytes);

    expect(result.length, lessThanOrEqualTo(maxPhotoSize));
    expect(img.decodeJpg(result as dynamic), isNotNull);
  });
}
