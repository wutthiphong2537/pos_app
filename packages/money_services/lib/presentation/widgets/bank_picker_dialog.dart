import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/entities/thai_bank.dart';

class BankPickerDialog extends StatefulWidget {
  const BankPickerDialog({super.key, this.selectedName});

  final String? selectedName;

  static Future<ThaiBank?> show(
    BuildContext context, {
    String? selectedName,
  }) {
    return showDialog<ThaiBank>(
      context: context,
      builder: (_) => BankPickerDialog(selectedName: selectedName),
    );
  }

  @override
  State<BankPickerDialog> createState() => _BankPickerDialogState();
}

class _BankPickerDialogState extends State<BankPickerDialog> {
  final _search = TextEditingController();
  late List<ThaiBank> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = ThaiBank.all;
    _search.addListener(_onSearch);
  }

  @override
  void dispose() {
    _search
      ..removeListener(_onSearch)
      ..dispose();
    super.dispose();
  }

  void _onSearch() {
    final q = _search.text.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtered = ThaiBank.all;
        return;
      }
      _filtered = ThaiBank.all
          .where(
            (bank) =>
                bank.nameTh.toLowerCase().contains(q) ||
                bank.code.toLowerCase().contains(q),
          )
          .toList(growable: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      insetPadding: EdgeInsets.symmetric(horizontal: AppSpacing.xl.w),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 520.w, maxHeight: 640.h),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('เลือกธนาคาร', style: AppTypography.headingH3),
              SizedBox(height: AppSpacing.sm.h),
              CommonTextField(
                label: 'ค้นหา',
                controller: _search,
              ),
              SizedBox(height: AppSpacing.sm.h),
              Expanded(
                child: _filtered.isEmpty
                    ? Center(
                        child: Text(
                          'ไม่พบธนาคาร',
                          style: AppTypography.bodyM.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _filtered.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          color: AppColors.outline,
                        ),
                        itemBuilder: (context, index) {
                          final bank = _filtered[index];
                          final selected =
                              bank.nameTh == widget.selectedName?.trim() ||
                                  bank.code == widget.selectedName?.trim();
                          return ListTile(
                            selected: selected,
                            selectedTileColor: AppColors.selectedSurface,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm.w,
                              vertical: AppSpacing.xs.h,
                            ),
                            leading: BankLogo(bank: bank),
                            title: Text(
                              bank.nameTh,
                              style: AppTypography.bodyM.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              bank.code,
                              style: AppTypography.bodyS.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            trailing: selected
                                ? Icon(
                                    Icons.check_circle,
                                    color: AppColors.brand,
                                    size: 22.w,
                                  )
                                : null,
                            onTap: () => Navigator.of(context).pop(bank),
                          );
                        },
                      ),
              ),
              SizedBox(height: AppSpacing.sm.h),
              CommonButton(
                label: 'ยกเลิก',
                variant: CommonButtonVariant.secondary,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BankLogo extends StatelessWidget {
  const BankLogo({super.key, required this.bank, this.size});

  final ThaiBank bank;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final side = size ?? 40.w;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm.r),
      child: ColoredBox(
        color: Color(bank.brandColorArgb).withValues(alpha: 0.12),
        child: SizedBox(
          width: side,
          height: side,
          child: Padding(
            padding: EdgeInsets.all(side * 0.12),
            child: SvgPicture.asset(
              bank.logoAsset,
              package: 'money_services',
              fit: BoxFit.contain,
              placeholderBuilder: (_) => _FallbackMark(bank: bank),
            ),
          ),
        ),
      ),
    );
  }
}

class _FallbackMark extends StatelessWidget {
  const _FallbackMark({required this.bank});

  final ThaiBank bank;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Color(bank.brandColorArgb),
      child: Center(
        child: Text(
          bank.code.length <= 4 ? bank.code : bank.code.substring(0, 4),
          style: TextStyle(
            color: Colors.white,
            fontSize: 9.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
