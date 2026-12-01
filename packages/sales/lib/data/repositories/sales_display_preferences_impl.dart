import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/sales_display_preferences.dart';

@LazySingleton(as: SalesDisplayPreferences)
class SalesDisplayPreferencesImpl implements SalesDisplayPreferences {
  SalesDisplayPreferencesImpl(this._prefs);

  static const _showCartImagesKey = 'sales_show_cart_images';
  static const _quickKeyOrderKey = 'sales_quick_key_order';

  final SharedPreferences _prefs;

  @override
  Future<bool> getShowCartImages() async =>
      _prefs.getBool(_showCartImagesKey) ?? true;

  @override
  Future<void> setShowCartImages(bool value) async {
    await _prefs.setBool(_showCartImagesKey, value);
  }

  @override
  Future<List<String>> getQuickKeyOrder() async =>
      _prefs.getStringList(_quickKeyOrderKey) ?? const [];

  @override
  Future<void> setQuickKeyOrder(List<String> productIds) async {
    await _prefs.setStringList(_quickKeyOrderKey, productIds);
  }
}
