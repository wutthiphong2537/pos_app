import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:sales/sales.dart';

class ManualDiscountSettingsBody extends StatefulWidget {
  const ManualDiscountSettingsBody({super.key});

  @override
  State<ManualDiscountSettingsBody> createState() =>
      _ManualDiscountSettingsBodyState();
}

class _ManualDiscountSettingsBodyState
    extends State<ManualDiscountSettingsBody> {
  var _enabled = true;
  var _requireReason = true;
  final _lineController = TextEditingController(text: '20');
  final _billController = TextEditingController(text: '50');
  final _totalController = TextEditingController(text: '50');
  var _loading = true;
  var _saving = false;
  StreamSubscription<void>? _settingsSub;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    _settingsSub = GetIt.I<SyncService>().settingsChangedStream.listen((_) {
      if (_saving) return;
      unawaited(_load());
    });
  }

  @override
  void dispose() {
    unawaited(_settingsSub?.cancel());
    _lineController.dispose();
    _billController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rules = await GetIt.I<ManualDiscountRepository>().getRules();
    if (!mounted) return;
    setState(() {
      _enabled = rules.enabled;
      _requireReason = rules.requireReason;
      _lineController.text = rules.cashierMaxLineBaht.toStringAsFixed(2);
      _billController.text = rules.cashierMaxBillBaht.toStringAsFixed(2);
      _totalController.text = rules.cashierMaxTotalBaht.toStringAsFixed(2);
      _loading = false;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await GetIt.I<ManualDiscountRepository>().saveRules(
        ManualDiscountRules(
          enabled: _enabled,
          requireReason: _requireReason,
          cashierMaxLineBaht: double.tryParse(_lineController.text) ?? -1,
          cashierMaxBillBaht: double.tryParse(_billController.text) ?? -1,
          cashierMaxTotalBaht: double.tryParse(_totalController.text) ?? -1,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('บันทึกตั้งค่าลดมือแล้ว และกำลังส่งขึ้น Firebase'),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('เปิดให้ลดมือ'),
          subtitle: const Text(
            'ใส่ส่วนลดเกินวงเงินไม่ได้ ทั้งแคชเชียร์และผู้จัดการ',
          ),
          value: _enabled,
          onChanged: (value) => setState(() => _enabled = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('บังคับระบุเหตุผล'),
          value: _requireReason,
          onChanged: _enabled
              ? (value) => setState(() => _requireReason = value)
              : null,
        ),
        CommonTextField(
          controller: _lineController,
          label: 'วงเงินลดรายชิ้น (บาท)',
          enabled: _enabled && !_saving,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        CommonTextField(
          controller: _billController,
          label: 'วงเงินลดท้ายบิล (บาท)',
          enabled: _enabled && !_saving,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        CommonTextField(
          controller: _totalController,
          label: 'วงเงินรวมลดมือต่อบิล (บาท)',
          enabled: _enabled && !_saving,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        SizedBox(height: AppSpacing.md.h),
        CommonButton(
          label: 'บันทึก',
          expand: false,
          isLoading: _saving,
          onPressed: _saving ? null : () => unawaited(_save()),
        ),
      ],
    );
  }
}
