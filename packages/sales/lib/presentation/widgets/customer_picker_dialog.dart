import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../domain/customer_group.dart';
import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/repositories/customer_repository.dart';

class CustomerPickerDialog extends StatefulWidget {
  const CustomerPickerDialog({super.key});

  static Future<CartCustomerEntity?> show(BuildContext context) {
    return showDialog<CartCustomerEntity>(
      context: context,
      builder: (_) => const CustomerPickerDialog(),
    );
  }

  @override
  State<CustomerPickerDialog> createState() => _CustomerPickerDialogState();
}

class _CustomerPickerDialogState extends State<CustomerPickerDialog> {
  final _searchController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  List<CartCustomerEntity> _results = const [];
  var _loading = false;
  String? _error;
  StreamSubscription<void>? _customersSub;

  @override
  void initState() {
    super.initState();
    unawaited(_search(''));
    _customersSub = GetIt.I<SyncService>().customersChangedStream.listen((_) {
      unawaited(_search(_searchController.text, showLoading: false));
    });
  }

  @override
  void dispose() {
    unawaited(_customersSub?.cancel());
    _searchController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _search(String query, {bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final rows = await GetIt.I<CustomerRepository>().searchActive(query);
      if (!mounted) return;
      setState(() {
        _results = rows;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _createQuick() async {
    setState(() => _error = null);
    try {
      final created = await GetIt.I<CustomerRepository>().createQuick(
        name: _nameController.text,
        phone: _phoneController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('เลือกสมาชิก', style: AppTypography.headingH4),
      content: SizedBox(
        width: 420.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CommonTextField(
              controller: _searchController,
              hintText: 'ค้นหาชื่อ / เบอร์ / รหัส',
              onChanged: (value) => unawaited(_search(value)),
            ),
            SizedBox(height: AppSpacing.sm.h),
            if (_error != null)
              Text(
                _error!,
                style: AppTypography.bodyS.copyWith(color: AppColors.error),
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              SizedBox(
                height: 220.h,
                child: ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final row = _results[index];
                    return ListTile(
                      dense: true,
                      title: Text('${row.code} · ${row.name}'),
                      subtitle: Text(
                        '${row.phone} · ${customerGroupLabel(row.customerGroup)} · แต้ม ${row.pointsBalance}',
                      ),
                      onTap: () => Navigator.of(context).pop(row),
                    );
                  },
                ),
              ),
            const Divider(),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('สร้างเร็ว', style: AppTypography.actionM),
            ),
            SizedBox(height: AppSpacing.xs.h),
            CommonTextField(controller: _nameController, hintText: 'ชื่อ *'),
            SizedBox(height: AppSpacing.xs.h),
            CommonTextField(
              controller: _phoneController,
              hintText: 'เบอร์โทร *',
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ปิด'),
        ),
        TextButton(onPressed: _createQuick, child: const Text('สร้างและเลือก')),
      ],
    );
  }
}
