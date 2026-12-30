import 'package:customers/domain/entities/member_entity.dart';
import 'package:customers/presentation/bloc/member_form/form/member_form_bloc.dart';
import 'package:customers/presentation/bloc/member_form/form/member_form_event.dart';
import 'package:customers/presentation/bloc/member_form/form/member_form_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemberFormBloc bloc;

  setUp(() => bloc = MemberFormBloc());
  tearDown(() => bloc.close());

  test('starts empty for a new member', () async {
    bloc.add(const MemberFormStarted());
    await expectLater(
      bloc.stream,
      emits(
        isA<MemberFormReady>()
            .having((state) => state.isEditing, 'isEditing', false)
            .having((state) => state.pointsText, 'pointsText', '0'),
      ),
    );
  });

  test('loads an existing member and shows validation after submit', () async {
    final member = MemberEntity(
      id: 'c1',
      code: 'CU000006',
      name: 'น้องกะตังค์',
      phone: '0930374719',
      pointsBalance: 4,
      isActive: true,
      customerGroup: 'villager',
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 1),
    );
    bloc
      ..add(MemberFormStarted(member: member))
      ..add(const MemberFormNameChanged(''))
      ..add(const MemberFormValidated());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<MemberFormReady>().having(
          (state) => state.code,
          'code',
          'CU000006',
        ),
        isA<MemberFormReady>().having((state) => state.name, 'name', ''),
        isA<MemberFormReady>().having(
          (state) => state.errorMessage,
          'errorMessage',
          'กรุณากรอกชื่อสมาชิก',
        ),
      ]),
    );
  });
}
