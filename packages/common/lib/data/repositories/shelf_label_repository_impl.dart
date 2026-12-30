import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/shelf_label_layout.dart';
import '../../domain/repositories/shelf_label_repository.dart';

@LazySingleton(as: ShelfLabelRepository)
class ShelfLabelRepositoryImpl implements ShelfLabelRepository {
  ShelfLabelRepositoryImpl(this._prefs);

  static const _key = 'shelf_label_settings';

  final SharedPreferences _prefs;

  @override
  Future<ShelfLabelSettings> getSettings() async {
    final raw = _prefs.getString(_key);
    if (raw == null) return ShelfLabelSettings.fallback;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic>
          ? ShelfLabelSettings.fromJson(decoded)
          : ShelfLabelSettings.fallback;
    } on FormatException {
      return ShelfLabelSettings.fallback;
    }
  }

  @override
  Future<void> applyRemote(ShelfLabelSettings settings) async {
    if (!settings.fromWeb) return;
    await _prefs.setString(_key, jsonEncode(settings.toJson()));
  }
}
