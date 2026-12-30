import 'package:equatable/equatable.dart';

import '../../../../domain/customer_group.dart';
import '../../../../domain/save_member_input.dart';

enum MemberFormFieldError {
  nameRequired,
  nameTooLong,
  phoneRequired,
  phoneTooLong,
  emailTooLong,
  emailInvalid,
  noteTooLong,
  pointsInvalid,
}

sealed class MemberFormState extends Equatable {
  const MemberFormState();

  @override
  List<Object?> get props => [];
}

final class MemberFormReady extends MemberFormState {
  const MemberFormReady({
    this.memberId,
    this.code = '',
    this.name = '',
    this.phone = '',
    this.email = '',
    this.note = '',
    this.customerGroup = 'general',
    this.pointsText = '0',
    this.isActive = true,
    this.showErrors = false,
  });

  final String? memberId;
  final String code;
  final String name;
  final String phone;
  final String email;
  final String note;
  final String customerGroup;
  final String pointsText;
  final bool isActive;
  final bool showErrors;

  bool get isEditing => memberId != null;

  int? get pointsBalance {
    final parsed = int.tryParse(pointsText.trim());
    if (parsed == null || parsed < 0) return null;
    return parsed;
  }

  MemberFormFieldError? get fieldError {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return MemberFormFieldError.nameRequired;
    if (trimmedName.length > memberNameMax) {
      return MemberFormFieldError.nameTooLong;
    }
    final trimmedPhone = phone.trim();
    if (trimmedPhone.isEmpty) return MemberFormFieldError.phoneRequired;
    if (trimmedPhone.length > memberPhoneMax) {
      return MemberFormFieldError.phoneTooLong;
    }
    final trimmedEmail = email.trim();
    if (trimmedEmail.length > memberEmailMax) {
      return MemberFormFieldError.emailTooLong;
    }
    if (trimmedEmail.isNotEmpty && !trimmedEmail.contains('@')) {
      return MemberFormFieldError.emailInvalid;
    }
    if (note.trim().length > memberNoteMax) {
      return MemberFormFieldError.noteTooLong;
    }
    if (pointsBalance == null) return MemberFormFieldError.pointsInvalid;
    return null;
  }

  String? get errorMessage {
    if (!showErrors) return null;
    return switch (fieldError) {
      MemberFormFieldError.nameRequired => 'กรุณากรอกชื่อสมาชิก',
      MemberFormFieldError.nameTooLong =>
        'ชื่อต้องไม่เกิน $memberNameMax ตัวอักษร',
      MemberFormFieldError.phoneRequired => 'กรุณากรอกเบอร์โทร',
      MemberFormFieldError.phoneTooLong =>
        'เบอร์โทรต้องไม่เกิน $memberPhoneMax ตัวอักษร',
      MemberFormFieldError.emailTooLong =>
        'อีเมลต้องไม่เกิน $memberEmailMax ตัวอักษร',
      MemberFormFieldError.emailInvalid => 'รูปแบบอีเมลไม่ถูกต้อง',
      MemberFormFieldError.noteTooLong =>
        'หมายเหตุต้องไม่เกิน $memberNoteMax ตัวอักษร',
      MemberFormFieldError.pointsInvalid =>
        'แต้มต้องเป็นจำนวนเต็มที่มากกว่าหรือเท่ากับ 0',
      null => null,
    };
  }

  SaveMemberInput? toInput() {
    final points = pointsBalance;
    if (fieldError != null || points == null) return null;
    return SaveMemberInput(
      id: memberId,
      name: name,
      phone: phone,
      email: email,
      note: note,
      isActive: isActive,
      pointsBalance: points,
      customerGroup: parseCustomerGroup(customerGroup),
    );
  }

  MemberFormReady copyWith({
    String? memberId,
    String? code,
    String? name,
    String? phone,
    String? email,
    String? note,
    String? customerGroup,
    String? pointsText,
    bool? isActive,
    bool? showErrors,
  }) {
    return MemberFormReady(
      memberId: memberId ?? this.memberId,
      code: code ?? this.code,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      note: note ?? this.note,
      customerGroup: customerGroup ?? this.customerGroup,
      pointsText: pointsText ?? this.pointsText,
      isActive: isActive ?? this.isActive,
      showErrors: showErrors ?? this.showErrors,
    );
  }

  @override
  List<Object?> get props => [
    memberId,
    code,
    name,
    phone,
    email,
    note,
    customerGroup,
    pointsText,
    isActive,
    showErrors,
  ];
}
