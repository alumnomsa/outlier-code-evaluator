import 'dart:typed_data';
import 'package:file_saver/file_saver.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import '../models/processed_image.dart';

class ImageProcessingService {
  final ImagePicker _picker = ImagePicker();

  Future<ProcessedImage?> pickImage() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return null;

    final Uint8List bytes = await file.readAsBytes();
    final img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    return ProcessedImage(
      bytes: bytes,
      width: decoded.width,
      height: decoded.height,
      format: 'JPEG',
    );
  }

  ProcessedImage? resizeAndConvertToPng(
    Uint8List originalBytes, {
    int maxWidth = 800,
  }) {
    final img.Image? decoded = img.decodeImage(originalBytes);
    if (decoded == null) return null;

    final img.Image processed = decoded.width > maxWidth
        ? img.copyResize(decoded, width: maxWidth)
        : decoded;

    final Uint8List pngBytes = Uint8List.fromList(img.encodePng(processed));

    return ProcessedImage(
      bytes: pngBytes,
      width: processed.width,
      height: processed.height,
      format: 'PNG',
    );
  }

  Future<void> exportPng(Uint8List pngBytes, String fileName) async {
    await FileSaver.instance.saveFile(
      name: fileName,
      bytes: pngBytes,
      fileExtension: 'png',
      mimeType: MimeType.png,
    );
  }
}
