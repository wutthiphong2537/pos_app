import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../domain/customer_group.dart';
import '../../domain/entities/member_entity.dart';
import '../bloc/member_form/form/member_form_bloc.dart';
import '../bloc/member_form/form/member_form_event.dart';
import '../bloc/member_form/form/member_form_state.dart';
import '../bloc/member_save/save/member_save_bloc.dart';
import '../bloc/member_save/save/member_save_event.dart';
import '../bloc/member_save/save/member_save_state.dart';

Future<void> showMemberFormDialog({
  required BuildContext context,
  MemberEntity? member,
}) {
  final saveBloc = context.read<MemberSaveBloc>()..add(const MemberSaveReset());
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return MultiBlocProvider(
        providers: [
          BlocProvider.value(value: saveBloc),
          BlocProvider(
            create: (_) =>
                GetIt.I<MemberFormBloc>()
                  ..add(MemberFormStarted(member: member)),
          ),
        ],
        child: MemberFormDialog(member: member),
      );
    },
  );
}

class MemberFormDialog extends StatefulWidget {
  const MemberFormDialog({this.member, super.key});

  final MemberEntity? member;

  @override
  State<MemberFormDialog> createState() => _MemberFormDialogState();
}

class _MemberFormDialogState extends State<MemberFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _noteController;
  late final TextEditingController _pointsController;

  @override
  void initState() {
    super.initState();
    final member = widget.member;
    _nameController = TextEditingController(text: member?.name ?? '');
    _phoneController = TextEditingController(text: member?.phone ?? '');
    _emailController = TextEditingController(text: member?.email ?? '');
    _noteController = TextEditingController(text: member?.note ?? '');
    _pointsController = TextEditingController(
      text: '${member?.pointsBalance ?? 0}',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _noteController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  void _submit(MemberFormReady form) {
    final editingMember = widget.member;
    final submitted = MemberFormReady(
      memberId: form.memberId ?? editingMember?.id,
      code: form.code.isNotEmpty ? form.code : (editingMember?.code ?? ''),
      name: _nameController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      note: _noteController.text,
      customerGroup: form.isEditing
          ? form.customerGroup
          : parseCustomerGroup(
              editingMember?.customerGroup ?? form.customerGroup,
            ),
      pointsText: _pointsController.text,
      isActive: form.isEditing
          ? form.isActive
          : (editingMember?.isActive ?? form.isActive),
      showErrors: true,
    );
    final formBloc = context.read<MemberFormBloc>();
    formBloc
      ..add(MemberFormNameChanged(submitted.name))
      ..add(MemberFormPhoneChanged(submitted.phone))
      ..add(MemberFormEmailChanged(submitted.email))
      ..add(MemberFormNoteChanged(submitted.note))
      ..add(MemberFormGroupChanged(submitted.customerGroup))
      ..add(MemberFormPointsChanged(submitted.pointsText))
      ..add(MemberFormActiveChanged(submitted.isActive))
      ..add(const MemberFormValidated());
    final input = submitted.toInput();
    if (input == null) return;
    context.read<MemberSaveBloc>().add(MemberSaveSubmitted(input));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MemberSaveBloc, MemberSaveState>(
      listenWhen: memberSaveListenWhen,
      listener: memberSaveDialogListener,
      child: BlocBuilder<MemberFormBloc, MemberFormState>(
        builder: (context, formState) {
          final form = formState is MemberFormReady
              ? formState
              : const MemberFormReady();
          final editingMember = widget.member;
          final isEditing = form.isEditing || editingMember != null;
          final code = form.code.isNotEmpty
              ? form.code
              : (editingMember?.code ?? '');
          final customerGroup = form.isEditing
              ? form.customerGroup
              : parseCustomerGroup(
                  editingMember?.customerGroup ?? form.customerGroup,
                );
          final isActive = form.isEditing
              ? form.isActive
              : (editingMember?.isActive ?? form.isActive);
          return BlocBuilder<MemberSaveBloc, MemberSaveState>(
            builder: (context, saveState) {
              final saving = saveState is MemberSaveLoading;
              final saveError = saveState is MemberSaveFailure
                  ? saveState.message
                  : null;
              return Dialog(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 520.w,
                    maxHeight: 680.h,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          isEditing ? 'แก้ไขสมาชิก' : 'เพิ่มสมาชิก',
                          style: AppTypography.headingH3,
                        ),
                        SizedBox(height: AppSpacing.md.h),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (form.errorMessage != null ||
                                    saveError != null) ...[
                                  Text(
                                    form.errorMessage ?? saveError!,
                                    style: AppTypography.bodyS.copyWith(
                                      color: AppColors.error,
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.sm.h),
                                ],
                                if (isEditing) ...[
                                  Text('รหัส', style: AppTypography.bodyS),
                                  SizedBox(height: 2.h),
                                  Text(code, style: AppTypography.bodyM),
                                  SizedBox(height: AppSpacing.sm.h),
                                ],
                                CommonTextField(
                                  label: 'ชื่อ',
                                  isRequired: true,
                                  controller: _nameController,
                                  enabled: !saving,
                                  onChanged: (value) => context
                                      .read<MemberFormBloc>()
                                      .add(MemberFormNameChanged(value)),
                                ),
                                SizedBox(height: AppSpacing.sm.h),
                                CommonTextField(
                                  label: 'เบอร์โทร',
                                  isRequired: true,
                                  controller: _phoneController,
                                  enabled: !saving,
                                  keyboardType: TextInputType.phone,
                                  onChanged: (value) => context
                                      .read<MemberFormBloc>()
                                      .add(MemberFormPhoneChanged(value)),
                                ),
                                SizedBox(height: AppSpacing.sm.h),
                                CommonTextField(
                                  label: 'อีเมล',
                                  controller: _emailController,
                                  enabled: !saving,
                                  keyboardType: TextInputType.emailAddress,
                                  onChanged: (value) => context
                                      .read<MemberFormBloc>()
                                      .add(MemberFormEmailChanged(value)),
                                ),
                                SizedBox(height: AppSpacing.sm.h),
                                CommonDropdown<String>(
                                  label: 'กลุ่มสมาชิก',
                                  value: customerGroup,
                                  enabled: !saving,
                                  items: [
                                    for (final group in customerGroups)
                                      CommonDropdownOption(
                                        value: group,
                                        label: customerGroupLabel(group),
                                      ),
                                  ],
                                  onChanged: saving
                                      ? null
                                      : (value) {
                                          if (value == null) return;
                                          context.read<MemberFormBloc>().add(
                                            MemberFormGroupChanged(value),
                                          );
                                        },
                                ),
                                SizedBox(height: AppSpacing.sm.h),
                                CommonTextField(
                                  label: 'แต้มคงเหลือ',
                                  controller: _pointsController,
                                  enabled: !saving,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  onChanged: (value) => context
                                      .read<MemberFormBloc>()
                                      .add(MemberFormPointsChanged(value)),
                                ),
                                SizedBox(height: AppSpacing.sm.h),
                                CommonTextField(
                                  label: 'หมายเหตุ',
                                  controller: _noteController,
                                  enabled: !saving,
                                  maxLines: 2,
                                  onChanged: (value) => context
                                      .read<MemberFormBloc>()
                                      .add(MemberFormNoteChanged(value)),
                                ),
                                SizedBox(height: AppSpacing.sm.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'เปิดใช้งาน',
                                        style: AppTypography.bodyM,
                                      ),
                                    ),
                                    CommonSwitch(
                                      value: isActive,
                                      onChanged: saving
                                          ? null
                                          : (value) => context
                                                .read<MemberFormBloc>()
                                                .add(
                                                  MemberFormActiveChanged(
                                                    value,
                                                  ),
                                                ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: AppSpacing.md.h),
                        Row(
                          children: [
                            Expanded(
                              child: CommonButton(
                                label: 'ยกเลิก',
                                variant: CommonButtonVariant.secondary,
                                onPressed: saving
                                    ? null
                                    : () => Navigator.of(context).pop(),
                              ),
                            ),
                            SizedBox(width: AppSpacing.sm.w),
                            Expanded(
                              child: CommonButton(
                                label: 'บันทึก',
                                isLoading: saving,
                                onPressed: saving ? null : () => _submit(form),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

bool memberSaveListenWhen(MemberSaveState previous, MemberSaveState current) {
  return current is MemberSaveSuccess || current is MemberSaveFailure;
}

void memberSaveDialogListener(BuildContext context, MemberSaveState state) {
  if (state is MemberSaveSuccess) {
    Navigator.of(context).pop();
  }
}
