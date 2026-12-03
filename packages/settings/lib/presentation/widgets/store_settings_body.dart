import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

class StoreSettingsBody extends StatefulWidget {
  const StoreSettingsBody({super.key});

  @override
  State<StoreSettingsBody> createState() => _StoreSettingsBodyState();
}

class _StoreSettingsBodyState extends State<StoreSettingsBody> {
  final _name = TextEditingController();
  final _branch = TextEditingController();
  final _taxId = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  var _loading = true;
  var _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final settings = await GetIt.I<GetStoreSettingsUseCase>()();
    if (!mounted) return;
    setState(() {
      _name.text = settings.storeName;
      _branch.text = settings.branchLabel;
      _taxId.text = settings.taxId;
      _address.text = settings.address;
      _phone.text = settings.phone;
      _loading = false;
    });
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await GetIt.I<SaveStoreSettingsUseCase>()(
        StoreSettings(
          storeName: _name.text.trim().isEmpty
              ? StoreSettings.defaultStoreName
              : _name.text.trim(),
          branchLabel: _branch.text.trim(),
          taxId: _taxId.text.trim(),
          address: _address.text.trim(),
          phone: _phone.text.trim(),
        ),
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _message = 'บันทึกข้อมูลร้านแล้ว';
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _message = 'บันทึกไม่สำเร็จ: $error';
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _branch.dispose();
    _taxId.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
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
        CommonTextField(
          label: 'ชื่อร้าน',
          controller: _name,
          isRequired: true,
          hintText: 'ชื่อร้าน',
        ),
        SizedBox(height: AppSpacing.md.h),
        CommonTextField(
          label: 'สาขา',
          controller: _branch,
          hintText: 'สาขา / สำนักงานใหญ่',
        ),
        SizedBox(height: AppSpacing.md.h),
        CommonTextField(
          label: 'เลขผู้เสียภาษี',
          controller: _taxId,
          hintText: 'เลขผู้เสียภาษี',
          keyboardType: TextInputType.number,
        ),
        SizedBox(height: AppSpacing.md.h),
        CommonTextField(
          label: 'ที่อยู่',
          controller: _address,
          hintText: 'ที่อยู่ร้าน',
          maxLines: 2,
          minLines: 2,
        ),
        SizedBox(height: AppSpacing.md.h),
        CommonTextField(
          label: 'เบอร์โทร',
          controller: _phone,
          hintText: 'เบอร์โทร',
          keyboardType: TextInputType.phone,
        ),
        SizedBox(height: AppSpacing.lg.h),
        CommonButton(
          label: 'บันทึก',
          expand: false,
          isLoading: _saving,
          onPressed: _saving ? null : () => unawaited(_save()),
        ),
        if (_message != null) ...[
          SizedBox(height: AppSpacing.sm.h),
          Text(
            _message!,
            style: AppTypography.bodyM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
