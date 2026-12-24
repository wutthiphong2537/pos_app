class SyncHistoryEntry {
  const SyncHistoryEntry({
    required this.id,
    required this.bucketId,
    required this.entityType,
    required this.entityId,
    required this.title,
    this.subtitle,
    required this.direction,
    required this.status,
    this.errorMessage,
    required this.syncedAt,
  });

  final String id;
  final String bucketId;
  final String entityType;
  final String entityId;
  final String title;
  final String? subtitle;

  /// `push` | `pull`
  final String direction;

  /// `success` | `failure`
  final String status;
  final String? errorMessage;
  final DateTime syncedAt;

  bool get isPush => direction == 'push';
  bool get isSuccess => status == 'success';

  String get directionLabel => isPush ? 'ส่งขึ้น' : 'ดึงลง';
}
