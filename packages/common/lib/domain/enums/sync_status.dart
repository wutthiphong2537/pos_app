/// Sync state for local-first + Firebase background sync.
enum SyncStatus {
  idle,
  syncing,
  synced,
  pending,
  error,
}
