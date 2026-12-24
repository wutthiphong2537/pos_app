import 'package:drift/drift.dart';

/// Local-only history of individual items synced per bucket.
/// Never pushed to Firebase.
@TableIndex(
  name: 'idx_sync_history_items_bucket_synced_at',
  columns: {#bucketId, #syncedAt},
)
class SyncHistoryItems extends Table {
  TextColumn get id => text()();

  /// Matches `SyncEntityBucket.id` (e.g. `products`, `categories`, `sales`).
  TextColumn get bucketId => text()();

  /// Entity type (e.g. `product`, `product_stock`, `category`, `sale`).
  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  /// Human-readable name (e.g. product name, category name, bill id).
  TextColumn get title => text()();

  TextColumn get subtitle => text().nullable()();

  /// `push` | `pull`
  TextColumn get direction => text()();

  /// `success` | `failure`
  TextColumn get status => text()();

  TextColumn get errorMessage => text().nullable()();

  DateTimeColumn get syncedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
