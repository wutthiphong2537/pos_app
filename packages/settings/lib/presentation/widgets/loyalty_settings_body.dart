import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:sales/sales.dart';

class LoyaltySettingsBody extends StatefulWidget {
  const LoyaltySettingsBody({super.key});

  @override
  State<LoyaltySettingsBody> createState() => _LoyaltySettingsBodyState();
}

class _LoyaltySettingsBodyState extends State<LoyaltySettingsBody> {
  var _earnEnabled = true;
  var _redeemEnabled = true;
  final _earnController = TextEditingController(text: '25');
  final _redeemController = TextEditingController(text: '1');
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
    _earnController.dispose();
    _redeemController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rules = await GetIt.I<CustomerRepository>().getLoyaltyRules();
    if (!mounted) return;
    setState(() {
      _earnEnabled = rules.earnEnabled;
      _redeemEnabled = rules.redeemEnabled;
      _earnController.text = '${rules.earnBahtPerPoint}';
      _redeemController.text = '${rules.redeemBahtPerPoint}';
      _loading = false;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await GetIt.I<CustomerRepository>().saveLoyaltyRules(
        LoyaltyRules(
          earnEnabled: _earnEnabled,
          earnBahtPerPoint: int.tryParse(_earnController.text) ?? 0,
          redeemEnabled: _redeemEnabled,
          redeemBahtPerPoint: int.tryParse(_redeemController.text) ?? 0,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('บันทึกตั้งค่าแต้มแล้ว และกำลังส่งขึ้น Firebase'),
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
          title: const Text('เปิดสะสมแต้ม'),
          value: _earnEnabled,
          onChanged: (value) => setState(() => _earnEnabled = value),
        ),
        CommonTextField(
          controller: _earnController,
          label: 'บาทต่อ 1 แต้ม (สะสม)',
          enabled: _earnEnabled && !_saving,
          keyboardType: TextInputType.number,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('เปิดใช้แต้ม'),
          value: _redeemEnabled,
          onChanged: (value) => setState(() => _redeemEnabled = value),
        ),
        CommonTextField(
          controller: _redeemController,
          label: 'มูลค่า 1 แต้มเป็นบาท',
          enabled: _redeemEnabled && !_saving,
          keyboardType: TextInputType.number,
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
