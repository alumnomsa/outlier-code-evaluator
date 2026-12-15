# Flutter Media Processor Studio

Cross-platform Flutter application built with a clean layered architecture for in-memory image decoding, conditional proportional resizing, and format conversion (JPEG to PNG).

## Architecture

- **`lib/models/processed_image.dart`**: Immutable data model encapsulating raw image buffers (`Uint8List`), dimensions, and format metadata.
- **`lib/services/image_processing_service.dart`**: Pure business-logic service handling image selection (`image_picker`), decoding/encoding (`image`), proportional downscaling (preventing upscaling above 800px width), and cross-platform export (`file_saver`).
- **`lib/screens/media_studio_screen.dart`**: Reactive Material 3 UI decoupling presentation state from media processing operations.

## Getting Started

```bash
flutter pub get
flutter run -d chrome
