import 'package:common/common.dart';
import 'package:flutter/widgets.dart';

import '../../core/labels/shelf_label_painter.dart';

/// Shows a shelf label exactly as it will print.
class ShelfLabelPreview extends StatelessWidget {
  const ShelfLabelPreview({
    required this.layout,
    required this.data,
    super.key,
  });

  final ShelfLabelLayout layout;
  final ShelfLabelData data;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: layout.widthMm / layout.heightMm,
    child: RepaintBoundary(
      child: CustomPaint(painter: _Painter(ShelfLabelPainter(layout, data))),
    ),
  );
}

class _Painter extends CustomPainter {
  _Painter(this.painter);

  final ShelfLabelPainter painter;

  @override
  void paint(Canvas canvas, Size size) =>
      painter.paint(canvas, size.width / painter.layout.widthMm);

  @override
  bool shouldRepaint(_Painter old) =>
      old.painter.layout != painter.layout || old.painter.data != painter.data;
}
