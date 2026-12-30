import '../entities/member_dashboard_entity.dart';
import '../entities/member_entity.dart';
import '../save_member_input.dart';

abstract interface class MemberRepository {
  Future<List<MemberEntity>> searchMembers(String query);

  Future<MemberDashboardEntity?> loadDashboard(String customerId);

  Future<String> saveMember(SaveMemberInput input);

  Future<void> setMemberActive({required String id, required bool isActive});
}
