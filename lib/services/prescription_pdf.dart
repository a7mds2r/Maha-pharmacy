import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';

/// What came back from the PDF picker.
enum PdfPickStatus {
  picked,
  cancelled,

  /// The bytes are not a PDF, whatever the name said.
  notPdf,

  /// The PDF asks for a password, so the pharmacist cannot open it.
  encrypted,

  /// The PDF has no end-of-file marker: it was cut short or damaged.
  corrupt,

  /// Bigger than the upload ceiling.
  tooLarge,

  /// The picker or the file system failed.
  failed,
}

/// A picked PDF prescription. Unlike a photo it is never re-encoded: what the
/// customer chose is what the pharmacist gets.
@immutable
class PrescriptionPdf {
  const PrescriptionPdf({
    required this.file,
    required this.bytes,
    required this.name,
  });

  final File file;
  final int bytes;
  final String name;

  /// Its size as it is, with no before-and-after: nothing was compressed.
  String sizeLabel(bool arabic) => 'PDF · ${_size(bytes)}';

  static String _size(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final mb = bytes / (1024 * 1024);
    if (mb >= 1) return '${mb.toStringAsFixed(1)} MB';
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }
}

/// Result of one pick attempt.
@immutable
class PrescriptionPdfPick {
  const PrescriptionPdfPick(this.status, {this.pdf});

  final PdfPickStatus status;
  final PrescriptionPdf? pdf;

  bool get ok => status == PdfPickStatus.picked && pdf != null;

  /// What the customer is told when the pick did not work. Nothing is uploaded
  /// on these paths.
  String message(bool arabic) {
    switch (status) {
      case PdfPickStatus.picked:
        return arabic ? 'تم اختيار ملف الروشتة' : 'Prescription PDF selected';
      case PdfPickStatus.cancelled:
        return '';
      case PdfPickStatus.notPdf:
        return arabic
            ? 'الملف ده مش PDF. اختار ملف روشتة بصيغة PDF.'
            : 'That file is not a PDF. Choose a PDF prescription.';
      case PdfPickStatus.encrypted:
        return arabic
            ? 'ملف الـ PDF محمي بكلمة سر، والصيدلي مش هيقدر يفتحه. ابعته صورة، أو شيل الباسورد وارفع تاني.'
            : 'That PDF is password protected, so the pharmacist cannot open it. Send a photo, or remove the password and try again.';
      case PdfPickStatus.corrupt:
        return arabic
            ? 'ملف الـ PDF ناقص أو تالف. جرّب تنزّله تاني أو ابعته صورة.'
            : 'That PDF is incomplete or damaged. Download it again or send a photo.';
      case PdfPickStatus.tooLarge:
        return arabic
            ? 'الملف أكبر من ٢٥ ميجابايت. ارفع ملف أصغر.'
            : 'That file is larger than 25 MB. Upload a smaller one.';
      case PdfPickStatus.failed:
        return arabic
            ? 'مش قادرين نقرأ الملف. جرّب تاني أو ابعته صورة.'
            : 'We could not read that file. Try again or send a photo.';
    }
  }
}

/// Picks a PDF prescription and checks it before anything is uploaded.
class PrescriptionPdfPicker {
  static const int maxBytes = 25 * 1024 * 1024;

  /// 25 MB, the same ceiling the upload function enforces.
  static Future<PrescriptionPdfPick> pick() async {
    try {
      // The system document picker, filtered to PDF. file_selector is the
      // official plugin and uses the platform picker directly; it does not
      // pull the jni chain that file_picker does.
      const typeGroup = XTypeGroup(
        label: 'PDF',
        extensions: <String>['pdf'],
        mimeTypes: <String>['application/pdf'],
        uniformTypeIdentifiers: <String>['com.adobe.pdf'],
      );
      final picked = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]);

      if (picked == null) {
        return const PrescriptionPdfPick(PdfPickStatus.cancelled);
      }

      final path = picked.path;
      if (path.isEmpty) {
        return const PrescriptionPdfPick(PdfPickStatus.failed);
      }

      return await inspect(File(path), name: picked.name);
    } catch (e) {
      debugPrint('PrescriptionPdfPicker.pick error: $e');
      return const PrescriptionPdfPick(PdfPickStatus.failed);
    }
  }

  /// Checks a file the caller already has. Split out so the checks can be
  /// exercised without the platform picker.
  static Future<PrescriptionPdfPick> inspect(File file, {String? name}) async {
    try {
      final length = await file.length();
      if (length == 0) {
        return const PrescriptionPdfPick(PdfPickStatus.corrupt);
      }
      if (length > maxBytes) {
        return const PrescriptionPdfPick(PdfPickStatus.tooLarge);
      }

      final Uint8List bytes = await file.readAsBytes();
      final status = inspectBytes(bytes);
      if (status != PdfPickStatus.picked) {
        return PrescriptionPdfPick(status);
      }

      return PrescriptionPdfPick(
        PdfPickStatus.picked,
        pdf: PrescriptionPdf(
          file: file,
          bytes: length,
          name: (name == null || name.trim().isEmpty)
              ? file.path.split(Platform.pathSeparator).last
              : name,
        ),
      );
    } catch (e) {
      debugPrint('PrescriptionPdfPicker.inspect error: $e');
      return const PrescriptionPdfPick(PdfPickStatus.failed);
    }
  }

  /// The byte-level checks, in the order a reader would hit them.
  @visibleForTesting
  static PdfPickStatus inspectBytes(Uint8List bytes) {
    if (!_hasPdfHeader(bytes)) return PdfPickStatus.notPdf;
    // No closing marker means the file was cut short in transit or in storage.
    if (!_contains(bytes, _eofMarker)) return PdfPickStatus.corrupt;
    // A document with an encryption dictionary cannot be opened without the
    // password, which only the customer has.
    if (_contains(bytes, _encryptMarker)) return PdfPickStatus.encrypted;
    return PdfPickStatus.picked;
  }

  static const List<int> _header = <int>[0x25, 0x50, 0x44, 0x46, 0x2d]; // %PDF-
  static const List<int> _eofMarker = <int>[0x25, 0x25, 0x45, 0x4f, 0x46]; // %%EOF
  // "/Encrypt" as it appears in the trailer of a protected document. The
  // trailing slash of the old marker was wrong: the trailer writes "/Encrypt 12 0 R".
  static const List<int> _encryptMarker = <int>[
    0x2f, 0x45, 0x6e, 0x63, 0x72, 0x79, 0x70, 0x74, // /Encrypt
  ];

  static bool _hasPdfHeader(Uint8List bytes) {
    if (bytes.length < _header.length) return false;
    for (var i = 0; i < _header.length; i++) {
      if (bytes[i] != _header[i]) return false;
    }
    return true;
  }

  static bool _contains(Uint8List bytes, List<int> needle) {
    if (bytes.length < needle.length) return false;
    final first = needle[0];
    for (var i = 0; i <= bytes.length - needle.length; i++) {
      if (bytes[i] != first) continue;
      var match = true;
      for (var j = 1; j < needle.length; j++) {
        if (bytes[i + j] != needle[j]) {
          match = false;
          break;
        }
      }
      if (match) return true;
    }
    return false;
  }
}
