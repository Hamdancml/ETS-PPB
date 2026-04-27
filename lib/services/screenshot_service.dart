import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class ScreenshotService {
  static Future<File?> captureAndSave(
    ScreenshotController controller, {
    String filenamePrefix = 'esport_stats',
  }) async {
    final Uint8List? imageBytes = await controller.capture(
      delay: const Duration(milliseconds: 100),
      pixelRatio: 2.5,
    );
    if (imageBytes == null) return null;

    final dir = await getTemporaryDirectory();
    final filename =
        '${filenamePrefix}_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(imageBytes);
    return file;
  }

  static Future<void> captureAndShare(
    ScreenshotController controller, {
    String text = 'My E-Sport Performance Stats 🎮',
  }) async {
    final file = await captureAndSave(controller);
    if (file == null) return;
    await Share.shareXFiles(
      [XFile(file.path)],
      text: text,
      subject: 'E-Sport Tracker Stats',
    );
  }
}
