import 'package:customers/domain/entities/member_dashboard_entity.dart';
import 'package:customers/domain/entities/member_entity.dart';
import 'package:customers/domain/member_save_exception.dart';
import 'package:customers/domain/repositories/member_repository.dart';
import 'package:customers/domain/save_member_input.dart';
import 'package:customers/domain/usecases/member_usecases.dart';
import 'package:customers/presentation/bloc/member_save/save/member_save_bloc.dart';
import 'package:customers/presentation/bloc/member_save/save/member_save_event.dart';
import 'package:customers/presentation/bloc/member_save/save/member_save_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeMemberRepository implements MemberRepository {
  String? lastSavedId;
  bool active = true;
  String? failMessage;

  @override
  Future<List<MemberEntity>> searchMembers(String query) async => const [];

  @override
  Future<MemberDashboardEntity?> loadDashboard(String customerId) async => null;

  @override
  Future<String> saveMember(SaveMemberInput input) async {
    if (failMessage != null) throw MemberSaveException(failMessage!);
    lastSavedId = input.id ?? 'new-id';
    return lastSavedId!;
  }

  @override
  Future<void> setMemberActive({
    required String id,
    required bool isActive,
  }) async {
    active = isActive;
  }
}

void main() {
  late _FakeMemberRepository repository;
  late MemberSaveBloc bloc;

  setUp(() {
    repository = _FakeMemberRepository();
    bloc = MemberSaveBloc(
      SaveMemberUseCase(repository),
      SetMemberActiveUseCase(repository),
    );
  });

  tearDown(() => bloc.close());

  test('emits success after saving a member', () async {
    bloc.add(
      const MemberSaveSubmitted(
        SaveMemberInput(
          name: 'น้องกะตังค์',
          phone: '0930374719',
          email: '',
          note: '',
          isActive: true,
          pointsBalance: 0,
          customerGroup: 'general',
        ),
      ),
    );

    await expectLater(
      bloc.stream,
      emitsInOrder([
        const MemberSaveLoading(),
        const MemberSaveSuccess(
          customerId: 'new-id',
          message: 'เพิ่มสมาชิกแล้ว',
        ),
      ]),
    );
  });

  test('emits failure when save is rejected', () async {
    repository.failMessage = 'เบอร์นี้มีสมาชิกแล้ว';
    bloc.add(
      const MemberSaveSubmitted(
        SaveMemberInput(
          id: 'c1',
          name: 'น้องกะตังค์',
          phone: '0930374719',
          email: '',
          note: '',
          isActive: true,
          pointsBalance: 0,
          customerGroup: 'general',
        ),
      ),
    );

    await expectLater(
      bloc.stream,
      emitsInOrder([
        const MemberSaveLoading(),
        const MemberSaveFailure('เบอร์นี้มีสมาชิกแล้ว'),
      ]),
    );
  });
}
