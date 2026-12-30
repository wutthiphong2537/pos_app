class MemberSaveException implements Exception {
  const MemberSaveException(this.message);

  final String message;

  @override
  String toString() => message;
}
