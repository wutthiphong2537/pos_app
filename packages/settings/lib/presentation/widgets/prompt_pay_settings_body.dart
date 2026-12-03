import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/payment_settings/payment_settings_bloc.dart';
import '../bloc/payment_settings/payment_settings_event.dart';
import '../bloc/payment_settings/payment_settings_state.dart';

class PromptPaySettingsBody extends StatefulWidget {
  const PromptPaySettingsBody({super.key});

  @override
  State<PromptPaySettingsBody> createState() => _PromptPaySettingsBodyState();
}

class _PromptPaySettingsBodyState extends State<PromptPaySettingsBody> {
  final _controller = TextEditingController();
  var _seeded = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentSettingsBloc, PaymentSettingsState>(
      listener: (context, state) {
        if (state is PaymentSettingsReady && !_seeded) {
          _controller.text = state.promptPayId;
          _seeded = true;
        }
        if (state is PaymentSettingsReady && state.message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message!)));
        }
      },
      builder: (context, state) {
        final ready = state is PaymentSettingsReady ? state : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'เบอร์โทร 10 หลัก หรือเลขบัตรประชาชน 13 หลัก สำหรับ QR PromptPay',
              style: AppTypography.bodyM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: AppSpacing.lg.h),
            CommonTextField(
              controller: _controller,
              label: 'หมายเลข PromptPay',
              hintText: '0812345678',
              enabled: ready != null && !ready.isSaving,
              onChanged: (value) => context.read<PaymentSettingsBloc>().add(
                    PaymentSettingsPromptPayChanged(value),
                  ),
            ),
            SizedBox(height: AppSpacing.md.h),
            CommonButton(
              label: 'บันทึก',
              expand: false,
              isLoading: ready?.isSaving ?? false,
              onPressed: ready == null
                  ? null
                  : () => context.read<PaymentSettingsBloc>().add(
                        const PaymentSettingsSaved(),
                      ),
            ),
          ],
        );
      },
    );
  }
}
