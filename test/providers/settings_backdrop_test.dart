import 'package:cashbook/core/theme/app_colors.dart';
import 'package:cashbook/providers/settings_provider.dart';
import 'package:cashbook/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDb implements DatabaseService {
  final Map<String, String> store = {};

  @override
  Future<String?> getSetting(String key) async => store[key];

  @override
  Future<void> setSetting(String key, String value) async {
    store[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('SettingsProvider defaults to plain backdrop and persists changes', () async {
    final db = _FakeDb();
    final provider = SettingsProvider(db);

    expect(provider.appBackdrop, AppBackdrop.plain);

    await provider.setAppBackdrop(AppBackdrop.lavender);
    expect(provider.appBackdrop, AppBackdrop.lavender);
    expect(await db.getSetting('app_backdrop'), 'lavender');

    final reloaded = SettingsProvider(db);
    await reloaded.loadTheme();
    expect(reloaded.appBackdrop, AppBackdrop.lavender);
  });

  test('AppColors.materialFromStorage preserves legacy and new palettes', () {
    expect(AppColors.materialFromStorage('emerald'), MaterialPalette.emerald);
    expect(AppColors.materialFromStorage('sky'), MaterialPalette.sky);
    expect(AppColors.materialFromStorage('indigo'), MaterialPalette.indigo);
    expect(AppColors.materialFromStorage('unknown'), MaterialPalette.emerald);
  });
}
