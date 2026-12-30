import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../domain/entities/product_entity.dart';
import '../../domain/entities/shelf_label_print.dart';
import '../bloc/shelf_label_print/shelf_label_print_bloc.dart';
import '../bloc/shelf_label_print/shelf_label_print_event.dart';
import '../bloc/shelf_label_print/shelf_label_print_state.dart';
import 'shelf_label_preview.dart';

final _orange = Pastel.of('orange');
final _blue = Pastel.of('blue');
final _purple = Pastel.of('purple');
final _green = Pastel.of('green');

/// Pick products, copies, and a web-designed profile, then print.
Future<void> showShelfLabelPrintDialog(
  BuildContext context, {
  required List<ProductEntity> products,
  String query = '',
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider(
      create: (_) =>
          GetIt.I<ShelfLabelPrintBloc>()
            ..add(ShelfLabelPrintStarted(products, query: query)),
      child: ShelfLabelPrintDialog(initialQuery: query),
    ),
  );
}

class ShelfLabelPrintDialog extends StatelessWidget {
  const ShelfLabelPrintDialog({this.initialQuery = '', super.key});

  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: PastelColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 20.h),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: SizedBox(
        width: 920.w,
        height: 680.h,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Header(),
            Expanded(
              child: BlocBuilder<ShelfLabelPrintBloc, ShelfLabelPrintState>(
                builder: (context, state) => switch (state) {
                  ShelfLabelPrintLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  ShelfLabelPrintFailure(:final message) => Center(
                    child: PastelErrorBanner(message: message),
                  ),
                  ShelfLabelPrintReady() => Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 11,
                        child: _PickerPane(
                          state: state,
                          initialQuery: initialQuery,
                        ),
                      ),
                      const VerticalDivider(
                        width: 1,
                        color: PastelColors.border,
                      ),
                      Expanded(flex: 9, child: _OutputPane(state: state)),
                    ],
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(gradient: Pastel.surface(_orange)),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
      child: Row(
        children: [
          PastelIconTile(palette: _orange, icon: Icons.sell_rounded, size: 40),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'พิมพ์ป้ายชั้นวาง',
                  style: AppTypography.headingH3.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: _orange.ink,
                  ),
                ),
                Text(
                  'เลือกสินค้าและจำนวน แล้วพิมพ์ลงกระดาษ A4',
                  style: AppTypography.bodyS.copyWith(color: _orange.muted),
                ),
              ],
            ),
          ),
          PastelIconButton(
            icon: Icons.close_rounded,
            tooltip: 'ปิด',
            palette: _orange,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  );
}

void _add(BuildContext context, ShelfLabelPrintEvent event) =>
    context.read<ShelfLabelPrintBloc>().add(event);

class _PickerPane extends StatefulWidget {
  const _PickerPane({required this.state, required this.initialQuery});

  final ShelfLabelPrintReady state;
  final String initialQuery;

  @override
  State<_PickerPane> createState() => _PickerPaneState();
}

