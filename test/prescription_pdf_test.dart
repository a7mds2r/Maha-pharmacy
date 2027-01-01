import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:maha_pharmacy/services/prescription_pdf.dart';

Uint8List _bytes(String text) => Uint8List.fromList(text.codeUnits);

void main() {
  group('PDF checks', () {
    test('a normal PDF passes', () {
      expect(
        PrescriptionPdfPicker.inspectBytes(
          _bytes('%PDF-1.4\n1 0 obj\n<<>>\nendobj\ntrailer\n%%EOF\n'),
        ),
        PdfPickStatus.picked,
      );
    });

    test('a file that is not a PDF is rejected', () {
      expect(
        PrescriptionPdfPicker.inspectBytes(_bytes('just some text, not a pdf')),
        PdfPickStatus.notPdf,
      );
      expect(
        PrescriptionPdfPicker.inspectBytes(
          Uint8List.fromList(<int>[0xff, 0xd8, 0xff, 0xe0, 0x00]),
        ),
        PdfPickStatus.notPdf,
      );
    });

    test('a truncated PDF is reported as damaged', () {
      expect(
        PrescriptionPdfPicker.inspectBytes(
          _bytes('%PDF-1.7\n1 0 obj\n<<>>\nendobj\n'),
        ),
        PdfPickStatus.corrupt,
      );
    });

    test('a password protected PDF is reported as encrypted', () {
      expect(
        PrescriptionPdfPicker.inspectBytes(
          _bytes('%PDF-1.7\n1 0 obj\n<<>>\nendobj\ntrailer\n<< /Encrypt 9 0 R >>\n%%EOF\n'),
        ),
        PdfPickStatus.encrypted,
      );
    });

    test('the header must be at the very start', () {
      expect(
        PrescriptionPdfPicker.inspectBytes(_bytes('junk%PDF-1.4\n%%EOF\n')),
        PdfPickStatus.notPdf,
      );
    });

    test('every failure has a message for the customer', () {
      for (final status in PdfPickStatus.values) {
        if (status == PdfPickStatus.cancelled) continue;
        final text = PrescriptionPdfPick(status).message(true);
        expect(text.trim(), isNotEmpty, reason: '$status has no message');
      }
    });
  });

  test('the demo PDF passes the checks and reports its own size', () async {
    final pick =
        await PrescriptionPdfPicker.inspect(File('tool/demo/prescription-sample.pdf'));
    expect(pick.ok, isTrue);
    expect(pick.pdf!.bytes, greaterThan(0));
    expect(pick.pdf!.sizeLabel(true), startsWith('PDF · '));
  });

  test('a file over the ceiling is refused before upload', () async {
    final big = File('${Directory.systemTemp.path}/rx-too-big.pdf');
    await big.writeAsBytes(
      Uint8List(PrescriptionPdfPicker.maxBytes + 1),
      flush: true,
    );
    final pick = await PrescriptionPdfPicker.inspect(big);
    expect(pick.status, PdfPickStatus.tooLarge);
    await big.delete();
  });
}
