import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/print_document_kind.dart';
import '../../domain/entities/print_profile.dart';
import '../../domain/entities/receipt_layout.dart';
import '../../domain/repositories/print_profile_repository.dart';

@LazySingleton(as: PrintProfileRepository)
class PrintProfileRepositoryImpl implements PrintProfileRepository {
  PrintProfileRepositoryImpl(this._prefs);

  static const _keyPrefix = 'print_profiles_';

  final SharedPreferences _prefs;

  @override
  Future<List<PrintProfile>> listProfiles(PrintDocumentKind kind) async {
    return _ensureSeeded(kind);
  }

  @override
  Future<PrintProfile> getActiveProfile(PrintDocumentKind kind) async {
    final profiles = await _ensureSeeded(kind);
    return profiles.firstWhere(
      (p) => p.isActive,
      orElse: () => profiles.first,
    );
  }

  @override
  Future<ReceiptLayout> getActiveReceiptLayout() async {
    final active = await getActiveProfile(PrintDocumentKind.receipt);
    return active.receiptLayout ?? ReceiptLayout.defaults();
  }

  @override
  Future<ReceiptLayout> getActiveMoneyServiceReceiptLayout() async {
    final active = await getActiveProfile(PrintDocumentKind.moneyServiceSlip);
    return active.receiptLayout ?? ReceiptLayout.moneyServiceDefaults();
  }

  @override
  Future<ReceiptLayout> getActiveTransferReceiptLayout() async {
    final active = await getActiveProfile(PrintDocumentKind.transferSlip);
    return active.receiptLayout ?? ReceiptLayout.transferDefaults();
  }

  @override
  Future<PrintProfile> saveProfile(PrintProfile profile) async {
    _rejectReceiptDesign(profile.kind);
    final profiles = await _ensureSeeded(profile.kind);
    final updated = profile.copyWith(
      updatedAt: DateTime.now().toUtc(),
      syncStatus: profile.kind == PrintDocumentKind.receipt
          ? 'pending'
          : profile.syncStatus,
    );
    final next = [...profiles];
    final index = next.indexWhere((p) => p.id == updated.id);
    if (index >= 0) {
      next[index] = updated;
    } else {
      next.add(updated);
    }
    if (updated.isActive) {
      for (var i = 0; i < next.length; i++) {
        if (next[i].id != updated.id && next[i].isActive) {
          next[i] = next[i].copyWith(isActive: false);
        }
      }
    }
    await _write(profile.kind, next);
    return updated;
  }

  @override
  Future<PrintProfile> applyRemoteReceiptLayout({
    required ReceiptLayout layout,
    required DateTime updatedAt,
    String? profileName,
  }) async {
    return _applyRemoteLayout(
      kind: PrintDocumentKind.receipt,
      layout: layout,
      updatedAt: updatedAt,
      profileName: profileName,
    );
  }

  @override
  Future<PrintProfile> applyRemoteMoneyServiceReceiptLayout({
    required ReceiptLayout layout,
    required DateTime updatedAt,
    String? profileName,
  }) async {
    return _applyRemoteLayout(
      kind: PrintDocumentKind.moneyServiceSlip,
      layout: layout,
      updatedAt: updatedAt,
      profileName: profileName,
    );
  }

  @override
  Future<PrintProfile> applyRemoteTransferReceiptLayout({
    required ReceiptLayout layout,
    required DateTime updatedAt,
    String? profileName,
  }) async {
    return _applyRemoteLayout(
      kind: PrintDocumentKind.transferSlip,
      layout: layout,
      updatedAt: updatedAt,
      profileName: profileName,
    );
  }

  Future<PrintProfile> _applyRemoteLayout({
    required PrintDocumentKind kind,
    required ReceiptLayout layout,
    required DateTime updatedAt,
    String? profileName,
  }) async {
    final profiles = await _ensureSeeded(kind);
    final activeIndex = profiles.indexWhere((p) => p.isActive);
    final index = activeIndex >= 0 ? activeIndex : 0;
    final current = profiles[index];
    final updated = current.copyWith(
      name: profileName?.trim().isNotEmpty == true ? profileName!.trim() : null,
      receiptLayout: layout,
      updatedAt: updatedAt.toUtc(),
      syncStatus: 'synced',
      isActive: true,
    );
    final next = [...profiles];
    next[index] = updated;
    await _write(kind, next);
    return updated;
  }

  @override
  Future<PrintProfile> markReceiptSettingsSynced(String profileId) async {
    final profiles = await _ensureSeeded(PrintDocumentKind.receipt);
    final next = [
      for (final profile in profiles)
        profile.id == profileId
            ? profile.copyWith(syncStatus: 'synced')
            : profile,
    ];
    await _write(PrintDocumentKind.receipt, next);
    return next.firstWhere(
      (p) => p.id == profileId,
      orElse: () => next.first,
    );
  }

  @override
  Future<void> setActive({
    required PrintDocumentKind kind,
    required String profileId,
  }) async {
    _rejectReceiptDesign(kind);
    final profiles = await _ensureSeeded(kind);
    final next = [
      for (final profile in profiles)
        profile.copyWith(
          isActive: profile.id == profileId,
          updatedAt: DateTime.now().toUtc(),
        ),
    ];
    if (!next.any((p) => p.isActive) && next.isNotEmpty) {
      next[0] = next[0].copyWith(isActive: true);
    }
    await _write(kind, next);
  }

  @override
  Future<void> deleteProfile({
    required PrintDocumentKind kind,
    required String profileId,
  }) async {
    _rejectReceiptDesign(kind);
    final profiles = await _ensureSeeded(kind);
    if (profiles.length <= 1) {
      return;
    }
    final next = profiles.where((p) => p.id != profileId).toList();
    if (!next.any((p) => p.isActive) && next.isNotEmpty) {
      next[0] = next[0].copyWith(isActive: true);
    }
    await _write(kind, next);
  }

  void _rejectReceiptDesign(PrintDocumentKind kind) {
    if (kind.usesReceiptLayout) {
      throw UnsupportedError('ออกแบบใบเสร็จได้ที่เว็บเท่านั้น');
    }
  }

  Future<List<PrintProfile>> _ensureSeeded(PrintDocumentKind kind) async {
    final existing = _read(kind);
    if (existing.isNotEmpty) {
      return existing;
    }
    final seed = PrintProfile.seed(
      kind,
      id: '${kind.name}_default',
    );
    await _write(kind, [seed]);
    return [seed];
  }

  List<PrintProfile> _read(PrintDocumentKind kind) {
    final raw = _prefs.getString('$_keyPrefix${kind.storageKey}');
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => PrintProfile.fromJson(Map<String, dynamic>.from(e)))
          .where((p) => p.id.isNotEmpty)
          .toList();
    } on Object {
      return const [];
    }
  }

  Future<void> _write(PrintDocumentKind kind, List<PrintProfile> profiles) {
    final payload = jsonEncode(profiles.map((p) => p.toJson()).toList());
    return _prefs.setString('$_keyPrefix${kind.storageKey}', payload);
  }
}