class _PickerPaneState extends State<_PickerPane> {
  late final _search = TextEditingController(text: widget.initialQuery);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// A scanner ends with Enter: add one copy of the exact match.
  void _onScan(String value) {
    final code = value.trim();
    if (code.isEmpty) return;
    final match = widget.state.products
        .where((p) => p.barcode == code || p.sku == code)
        .firstOrNull;
    if (match == null) return;
    _add(
      context,
      ShelfLabelCopiesChanged(match.id, widget.state.copiesOf(match.id) + 1),
    );
    _search.clear();
    _add(context, const ShelfLabelSearchChanged(''));
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final visible = state.visible;
    return Padding(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _search,
            style: AppTypography.bodyM,
            decoration: pastelInputDecoration(
              _blue,
              hintText: 'ค้นหาชื่อ SKU หรือสแกนบาร์โค้ด',
              prefixIcon: Icon(Icons.search_rounded, color: _blue.accentDark),
            ),
            onChanged: (v) => _add(context, ShelfLabelSearchChanged(v)),
            onSubmitted: _onScan,
            onEditingComplete: () {},
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: [
              PastelChoiceChip(
                label: 'เลือกทั้งหมด (${visible.length})',
                palette: _blue,
                selected: false,
                onTap: () =>
                    _add(context, const ShelfLabelBulkCopiesChanged(1)),
              ),
              PastelChoiceChip(
                label: 'ล้างที่เลือก',
                palette: _blue,
                selected: false,
                onTap: () =>
                    _add(context, const ShelfLabelBulkCopiesChanged(0)),
              ),
              PastelChoiceChip(
                label: 'เฉพาะที่เลือก (${state.copies.length})',
                palette: _green,
                selected: state.selectedOnly,
                onTap: () =>
                    _add(context, const ShelfLabelSelectedOnlyToggled()),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Expanded(
            child: visible.isEmpty
                ? Center(
                    child: Text(
                      'ไม่พบสินค้า',
                      style: AppTypography.bodyM.copyWith(
                        color: PastelColors.muted,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => SizedBox(height: 6.h),
                    itemBuilder: (context, i) {
                      final product = visible[i];
                      final layout = state.profile.layout;
                      return _ProductRow(
                        key: ValueKey(product.id),
                        product: product,
                        copies: state.copiesOf(product.id),
                        previewing: state.previewId == product.id,
                        promo: layout.usesPromo
                            ? state.context.dataFor(product, layout).promo
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.copies,
    required this.previewing,
    required this.promo,
    super.key,
  });

  final ProductEntity product;
  final int copies;
  final bool previewing;
  final ShelfLabelPromo? promo;

  void _set(BuildContext context, int value) =>
      _add(context, ShelfLabelCopiesChanged(product.id, value));

  @override
  Widget build(BuildContext context) {
    final selected = copies > 0;
    final price = formatShelfPrice((product.price * 100).round());
    return Material(
      color: selected ? _blue.slotBg : PastelColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: BorderSide(
          color: previewing
              ? _blue.accent
              : selected
              ? _blue.slotBorder
              : PastelColors.border,
          width: previewing ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => selected
            ? _add(context, ShelfLabelPreviewed(product.id))
            : _set(context, 1),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? _blue.accent : PastelColors.disabledInk,
                size: 22.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyM.copyWith(
                        fontWeight: FontWeight.w500,
                        color: PastelColors.ink,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '฿$price',
                          style: AppTypography.bodyS.copyWith(
                            color: PastelColors.muted,
                          ),
                        ),
                        if (promo != null) ...[
                          SizedBox(width: 6.w),
                          Flexible(
                            child: PastelChip(
                              label:
                                  '${shelfLabelGroupLabels[promo!.group]} ฿${formatShelfPrice(promo!.priceSatang)}',
                              background: _purple.bgFrom,
                              foreground: _purple.accentDark,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (selected) ...[
                PastelIconButton(
                  icon: Icons.remove_rounded,
                  tooltip: 'ลดจำนวน',
                  palette: _blue,
                  onPressed: () => _set(context, copies - 1),
                ),
                _CopiesField(
                  copies: copies,
                  onChanged: (v) => _set(context, v),
                ),
                PastelIconButton(
                  icon: Icons.add_rounded,
                  tooltip: 'เพิ่มจำนวน',
                  palette: _blue,
                  filled: true,
                  onPressed: copies < shelfLabelMaxCopies
                      ? () => _set(context, copies + 1)
                      : null,
                ),
              ] else
                SizedBox(height: 40.w),
            ],
          ),
        ),
      ),
    );
  }
}

class _CopiesField extends StatefulWidget {
  const _CopiesField({required this.copies, required this.onChanged});

  final int copies;
  final ValueChanged<int> onChanged;

  @override
  State<_CopiesField> createState() => _CopiesFieldState();
}

class _CopiesFieldState extends State<_CopiesField> {
  late final _controller = TextEditingController(text: '${widget.copies}');
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus) {
        _controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _controller.text.length,
        );
      } else {
        _controller.text = '${widget.copies}';
      }
    });
  }

  @override
  void didUpdateWidget(_CopiesField old) {
    super.didUpdateWidget(old);
    if (int.tryParse(_controller.text) != widget.copies) {
      _controller.text = '${widget.copies}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 44.w,
    child: TextField(
      controller: _controller,
      focusNode: _focus,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(2),
      ],
      style: AppTypography.bodyM.copyWith(
        fontWeight: FontWeight.w700,
        color: _blue.ink,
      ),
      decoration: const InputDecoration(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
      onChanged: (text) {
        final value = int.tryParse(text);
        if (value != null && value > 0) widget.onChanged(value);
      },
    ),
  );
}

class _OutputPane extends StatelessWidget {
  const _OutputPane({required this.state});

  final ShelfLabelPrintReady state;

  @override
  Widget build(BuildContext context) {
    final settings = state.context.settings;
    final profile = state.profile;
    final preview = state.preview;
    final canPrint = !state.busy && state.total > 0 && !state.overLimit;
    final error = state.overLimit
        ? 'พิมพ์ได้ครั้งละไม่เกิน $shelfLabelMaxTotal ดวง'
        : state.error;
    return Padding(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'แบบป้าย',
                    style: AppTypography.bodyM.copyWith(
                      fontWeight: FontWeight.w600,
                      color: PastelColors.ink,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 6.h,
                    children: [
                      for (final p in settings.profiles)
                        PastelChoiceChip(
                          label: p.name,
                          palette: _orange,
                          selected: p.id == profile.id,
                          onTap: () =>
                              _add(context, ShelfLabelProfileSelected(p.id)),
                        ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: _blue.slotBg,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: _blue.slotBorder),
                    ),
                    child: Column(
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: 240.h),
                          child: preview == null
                              ? Padding(
                                  padding: EdgeInsets.all(24.r),
                                  child: Text(
                                    'เลือกสินค้าเพื่อดูตัวอย่าง',
                                    style: AppTypography.bodyS.copyWith(
                                      color: _blue.muted,
                                    ),
                                  ),
                                )
                              : DecoratedBox(
                                  decoration: BoxDecoration(
                                    boxShadow: Pastel.shadow(_blue),
                                  ),
                                  child: ShelfLabelPreview(
                                    layout: profile.layout,
                                    data: preview,
                                  ),
                                ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          '${profile.layout.sizeLabel} · ${profile.layout.sheet.perPage} ดวงต่อแผ่น',
                          style: AppTypography.bodyS.copyWith(
                            color: _blue.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'ออกแบบป้ายได้ที่เว็บ › ตั้งค่า › ป้ายชั้นวาง',
                    style: AppTypography.captionM.copyWith(
                      color: PastelColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 10.h),
          if (error != null) ...[
            PastelErrorBanner(message: error),
            SizedBox(height: 8.h),
          ],
          PastelCard(
            palette: _green,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${state.copies.length} รายการ',
                    style: AppTypography.bodyM.copyWith(color: _green.muted),
                  ),
                ),
                Text(
                  '${state.total} ดวง · ${state.pages} แผ่น',
                  style: AppTypography.bodyM.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _green.ink,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: PastelButton(
                  label: 'แชร์ PDF',
                  icon: Icons.ios_share_rounded,
                  palette: _orange,
                  variant: PastelButtonVariant.secondary,
                  onPressed: canPrint
                      ? () => _add(
                          context,
                          const ShelfLabelPrintSubmitted(
                            ShelfLabelOutput.share,
                          ),
                        )
                      : null,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: PastelButton(
                  label: state.busy ? 'กำลังสร้าง…' : 'พิมพ์',
                  icon: Icons.print_rounded,
                  palette: _orange,
                  onPressed: canPrint
                      ? () => _add(
                          context,
                          const ShelfLabelPrintSubmitted(
                            ShelfLabelOutput.print,
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
