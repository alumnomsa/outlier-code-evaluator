import 'dart:typed_data';

class ProcessedImage {
  final Uint8List bytes;
  final int width;
  final int height;
  final String format;

  const ProcessedImage({
    required this.bytes,
    required this.width,
    required this.height,
    required this.format,
  });
}
