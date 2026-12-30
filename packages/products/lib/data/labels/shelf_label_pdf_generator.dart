import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:common/common.dart';
import 'package:injectable/injectable.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/labels/shelf_label_painter.dart';
import '../../domain/entities/shelf_label_print.dart';

/// Lays shelf labels out on A4 at their real millimetre size. Each label is
/// rasterised with Flutter's text engine so Thai vowels and tone marks shape
/// correctly, which the `pdf` text layout cannot do.
@injectable
class ShelfLabelPdfGenerator {
  /// About 300 dpi.
  static const _pxPerMm = 12.0;
  static const _maxSidePx = 1800.0;

  Future<Uint8List> generate({
    required ShelfLabelLayout layout,
    required List<ShelfLabelPrintItem> items,
  }) async {
    final sheet = layout.sheet;
    final cells = <pw.ImageProvider>[];
    for (final item in items) {
      if (item.copies <= 0) continue;
      final image = pw.MemoryImage(await _render(layout, item.data));
      cells.addAll(List.filled(item.copies, image));
    }

    const mm = PdfPageFormat.mm;
    final doc = pw.Document();
    for (var start = 0; start < cells.length; start += sheet.perPage) {
      final page = cells.sublist(
        start,
        math.min(start + sheet.perPage, cells.length),
      );
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Stack(
            children: [
              pw.SizedBox(
                width: PdfPageFormat.a4.width,
                height: PdfPageFormat.a4.height,
              ),
              for (var i = 0; i < page.length; i++)
                pw.Positioned(
                  left:
                      (sheet.offsetX +
                          (i % sheet.columns) *
                              (layout.widthMm + layout.gapMm)) *
                      mm,
                  top:
                      (sheet.offsetY +
                          (i ~/ sheet.columns) *
                              (layout.heightMm + layout.gapMm)) *
                      mm,
                  child: pw.Image(
                    page[i],
                    width: layout.widthMm * mm,
                    height: layout.heightMm * mm,
                    fit: pw.BoxFit.fill,
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return doc.save();
  }

  Future<Uint8List> _render(
    ShelfLabelLayout layout,
    ShelfLabelData data,
  ) async {
    final scale = math.min(
      _pxPerMm,
      _maxSidePx / math.max(layout.widthMm, layout.heightMm),
    );
    final recorder = ui.PictureRecorder();
    ShelfLabelPainter(layout, data).paint(ui.Canvas(recorder), scale);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (layout.widthMm * scale).floor(),
      (layout.heightMm * scale).floor(),
    );
    picture.dispose();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (bytes == null) throw StateError('สร้างรูปป้ายไม่สำเร็จ');
    return bytes.buffer.asUint8List();
  }
}
