import 'dart:math' as math;

import 'package:app_design_system/app_design_system.dart';
import 'package:barcode/barcode.dart';
import 'package:common/common.dart';
import 'package:flutter/painting.dart';

/// Draws a shelf label for both the on-screen preview and the printed PDF.
/// Constants mirror `SHELF_LABEL_DRAW` on the web.
class ShelfLabelPainter {
  const ShelfLabelPainter(this.layout, this.data);

  static const _mmPerPt = 25.4 / 72;
  static const _lineHeight = 1.3;
  static const _padMm = 0.8;
  static const _strokeMm = 0.3;
  static const _minFit = 0.4;
  static const _fitStep = 0.05;

  /// Text is laid out at a fixed scale so fitting ignores output resolution.
  static const _k = 10.0;
  static const _ink = Color(0xFF000000);
  static const _paper = Color(0xFFFFFFFF);

  final ShelfLabelLayout layout;
  final ShelfLabelData data;

  /// Paints at the canvas origin, [pxPerMm] pixels per millimetre.
  void paint(Canvas canvas, double pxPerMm) {
    final bounds = Rect.fromLTWH(
      0,
      0,
      layout.widthMm * _k,
      layout.heightMm * _k,
    );
    canvas
      ..save()
      ..scale(pxPerMm / _k)
      ..clipRect(bounds)
      ..drawRect(bounds, Paint()..color = _paper);
    for (final el in layout.elements) {
      final content = resolveShelfLabelContent(el, layout, data);
      if (content == null) continue;
      final rect = Rect.fromLTWH(el.x * _k, el.y * _k, el.w * _k, el.h * _k);
      canvas
        ..save()
        ..clipRect(rect);
      switch (el.type) {
        case ShelfLabelElementType.box:
          if (el.inverted) {
            canvas.drawRect(rect, Paint()..color = _ink);
          } else {
            _stroke(canvas, rect);
          }
        case ShelfLabelElementType.barcode:
          _barcode(canvas, el, rect, content);
        default:
          _text(canvas, el, rect, content);
      }
      canvas.restore();
    }
    if (layout.showBorder) _stroke(canvas, bounds);
    canvas.restore();
  }

  void _stroke(Canvas canvas, Rect rect) {
    const width = _strokeMm * _k;
    canvas.drawRect(
      rect.deflate(width / 2),
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  TextPainter _layoutText(
    ShelfLabelElement el,
    String text,
    double scale,
    double width, {
    Color color = _ink,
    int? maxLines,
    bool ellipsis = true,
  }) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: AppFonts.prompt,
          fontSize: el.fontSize * _mmPerPt * _k * scale,
          fontWeight: el.bold ? FontWeight.w700 : FontWeight.w400,
          height: _lineHeight,
          leadingDistribution: TextLeadingDistribution.even,
          color: color,
          decoration: el.strike && el.type != ShelfLabelElementType.barcode
              ? TextDecoration.lineThrough
              : TextDecoration.none,
          decorationColor: color,
        ),
      ),
      textAlign: switch (el.align) {
        ShelfLabelAlign.left => TextAlign.left,
        ShelfLabelAlign.center => TextAlign.center,
        ShelfLabelAlign.right => TextAlign.right,
      },
      textDirection: TextDirection.ltr,
      maxLines: maxLines ?? el.maxLines,
      ellipsis: ellipsis ? '…' : null,
    )..layout(minWidth: width, maxWidth: width);
  }

  double _fit(ShelfLabelElement el, String text, Size box) {
    if (!el.autoFit) return 1;
    var scale = 1.0;
    while (scale > _minFit + 0.001) {
      final probe = _layoutText(el, text, scale, box.width, ellipsis: false);
      final fits = !probe.didExceedMaxLines && probe.height <= box.height + 1;
      probe.dispose();
      if (fits) break;
      scale = ((scale - _fitStep) * 100).round() / 100;
    }
    return scale;
  }

  void _text(Canvas canvas, ShelfLabelElement el, Rect rect, String text) {
    if (el.inverted) {
      canvas.drawRect(rect, Paint()..color = _ink);
    } else if (el.border) {
      _stroke(canvas, rect);
    }
    final pad = el.inverted || el.border ? _padMm * _k : 0.0;
    final inner = Size(
      math.max(5, rect.width - pad * 2),
      math.max(5, rect.height - pad * 2),
    );
    final painter = _layoutText(
      el,
      text,
      _fit(el, text, inner),
      inner.width,
      color: el.inverted ? _paper : _ink,
    );
    final free = inner.height - painter.height;
    final dy = switch (el.vAlign) {
      ShelfLabelVAlign.top => 0.0,
      ShelfLabelVAlign.middle => free / 2,
      ShelfLabelVAlign.bottom => free,
    };
    painter
      ..paint(canvas, Offset(rect.left + pad, rect.top + pad + dy))
      ..dispose();
  }

  void _barcode(Canvas canvas, ShelfLabelElement el, Rect rect, String code) {
    canvas.drawRect(rect, Paint()..color = _paper);
    var barHeight = rect.height;
    if (el.showCode) {
      final painter = _layoutText(el, code, 1, rect.width, maxLines: 1);
      barHeight = math.max(0, rect.height - painter.height);
      painter
        ..paint(canvas, Offset(rect.left, rect.top + barHeight))
        ..dispose();
    }
    if (barHeight <= 0) return;
    final paint = Paint()
      ..color = _ink
      ..isAntiAlias = false;
    try {
      for (final bar in Barcode.code128().make(
        code,
        width: rect.width,
        height: barHeight,
      )) {
        if (bar is BarcodeBar && bar.black) {
          canvas.drawRect(
            Rect.fromLTWH(
              rect.left + bar.left,
              rect.top + bar.top,
              bar.width,
              bar.height,
            ),
            paint,
          );
        }
      }
    } on BarcodeException {
      // Leave the digits only when the code cannot be encoded.
    }
  }
}
