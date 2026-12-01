import 'package:drift/drift.dart';

@TableIndex(name: 'idx_sync_logs_finished_at', columns: {#finishedAt})
class SyncLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime()();

  /// `all` หรือ bucket id เช่น `products`, `sales`
  TextColumn get trigger => text()();

  BoolColumn get didPull => boolean().withDefault(const Constant(false))();

  /// `success` | `failure`
  TextColumn get status => text()();

  /// JSON map: entityType → count ที่ push สำเร็จ เช่น `{"sale":2,"product":1}`
  TextColumn get pushedSummaryJson => text()();

  IntColumn get failedCount => integer().withDefault(const Constant(0))();
  TextColumn get errorMessage => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
