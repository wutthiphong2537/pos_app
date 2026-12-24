import 'package:app_design_system/app_design_system.dart';
import 'package:barcode/barcode.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sales/sales.dart';

/// Thermal-slip preview using the same print lines as the tablet printer.
class ReceiptPreview extends StatelessWidget {
  const ReceiptPreview({
    super.key,
    required this.store,
    required this.layout,
    required this.paperWidthMm,
  });

  final StoreSettings store;
  final ReceiptLayout layout;
  final int paperWidthMm;

  @override
  Widget build(BuildContext context) {
    final lines = ReceiptBlockRenderer.render(
      CompletedSaleEntity.sample(),
      store: store,
      layout: layout,
      paperWidthMm: paperWidthMm,
    );
    final width = paperWidthMm >= 80 ? 302.0 : 228.0;
    final feed = layout.bottomFeedPx.clamp(24, 80).toDouble();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: width,
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF8),
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: const Color(0xFFE4DDD0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final line in lines) _ReceiptPreviewLine(line: line),
              SizedBox(height: feed),
              if (layout.cutPaper)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    '- - - - - - - - - - - - - -',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppFonts.prompt,
                      fontSize: 11,
                      color: Colors.black45,
                      letterSpacing: 1,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.sm.h),
        Text(
          'กระดาษ $paperWidthMm mm · ข้อมูลตัวอย่างตามที่พิมพ์จริง',
          style: AppTypography.captionM.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ReceiptPreviewLine extends StatelessWidget {
  const _ReceiptPreviewLine({required this.line});

  final ReceiptPrintLine line;

  @override
  Widget build(BuildContext context) {
    switch (line.kind) {
      case ReceiptPrintLineKind.feed:
        return const SizedBox(height: 10);
      case ReceiptPrintLineKind.barcode:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: _Code128Preview(data: line.text),
        );
      case ReceiptPrintLineKind.qr:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: QrImageView(
              data: line.text,
              size: 112,
              padding: EdgeInsets.zero,
              backgroundColor: Colors.white,
            ),
          ),
        );
      case ReceiptPrintLineKind.rule:
      case ReceiptPrintLineKind.text:
        return _ReceiptPreviewText(line: line);
    }
  }
}

class _ReceiptPreviewText extends StatelessWidget {
  const _ReceiptPreviewText({required this.line});

  final ReceiptPrintLine line;

  @override
  Widget build(BuildContext context) {
    final align = switch (line.align) {
      'center' => TextAlign.center,
      'right' => TextAlign.right,
      _ => TextAlign.left,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Text(
        line.text,
        textAlign: align,
        style: TextStyle(
          fontFamily: AppFonts.prompt,
          fontSize: (13 * line.fontScale).clamp(10, 22),
          height: 1.25,
          fontWeight: line.bold ? FontWeight.w700 : FontWeight.w400,
          color: Colors.black87,
        ),
      ),
    );
  }
}

class _Code128Preview extends StatelessWidget {
  const _Code128Preview({required this.data});

  final String data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 46,
          width: double.infinity,
          child: CustomPaint(painter: _Code128Painter(data)),
        ),
        const SizedBox(height: 4),
        Text(
          data,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppFonts.prompt,
            fontSize: 11,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _Code128Painter extends CustomPainter {
  const _Code128Painter(this.data);

  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    try {
      final barcode = Barcode.code128();
      for (final element in barcode.make(
        data,
        width: size.width,
        height: size.height,
      )) {
        if (element is BarcodeBar && element.black) {
          canvas.drawRect(
            Rect.fromLTWH(
              element.left,
              element.top,
              element.width,
              element.height,
            ),
            paint,
          );
        }
      }
    } on Object {
      // Invalid payload: leave the human-readable code under an empty bar area.
    }
  }

  @override
  bool shouldRepaint(covariant _Code128Painter oldDelegate) =>
      oldDelegate.data != data;
}
