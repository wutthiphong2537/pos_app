import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';

class LabelSampleProduct {
  const LabelSampleProduct({
    this.name = 'น้ำดื่ม 600 มล.',
    this.price = 10,
    this.sku = 'SKU-001',
    this.barcode = '8850123456789',
    this.unit = 'ขวด',
  });

  final String name;
  final double price;
  final String sku;
  final String barcode;
  final String unit;
}

class PriceTagPreview extends StatelessWidget {
  const PriceTagPreview({
    super.key,
    required this.layout,
    required this.store,
    this.sample = const LabelSampleProduct(),
  });

  final PriceTagLayout layout;
  final StoreSettings store;
  final LabelSampleProduct sample;

  @override
  Widget build(BuildContext context) {
    return _LabelPreviewShell(
      title: 'ตัวอย่างป้ายราคา',
      subtitle: 'ตาราง ${layout.gridColumns} × ${layout.gridRows} บน A4',
      columns: layout.gridColumns,
      rows: layout.gridRows,
      card: _PriceTagCard(layout: layout, store: store, sample: sample),
    );
  }
}

class ShelfTagPreview extends StatelessWidget {
  const ShelfTagPreview({
    super.key,
    required this.layout,
    required this.store,
    this.sample = const LabelSampleProduct(),
  });

  final ShelfTagLayout layout;
  final StoreSettings store;
  final LabelSampleProduct sample;

  @override
  Widget build(BuildContext context) {
    return _LabelPreviewShell(
      title: 'ตัวอย่างป้ายชั้นวาง',
      subtitle: 'ตาราง ${layout.gridColumns} × ${layout.gridRows} บน A4',
      columns: layout.gridColumns,
      rows: layout.gridRows,
      card: _ShelfTagCard(layout: layout, store: store, sample: sample),
    );
  }
}

class _LabelPreviewShell extends StatelessWidget {
  const _LabelPreviewShell({
    required this.title,
    required this.subtitle,
    required this.columns,
    required this.rows,
    required this.card,
  });

  final String title;
  final String subtitle;
  final int columns;
  final int rows;
  final Widget card;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.headingH3),
        Text(
          subtitle,
          style: AppTypography.captionM.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: AppSpacing.md.h),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                card,
                SizedBox(height: AppSpacing.lg.h),
                Text(
                  'ตำแหน่งบนกระดาษ A4',
                  style: AppTypography.captionM.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: AppSpacing.sm.h),
                _A4GridHint(columns: columns, rows: rows),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PriceTagCard extends StatelessWidget {
  const _PriceTagCard({
    required this.layout,
    required this.store,
    required this.sample,
  });

  final PriceTagLayout layout;
  final StoreSettings store;
  final LabelSampleProduct sample;

  @override
  Widget build(BuildContext context) {
    final code = sample.barcode.isNotEmpty ? sample.barcode : sample.sku;
    return _TagCardFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (layout.showStoreName)
            Text(
              store.storeName.isEmpty ? 'POS MINI MART' : store.storeName,
              style: AppTypography.captionM,
              textAlign: TextAlign.center,
            ),
          if (layout.showName)
            Text(
              sample.name,
              style: AppTypography.bodyM.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          if (layout.showSku)
            Text('SKU: ${sample.sku}', style: AppTypography.captionM),
          if (layout.showPrice)
            Text(
              '${sample.price.toStringAsFixed(2)} ฿',
              style: AppTypography.headingH3.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          if (layout.showUnit && sample.unit.isNotEmpty)
            Text('/ ${sample.unit}', style: AppTypography.captionM),
          if (layout.showBarcode && code.isNotEmpty) ...[
            SizedBox(height: AppSpacing.sm.h),
            _BarcodeStub(data: code, height: 36),
          ],
        ],
      ),
    );
  }
}

class _ShelfTagCard extends StatelessWidget {
  const _ShelfTagCard({
    required this.layout,
    required this.store,
    required this.sample,
  });

  final ShelfTagLayout layout;
  final StoreSettings store;
  final LabelSampleProduct sample;

  @override
  Widget build(BuildContext context) {
    final code = sample.barcode.isNotEmpty ? sample.barcode : sample.sku;
    final priceStyle = layout.largePrice
        ? AppTypography.displayTitle
        : AppTypography.headingH3;
    return _TagCardFrame(
      borderWidth: 1.5,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            store.storeName.isEmpty ? 'POS MINI MART' : store.storeName,
            style: AppTypography.captionM,
            textAlign: TextAlign.center,
          ),
          if (layout.showName)
            Text(
              sample.name,
              style: AppTypography.bodyM.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          if (layout.showPrice)
            Text(
              '${sample.price.toStringAsFixed(2)} ฿',
              style: priceStyle,
            ),
          if (layout.showSku)
            Text('SKU: ${sample.sku}', style: AppTypography.captionM),
          if (layout.showBarcode && code.isNotEmpty) ...[
            SizedBox(height: AppSpacing.sm.h),
            _BarcodeStub(data: code, height: 44),
          ],
        ],
      ),
    );
  }
}

class _TagCardFrame extends StatelessWidget {
  const _TagCardFrame({
    required this.child,
    this.borderWidth = 1,
  });

  final Widget child;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _A4GridHint extends StatelessWidget {
  const _A4GridHint({required this.columns, required this.rows});

  final int columns;
  final int rows;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 210 / 297,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.outline),
        ),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns.clamp(1, 6),
            crossAxisSpacing: 3,
            mainAxisSpacing: 3,
            childAspectRatio: columns >= 3 ? 1.4 : 1.2,
          ),
          itemCount: (columns * rows).clamp(1, 40),
          itemBuilder: (_, index) => DecoratedBox(
            decoration: BoxDecoration(
              color: index == 0
                  ? AppColors.highlightDarkest.withValues(alpha: 0.25)
                  : AppColors.neutralLightMedium,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(
                color: index == 0
                    ? AppColors.highlightDarkest
                    : AppColors.outline.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarcodeStub extends StatelessWidget {
  const _BarcodeStub({required this.data, required this.height});

  final String data;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(painter: _BarcodePainter(data)),
        ),
        SizedBox(height: AppSpacing.xs.h),
        Text(data, style: AppTypography.captionM),
      ],
    );
  }
}

class _BarcodePainter extends CustomPainter {
  const _BarcodePainter(this.data);

  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black87;
    final seed = data.codeUnits.fold<int>(0, (a, b) => a + b);
    var x = 0.0;
    var i = 0;
    while (x < size.width) {
      final wide = ((seed + i) % 5) == 0;
      final barWidth = wide ? 3.0 : 1.5;
      if ((seed + i).isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, barWidth, size.height), paint);
      }
      x += barWidth + 1;
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) =>
      oldDelegate.data != data;
}
