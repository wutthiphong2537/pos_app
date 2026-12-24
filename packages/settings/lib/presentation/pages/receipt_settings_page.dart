import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../bloc/receipt_settings/receipt_settings_bloc.dart';
import '../bloc/receipt_settings/receipt_settings_event.dart';
import '../bloc/receipt_settings/receipt_settings_state.dart';
import '../widgets/receipt_preview.dart';

/// Read-only preview of the active receipt profile (edited on web).
class ReceiptSettingsPage extends StatefulWidget {
  const ReceiptSettingsPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              GetIt.I<ReceiptSettingsBloc>()
                ..add(const ReceiptSettingsStarted()),
          child: const ReceiptSettingsPage(),
        ),
      ),
    );
  }

  @override
  State<ReceiptSettingsPage> createState() => _ReceiptSettingsPageState();
}

class _ReceiptSettingsPageState extends State<ReceiptSettingsPage> {
  StreamSubscription<void>? _settingsSub;

  @override
  void initState() {
    super.initState();
    _settingsSub = GetIt.I<SyncService>().settingsChangedStream.listen((_) {
      if (!mounted) return;
      context.read<ReceiptSettingsBloc>().add(
        const ReceiptSettingsRemoteApplied(),
      );
    });
  }

  @override
  void dispose() {
    unawaited(_settingsSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('รูปแบบใบเสร็จ'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
      ),
      body: BlocBuilder<ReceiptSettingsBloc, ReceiptSettingsState>(
        builder: (context, state) => switch (state) {
          ReceiptSettingsInitial() => const Center(
            child: CircularProgressIndicator(),
          ),
          ReceiptSettingsFailure(:final message) => Center(
            child: Text(message, style: AppTypography.bodyM),
          ),
          ReceiptSettingsReady() => _ReadOnlyReceiptBody(state: state),
        },
      ),
    );
  }
}

class _ReadOnlyReceiptBody extends StatelessWidget {
  const _ReadOnlyReceiptBody({required this.state});

  final ReceiptSettingsReady state;

  @override
  Widget build(BuildContext context) {
    final layout = state.layout;
    final visibleBlocks =
        layout.effectiveSaleBlocks.where((b) => b.visible).length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 2,
          child: ListView(
            padding: EdgeInsets.all(AppSpacing.xl.w),
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.md.w),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md.r),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('โปรไฟล์ที่กำลังใช้งาน', style: AppTypography.bodyS),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(
                      state.profile.name,
                      style: AppTypography.headingH3,
                    ),
                    SizedBox(height: AppSpacing.sm.h),
                    Text(
                      'แก้ไขที่เว็บ › ตั้งค่า › รูปแบบใบเสร็จ — แท็บเล็ตจะอัปเดตอัตโนมัติ',
                      style: AppTypography.bodyS.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.lg.h),
              _InfoRow(
                label: 'พิมพ์อัตโนมัติหลังขาย',
                value: layout.autoPrintOnSale ? 'เปิด' : 'ปิด',
              ),
              _InfoRow(label: 'จำนวนสำเนา', value: '${layout.copies} ใบ'),
              _InfoRow(
                label: 'ตัดกระดาษ',
                value: layout.cutPaper ? 'เปิด' : 'ปิด',
              ),
              _InfoRow(
                label: 'เปิดลิ้นชักเมื่อรับเงินสด',
                value: layout.openDrawerOnCash ? 'เปิด' : 'ปิด',
              ),
              _InfoRow(
                label: 'บล็อกที่แสดงบนใบเสร็จขาย',
                value: '$visibleBlocks บล็อก',
              ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 3,
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(AppSpacing.xl.w),
              child: ReceiptPreview(
                store: state.store,
                layout: layout,
                paperWidthMm: state.paperWidthMm,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.bodyM)),
          Text(
            value,
            style: AppTypography.bodyM.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
