import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

const maxOrderPhotoBytes = 500 * 1024;

typedef PhotoEncoder =
    Future<Uint8List> Function(Uint8List source, int dimension, int quality);

class OrderPhotoException implements Exception {
  const OrderPhotoException(this.message);

  final String message;
}

class CompressedOrderPhoto {
  const CompressedOrderPhoto({
    required this.bytes,
    required this.mimeType,
    required this.extension,
  });

  final Uint8List bytes;
  final String mimeType;
  final String extension;
}

class OrderPhotoCompressor {
  OrderPhotoCompressor({PhotoEncoder? encoder})
    : _encoder = encoder ?? _encodeJpeg;

  final PhotoEncoder _encoder;

  Future<CompressedOrderPhoto> compress(
    Uint8List source,
    String filename,
  ) async {
    if (source.isEmpty) {
      throw const OrderPhotoException('الصورة فاضية. اختار صورة تانية.');
    }
    final extension = filename.split('.').last.toLowerCase();
    final originalMimeType = switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => null,
    };
    if (originalMimeType != null && source.length <= maxOrderPhotoBytes) {
      return CompressedOrderPhoto(
        bytes: source,
        mimeType: originalMimeType,
        extension: extension == 'jpeg' ? 'jpg' : extension,
      );
    }
    const attempts = [
      (dimension: 1200, quality: 72),
      (dimension: 1000, quality: 65),
      (dimension: 800, quality: 58),
      (dimension: 640, quality: 50),
      (dimension: 480, quality: 42),
    ];
    try {
      for (final attempt in attempts) {
        final bytes = await _encoder(
          source,
          attempt.dimension,
          attempt.quality,
        );
        if (bytes.isNotEmpty && bytes.length <= maxOrderPhotoBytes) {
          return CompressedOrderPhoto(
            bytes: bytes,
            mimeType: 'image/jpeg',
            extension: 'jpg',
          );
        }
      }
    } catch (_) {
      throw const OrderPhotoException(
        'ما قدرناش نضغط الصورة دي. اختار صورة تانية.',
      );
    }
    throw const OrderPhotoException(
      'الصورة فضلت أكبر من 500 كيلوبايت. اختار صورة أبسط.',
    );
  }

  static Future<Uint8List> _encodeJpeg(
    Uint8List source,
    int dimension,
    int quality,
  ) => FlutterImageCompress.compressWithList(
    source,
    minWidth: dimension,
    minHeight: dimension,
    quality: quality,
    format: CompressFormat.jpeg,
    keepExif: false,
  );
}
