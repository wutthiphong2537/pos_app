import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../widgets/label_preview.dart';
import '../widgets/shelf_label_settings_view.dart';

class LabelPrintSettingsPage extends StatefulWidget {
  const LabelPrintSettingsPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LabelPrintSettingsPage()),
    );
  }

  @override
  State<LabelPrintSettingsPage> createState() => _LabelPrintSettingsPageState();
}

class _LabelPrintSettingsPageState extends State<LabelPrintSettingsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  PrintProfile? _priceProfile;
  StoreSettings _store = const StoreSettings();
  var _loading = true;
  String? _message;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    unawaited(_load());
  }

  Future<void> _load() async {
    final getActive = GetIt.I<GetActivePrintProfileUseCase>();
    final price = await getActive(PrintDocumentKind.priceTag);
    final store = await GetIt.I<GetStoreSettingsUseCase>()();
    if (!mounted) return;
    setState(() {
      _priceProfile = price;
      _store = store;
      _loading = false;
    });
  }

  Future<void> _savePrice(PriceTagLayout layout) async {
    final profile = _priceProfile;
    if (profile == null) return;
    final saved = await GetIt.I<SavePrintProfileUseCase>()(
      profile.copyWith(
        priceTagLayout: layout,
        isActive: true,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    if (!mounted) return;
    setState(() {
      _priceProfile = saved;
      _message = 'บันทึกโปรไฟล์ป้ายราคาแล้ว';
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('ป้ายราคา / ป้ายชั้นวาง'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.highlightDark,
          tabs: const [
            Tab(text: 'ป้ายราคา'),
            Tab(text: 'ป้ายชั้นวาง'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_message != null)
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.md.w),
                    child: Text(_message!, style: AppTypography.bodyM),
                  ),
                Expanded(
                  child: TabBarView(
                    controller: _tabs,
                    children: [
                      _PriceTagEditor(
                        layout:
                            _priceProfile?.priceTagLayout ??
                            PriceTagLayout.defaults(),
                        store: _store,
                        onSave: _savePrice,
                      ),
                      const ShelfLabelSettingsView(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _PriceTagEditor extends StatefulWidget {
  const _PriceTagEditor({
    required this.layout,
    required this.store,
    required this.onSave,
  });

  final PriceTagLayout layout;
  final StoreSettings store;
  final Future<void> Function(PriceTagLayout layout) onSave;

  @override
  State<_PriceTagEditor> createState() => _PriceTagEditorState();
}

class _PriceTagEditorState extends State<_PriceTagEditor> {
  late PriceTagLayout _layout = widget.layout;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 3,
          child: ListView(
            padding: EdgeInsets.all(AppSpacing.xl.w),
            children: [
              Text(
                'พิมพ์เป็น PDF A4 จากหน้าสินค้า (รายการที่แสดง)',
                style: AppTypography.bodyM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppSpacing.lg.h),
              CommonDropdown<String>(
                label: 'ตารางบน A4',
                value: '${_layout.gridColumns}x${_layout.gridRows}',
                items: const [
                  CommonDropdownOption(value: '2x4', label: '2 × 4'),
                  CommonDropdownOption(value: '3x8', label: '3 × 8'),
                  CommonDropdownOption(value: '4x10', label: '4 × 10'),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  final parts = v.split('x');
                  setState(() {
                    _layout = _layout.copyWith(
                      gridColumns: int.parse(parts[0]),
                      gridRows: int.parse(parts[1]),
                    );
                  });
                },
              ),
              _toggle('แสดงชื่อร้าน', _layout.showStoreName, (v) {
                setState(() => _layout = _layout.copyWith(showStoreName: v));
              }),
              _toggle('แสดงชื่อสินค้า', _layout.showName, (v) {
                setState(() => _layout = _layout.copyWith(showName: v));
              }),
              _toggle('แสดงบาร์โค้ด', _layout.showBarcode, (v) {
                setState(() => _layout = _layout.copyWith(showBarcode: v));
              }),
              _toggle('แสดง SKU', _layout.showSku, (v) {
                setState(() => _layout = _layout.copyWith(showSku: v));
              }),
              _toggle('แสดงราคา', _layout.showPrice, (v) {
                setState(() => _layout = _layout.copyWith(showPrice: v));
              }),
              _toggle('แสดงหน่วย', _layout.showUnit, (v) {
                setState(() => _layout = _layout.copyWith(showUnit: v));
              }),
              SizedBox(height: AppSpacing.lg.h),
              CommonButton(
                label: 'บันทึกโปรไฟล์',
                expand: false,
                onPressed: () => widget.onSave(_layout),
              ),
            ],
          ),
        ),
        Container(
          width: 320,
          color: AppColors.surface,
          padding: EdgeInsets.all(AppSpacing.lg.w),
          child: PriceTagPreview(layout: _layout, store: widget.store),
        ),
      ],
    );
  }
}

Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
  return SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label, style: AppTypography.bodyM),
    value: value,
    onChanged: onChanged,
  );
}
