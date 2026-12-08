import 'dart:typed_data';

import 'package:fatla/src/orders/order_photo_compressor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps a supported image that is already under 500 KiB', () async {
    final original = Uint8List(1000);
    final compressor = OrderPhotoCompressor(
      encoder: (source, dimension, quality) async {
        throw StateError('Compression should not run');
      },
    );

    final result = await compressor.compress(original, 'coat.jpg');

    expect(result.bytes, same(original));
    expect(result.mimeType, 'image/jpeg');
  });

  test('reduces dimensions until the image fits the limit', () async {
    final dimensions = <int>[];
    final compressor = OrderPhotoCompressor(
      encoder: (source, dimension, quality) async {
        dimensions.add(dimension);
        return Uint8List(dimension > 640 ? 600000 : 400000);
      },
    );

    final result = await compressor.compress(Uint8List(600000), 'coat.png');

    expect(result.bytes.length, lessThanOrEqualTo(maxOrderPhotoBytes));
    expect(result.mimeType, 'image/jpeg');
    expect(dimensions, [1200, 1000, 800, 640]);
  });

  test('rejects an image that cannot fit the limit', () async {
    final compressor = OrderPhotoCompressor(
      encoder: (source, dimension, quality) async => Uint8List(600000),
    );

    expect(
      compressor.compress(Uint8List(600000), 'coat.png'),
      throwsA(isA<OrderPhotoException>()),
    );
  });
}
