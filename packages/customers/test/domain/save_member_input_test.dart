import 'package:customers/domain/save_member_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const valid = SaveMemberInput(
    name: 'น้องกะตังค์',
    phone: '0930374719',
    email: '',
    note: '',
    isActive: true,
    pointsBalance: 0,
    customerGroup: 'general',
  );

  test('accepts a complete member', () {
    expect(validateSaveMemberInput(valid), isNull);
  });

  test('requires name and phone', () {
    expect(
      validateSaveMemberInput(
        const SaveMemberInput(
          name: ' ',
          phone: '0930374719',
          email: '',
          note: '',
          isActive: true,
          pointsBalance: 0,
          customerGroup: 'general',
        ),
      ),
      'กรุณากรอกชื่อสมาชิก',
    );
    expect(
      validateSaveMemberInput(
        const SaveMemberInput(
          name: 'น้องกะตังค์',
          phone: '',
          email: '',
          note: '',
          isActive: true,
          pointsBalance: 0,
          customerGroup: 'general',
        ),
      ),
      'กรุณากรอกเบอร์โทร',
    );
  });

  test('rejects invalid email and negative points', () {
    expect(
      validateSaveMemberInput(
        const SaveMemberInput(
          name: 'น้องกะตังค์',
          phone: '0930374719',
          email: 'not-an-email',
          note: '',
          isActive: true,
          pointsBalance: 0,
          customerGroup: 'general',
        ),
      ),
      'รูปแบบอีเมลไม่ถูกต้อง',
    );
    expect(
      validateSaveMemberInput(
        const SaveMemberInput(
          name: 'น้องกะตังค์',
          phone: '0930374719',
          email: '',
          note: '',
          isActive: true,
          pointsBalance: -1,
          customerGroup: 'general',
        ),
      ),
      'แต้มต้องเป็นจำนวนเต็มที่มากกว่าหรือเท่ากับ 0',
    );
  });
}
