import 'dart:typed_data';

import 'package:barcode/barcode.dart';
import 'package:injectable/injectable.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/entities/location_label_entity.dart';

@injectable
class LocationLabelsPdfGenerator {
  Future<Uint8List> generate(List<LocationLabelEntity> labels) async {
    final doc = pw.Document();

    const labelsPerPage = 4;
    for (var index = 0; index < labels.length; index += labelsPerPage) {
      final pageLabels = labels.sublist(
        index,
        index + labelsPerPage > labels.length
            ? labels.length
            : index + labelsPerPage,
      );

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (context) => pw.GridView(
            crossAxisCount: 2,
            childAspectRatio: 1.1,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: pageLabels.map(_buildLabel).toList(),
          ),
        ),
      );
    }

    return doc.save();
  }

  pw.Widget _buildLabel(LocationLabelEntity label) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey700),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.BarcodeWidget(
            barcode: Barcode.qrCode(),
            data: label.qrPayload,
            width: 96,
            height: 96,
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            label.code,
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            label.name,
            style: const pw.TextStyle(fontSize: 12),
            textAlign: pw.TextAlign.center,
          ),
          if (label.zone != null && label.zone!.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              'โซน: ${label.zone}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}
