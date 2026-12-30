import 'customer_group.dart';

const memberNameMax = 120;
const memberPhoneMax = 40;
const memberEmailMax = 120;
const memberNoteMax = 300;

class SaveMemberInput {
  const SaveMemberInput({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.note,
    required this.isActive,
    required this.pointsBalance,
    required this.customerGroup,
  });

  final String? id;
  final String name;
  final String phone;
  final String email;
  final String note;
  final bool isActive;
  final int pointsBalance;
  final String customerGroup;
}

String? validateSaveMemberInput(SaveMemberInput input) {
  final name = input.name.trim();
  if (name.isEmpty) return 'กรุณากรอกชื่อสมาชิก';
  if (name.length > memberNameMax) {
    return 'ชื่อต้องไม่เกิน $memberNameMax ตัวอักษร';
  }

  final phone = input.phone.trim();
  if (phone.isEmpty) return 'กรุณากรอกเบอร์โทร';
  if (phone.length > memberPhoneMax) {
    return 'เบอร์โทรต้องไม่เกิน $memberPhoneMax ตัวอักษร';
  }

  final email = input.email.trim();
  if (email.length > memberEmailMax) {
    return 'อีเมลต้องไม่เกิน $memberEmailMax ตัวอักษร';
  }
  if (email.isNotEmpty && !email.contains('@')) {
    return 'รูปแบบอีเมลไม่ถูกต้อง';
  }

  if (input.note.trim().length > memberNoteMax) {
    return 'หมายเหตุต้องไม่เกิน $memberNoteMax ตัวอักษร';
  }

  if (input.pointsBalance < 0) {
    return 'แต้มต้องเป็นจำนวนเต็มที่มากกว่าหรือเท่ากับ 0';
  }

  if (!customerGroups.contains(input.customerGroup)) {
    return 'กรุณาเลือกกลุ่มสมาชิก';
  }

  return null;
}
