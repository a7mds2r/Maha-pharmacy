import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// A picked prescription photo plus the compressed version that will be sent.
///
/// The original is always kept: if compression fails, or the compressed upload
/// fails, the original goes up instead of the photo being lost.
@immutable
class PrescriptionPhoto {
  const PrescriptionPhoto({
    required this.file,
    required this.originalFile,
    required this.bytes,
    required this.originalBytes,
    required this.extension,
    required this.compressed,
  });

  /// What gets uploaded first.
  final File file;

  /// The untouched pick, used as the fallback.
  final File originalFile;

  final int bytes;
  final int originalBytes;

  /// Honest extension of [file]: 'webp', 'jpg', or the original's.
  final String extension;

  final bool compressed;

  int get savedBytes => originalBytes - bytes;

  /// Short before-and-after line for the thumbnail, e.g. «قبل 101 KB · بعد 33 KB».
  String sizeLabel(bool arabic) {
    if (!compressed) return _mb(bytes);
    return arabic
        ? 'قبل ${_mb(originalBytes)} · بعد ${_mb(bytes)}'
        : '${_mb(originalBytes)} → ${_mb(bytes)}';
  }

  String note(bool arabic) {
    if (!compressed) {
      return arabic
          ? 'تم الاحتفاظ بالصورة الأصلية لأن الضغط لم ينجح — سيتم رفعها كما هي'
          : 'Original kept: compression did not succeed, so the original will be uploaded';
    }
    // One statement, no third number: the before-and-after pair on the line
    // below already carries the sizes, and a bare "— 68 KB" here read as a
    // third, contradictory size.
    return arabic
        ? 'مضغوطة ${extension.toUpperCase()} بجودة 80'
        : 'Compressed ${extension.toUpperCase()} at quality 80';
  }

  static String _mb(int bytes) {
    final mb = bytes / (1024 * 1024);
    if (mb >= 1) return mb.toStringAsFixed(1);
    return (bytes / 1024).toStringAsFixed(0) + ' KB';
  }
}

/// Compresses a prescription photo for upload.
///
/// A prescription has to stay readable for the pharmacist, so this is a light
/// touch: long side capped at 1800 px, WebP at quality 80, and nothing is
/// upscaled or shrunk if it is already small.
class PrescriptionImageCompressor {
  static const int maxLongSide = 1800;
  static const int webpQuality = 80;
  static const int jpegFallbackQuality = 85;

  /// Returns a photo whose [file] is the compressed version when it worked, or
  /// the original when it did not. Never throws.
  static Future<PrescriptionPhoto> prepare(File original) async {
    int originalBytes;
    try {
      originalBytes = await original.length();
    } catch (_) {
      originalBytes = 0;
    }

    final fallback = PrescriptionPhoto(
      file: original,
      originalFile: original,
      bytes: originalBytes,
      originalBytes: originalBytes,
      extension: _extensionOf(original.path),
      compressed: false,
    );

    try {
      final size = await _decodeSize(original);
      if (size == null) return fallback;

      final target = _targetSize(size.$1, size.$2);

      // WebP first, as the tip says. JPEG only if WebP returns nothing.
      for (final attempt in <(CompressFormat, String, int)>[
        (CompressFormat.webp, 'webp', webpQuality),
        (CompressFormat.jpeg, 'jpg', jpegFallbackQuality),
      ]) {
        final bytes = await _encode(
          original,
          target.$1,
          target.$2,
          attempt.$1,
          attempt.$3,
        );
        if (bytes == null || bytes.isEmpty) continue;
        final written = await _write(original, bytes, attempt.$2);
        if (written == null) continue;
        final length = await written.length();
        if (length <= 0) continue;
        return PrescriptionPhoto(
          file: written,
          originalFile: original,
          bytes: length,
          originalBytes: originalBytes,
          extension: attempt.$2,
          compressed: true,
        );
      }
    } catch (e) {
      debugPrint('PrescriptionImageCompressor.prepare failed: $e');
    }
    return fallback;
  }

  /// Target dimensions for the plugin.
  ///
  /// minWidth/minHeight are floors, not maximums: the plugin scales by
  /// `max(1, min(w/minWidth, h/minHeight))`, so both sides have to be derived
  /// from the photo's own aspect ratio or a non-square photo stops at the
  /// wrong side. Passing the source dimensions when it is already small keeps
  /// the scale at 1, so nothing is upscaled and nothing is shrunk.
  static (int, int) _targetSize(int width, int height) {
    final longSide = width >= height ? width : height;
    if (longSide <= maxLongSide) return (width, height);
    final scale = maxLongSide / longSide;
    final w = (width * scale).round().clamp(1, maxLongSide);
    final h = (height * scale).round().clamp(1, maxLongSide);
    return (w, h);
  }

  static Future<(int, int)?> _decodeSize(File file) async {
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final w = frame.image.width;
    final h = frame.image.height;
    frame.image.dispose();
    codec.dispose();
    if (w <= 0 || h <= 0) return null;
    return (w, h);
  }

  static Future<Uint8List?> _encode(
    File source,
    int width,
    int height,
    CompressFormat format,
    int quality,
  ) async {
    try {
      // keepExif stays false: metadata, location included, is dropped.
      return await FlutterImageCompress.compressWithFile(
        source.path,
        minWidth: width,
        minHeight: height,
        quality: quality,
        format: format,
        keepExif: false,
      );
    } catch (e) {
      debugPrint('PrescriptionImageCompressor._encode $format failed: $e');
      return null;
    }
  }

  static Future<File?> _write(
    File source,
    Uint8List bytes,
    String extension,
  ) async {
    try {
      final name = source.path.split(Platform.pathSeparator).last;
      final stem = name.contains('.')
          ? name.substring(0, name.lastIndexOf('.'))
          : name;
      final out = File('${source.parent.path}/${stem}_rx.$extension');
      await out.writeAsBytes(bytes, flush: true);
      return out;
    } catch (e) {
      debugPrint('PrescriptionImageCompressor._write failed: $e');
      return null;
    }
  }

  static String _extensionOf(String path) {
    final name = path.split(Platform.pathSeparator).last;
    if (!name.contains('.')) return 'jpg';
    return name.split('.').last.toLowerCase();
  }
}
