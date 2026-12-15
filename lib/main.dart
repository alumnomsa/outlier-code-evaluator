import 'package:flutter/material.dart';
import 'screens/media_studio_screen.dart';

void main() => runApp(const MediaProcessorApp());

class MediaProcessorApp extends StatelessWidget {
  const MediaProcessorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Media Processor Studio',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const MediaStudioScreen(),
    );
  }
}
