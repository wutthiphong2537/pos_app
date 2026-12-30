import 'package:injectable/injectable.dart';

import '../entities/member_dashboard_entity.dart';
import '../entities/member_entity.dart';
import '../repositories/member_repository.dart';
import '../save_member_input.dart';

@injectable
class SearchMembersUseCase {
  SearchMembersUseCase(this._repository);

  final MemberRepository _repository;

  Future<List<MemberEntity>> call(String query) =>
      _repository.searchMembers(query);
}

@injectable
class LoadMemberDashboardUseCase {
  LoadMemberDashboardUseCase(this._repository);

  final MemberRepository _repository;

  Future<MemberDashboardEntity?> call(String customerId) =>
      _repository.loadDashboard(customerId);
}

@injectable
class SaveMemberUseCase {
  SaveMemberUseCase(this._repository);

  final MemberRepository _repository;

  Future<String> call(SaveMemberInput input) => _repository.saveMember(input);
}

class SetMemberActiveParams {
  const SetMemberActiveParams({required this.id, required this.isActive});

  final String id;
  final bool isActive;
}

@injectable
class SetMemberActiveUseCase {
  SetMemberActiveUseCase(this._repository);

  final MemberRepository _repository;

  Future<void> call(SetMemberActiveParams params) =>
      _repository.setMemberActive(id: params.id, isActive: params.isActive);
}
