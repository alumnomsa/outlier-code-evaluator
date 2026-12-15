import 'package:flutter/material.dart';
import '../models/processed_image.dart';
import '../services/image_processing_service.dart';

class MediaStudioScreen extends StatefulWidget {
  const MediaStudioScreen({super.key});

  @override
  State<MediaStudioScreen> createState() => _MediaStudioScreenState();
}

class _MediaStudioScreenState extends State<MediaStudioScreen> {
  final ImageProcessingService _service = ImageProcessingService();
  ProcessedImage? _originalImage;
  ProcessedImage? _processedImage;
  bool _isLoading = false;

  Future<void> _selectImage() async {
    setState(() => _isLoading = true);
    try {
      final image = await _service.pickImage();
      if (!mounted || image == null) return;
      setState(() {
        _originalImage = image;
        _processedImage = null;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _processImage() {
    if (_originalImage == null) return;
    final result = _service.resizeAndConvertToPng(_originalImage!.bytes);
    if (result == null) return;
    setState(() {
      _processedImage = result;
    });
  }

  Future<void> _downloadPng() async {
    if (_processedImage == null) return;
    await _service.exportPng(_processedImage!.bytes, 'processed_image');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PNG file exported successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Media Processor Studio')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _selectImage,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Select JPEG Image'),
                ),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (_originalImage != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            'Original (${_originalImage!.format}): ${_originalImage!.width} x ${_originalImage!.height} px',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          Image.memory(_originalImage!.bytes, height: 220),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _processImage,
                            icon: const Icon(Icons.transform),
                            label: const Text('Resize (Max 800px) & Convert to PNG'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (_processedImage != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            'Result (${_processedImage!.format}): ${_processedImage!.width} x ${_processedImage!.height} px',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _originalImage!.width > 800
                                ? 'Resized proportionally to 800px width'
                                : 'Original dimensions preserved (no upscaling)',
                          ),
                          const SizedBox(height: 12),
                          Image.memory(_processedImage!.bytes, height: 220),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _downloadPng,
                            icon: const Icon(Icons.download),
                            label: const Text('Download PNG'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
