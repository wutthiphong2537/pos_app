import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../domain/customer_group.dart';
import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/repositories/customer_repository.dart';

const _accentInk = Color(0xFFB45309);
const _thaiLeadingVowels = 'เแโใไ';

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
  var _creating = false;
  var _searchSeq = 0;
  String? _searchError;
  String? _createError;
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
    final seq = ++_searchSeq;
    if (showLoading) {
      setState(() {
        _loading = true;
        _searchError = null;
      });
    }
    try {
      final rows = await GetIt.I<CustomerRepository>().searchActive(query);
      if (!mounted || seq != _searchSeq) return;
      setState(() {
        _results = rows;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted || seq != _searchSeq) return;
      setState(() {
        _loading = false;
        _searchError = error.toString();
      });
    }
  }

  Future<void> _createQuick() async {
    if (_creating) return;
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      setState(() => _createError = 'กรอกชื่อและเบอร์โทรให้ครบ');
      return;
    }
    setState(() {
      _creating = true;
      _createError = null;
    });
    try {
      final created = await GetIt.I<CustomerRepository>().createQuick(
        name: _nameController.text,
        phone: _phoneController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _creating = false;
        _createError = error.toString();
      });
    }
  }

  void _clearCreateError(String _) {
    if (_createError != null) setState(() => _createError = null);
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      insetPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl.w,
        vertical: AppSpacing.md.h,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560.w, maxHeight: 640.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Free up room for results while the on-screen keyboard is open.
            Visibility(
              visible: !keyboardOpen,
              child: _Header(onClose: () => Navigator.of(context).pop()),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20.w,
                keyboardOpen ? 12.h : 0,
                20.w,
                12.h,
              ),
              child: _PickerField(
                controller: _searchController,
                icon: Icons.search_rounded,
                hintText: 'ค้นหาชื่อ / เบอร์ / รหัส',
                fillColor: AppColors.background,
                textInputAction: TextInputAction.search,
                onChanged: (value) => unawaited(_search(value)),
                suffix: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'ล้างคำค้นหา',
                        icon: Icon(
                          Icons.cancel_rounded,
                          size: 18.r,
                          color: AppColors.neutralLightDarkest,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          unawaited(_search(''));
                        },
                      ),
              ),
            ),
            Expanded(child: _buildResults()),
            _buildCreatePanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_searchError != null) {
      return _EmptyResults(
        icon: Icons.error_outline_rounded,
        title: 'โหลดรายชื่อสมาชิกไม่สำเร็จ',
        message: _searchError!,
      );
    }
    if (_results.isEmpty) {
      if (_loading) {
        return const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        );
      }
      return _EmptyResults(
        icon: Icons.person_search_outlined,
        title: _searchController.text.trim().isEmpty
            ? 'ยังไม่มีสมาชิก'
            : 'ไม่พบสมาชิกที่ค้นหา',
        message: 'สร้างสมาชิกใหม่ได้ที่ด้านล่าง',
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
      itemCount: _results.length,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.sm.h),
      itemBuilder: (context, index) {
        final row = _results[index];
        return _CustomerTile(
          customer: row,
          onTap: () => Navigator.of(context).pop(row),
        );
      },
    );
  }

  Widget _buildCreatePanel() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h),
      decoration: const BoxDecoration(
        color: AppColors.highlightLightest,
        border: Border(top: BorderSide(color: AppColors.highlightLight)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.person_add_alt_1_rounded,
                size: 18.r,
                color: _accentInk,
              ),
              SizedBox(width: AppSpacing.sm.w),
              Text(
                'สร้างสมาชิกใหม่',
                style: AppTypography.bodyM.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _accentInk,
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: Text(
                  _createError ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: AppTypography.bodyS.copyWith(color: AppColors.error),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _PickerField(
                  controller: _nameController,
                  icon: Icons.person_outline_rounded,
                  hintText: 'ชื่อ *',
                  textInputAction: TextInputAction.next,
                  onChanged: _clearCreateError,
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: _PickerField(
                  controller: _phoneController,
                  icon: Icons.phone_outlined,
                  hintText: 'เบอร์โทร *',
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  onChanged: _clearCreateError,
                  onSubmitted: (_) => unawaited(_createQuick()),
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              SizedBox(
                height: 48.h,
                child: FilledButton(
                  onPressed: _creating ? null : _createQuick,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    foregroundColor: AppColors.onPrimary,
                    disabledBackgroundColor: AppColors.highlightLight,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md.r),
                    ),
                  ),
                  child: _creating
                      ? SizedBox.square(
                          dimension: 20.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : Text(
                          'สร้างและเลือก',
                          style: AppTypography.bodyM.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.onPrimary,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 12.w, 14.h),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
            ),
            child: Icon(
              Icons.card_membership_rounded,
              size: 22.r,
              color: AppColors.onPrimary,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'เลือกสมาชิก',
                  style: AppTypography.headingH3.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                Text('แตะรายชื่อเพื่อใช้กับบิลนี้', style: AppTypography.bodyS),
              ],
            ),
          ),
          IconButton(
            tooltip: 'ปิด',
            onPressed: onClose,
            icon: Icon(
              Icons.close_rounded,
              size: 22.r,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.controller,
    required this.icon,
    required this.hintText,
    this.fillColor = AppColors.surface,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.suffix,
  });

  final TextEditingController controller;
  final IconData icon;
  final String hintText;
  final Color fillColor;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48.h,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textAlignVertical: TextAlignVertical.center,
        cursorColor: AppColors.primary,
        style: AppTypography.bodyM,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTypography.bodyM.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
          prefixIcon: Icon(icon, size: 20.r, color: AppColors.onSurfaceVariant),
          prefixIconConstraints: BoxConstraints(
            minWidth: 40.w,
            minHeight: 48.h,
          ),
          suffixIcon: suffix,
          suffixIconConstraints: BoxConstraints(
            minWidth: 40.w,
            maxHeight: 48.h,
          ),
          filled: true,
          fillColor: fillColor,
          isDense: true,
          contentPadding: EdgeInsets.only(right: 12.w),
          border: _border(AppColors.neutralLightDark),
          enabledBorder: _border(AppColors.neutralLightDark),
          focusedBorder: _border(AppColors.primary, 1.5),
        ),
      ),
    );
  }
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({required this.customer, required this.onTap});

  final CartCustomerEntity customer;
  final VoidCallback onTap;

  String get _initial {
    final chars = customer.name.trim().characters;
    if (chars.isEmpty) return '?';
    final first = chars.first;
    if (_thaiLeadingVowels.contains(first) && chars.length > 1) {
      return chars.elementAt(1);
    }
    return first.toUpperCase();
  }

  Color get _groupColor => switch (parseCustomerGroup(customer.customerGroup)) {
    'farmer' => const Color(0xFF1A7340),
    'villager' => const Color(0xFF0B6F65),
    'student' => const Color(0xFF5A36E8),
    _ => const Color(0xFF1F56C9),
  };

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    final hasPoints = customer.pointsBalance > 0;
    final phone = customer.phone.trim().isEmpty ? 'ไม่มีเบอร์' : customer.phone;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.highlightLight,
        highlightColor: AppColors.highlightLightest,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20.r,
                backgroundColor: _groupColor.withValues(alpha: 0.12),
                child: Text(
                  _initial,
                  style: AppTypography.bodyM.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: _groupColor,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            customer.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodyM.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 1.h,
                          ),
                          decoration: BoxDecoration(
                            color: _groupColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            customerGroupLabel(customer.customerGroup),
                            style: AppTypography.bodyS.copyWith(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              color: _groupColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '$phone  ·  ${customer.code}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyS,
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: hasPoints
                      ? AppColors.highlightLightest
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.stars_rounded,
                      size: 16.r,
                      color: hasPoints
                          ? AppColors.primary
                          : AppColors.neutralLightDarkest,
                    ),
                    SizedBox(width: AppSpacing.xs.w),
                    Text(
                      '${customer.pointsBalance} แต้ม',
                      style: AppTypography.bodyS.copyWith(
                        fontWeight: FontWeight.w600,
                        color: hasPoints
                            ? _accentInk
                            : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.xs.w),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.r,
                color: AppColors.neutralLightDarkest,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 22.r,
              backgroundColor: AppColors.highlightLightest,
              child: Icon(icon, size: 24.r, color: AppColors.primary),
            ),
            SizedBox(height: AppSpacing.sm.h),
            Text(
              title,
              style: AppTypography.bodyM.copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 2.h),
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyS,
            ),
          ],
        ),
      ),
    );
  }
}
