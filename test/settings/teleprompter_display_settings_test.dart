import 'package:open_auto_teleprompter/settings/teleprompter_display_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test(
    'header is ten percentage points darker in overlay and capped at one',
    () {
      for (final opacity in [0.0, 0.25, 0.5, 0.75, 0.95, 1.0]) {
        final preferences = TeleprompterDisplayPreferences(
          overlayBackgroundOpacity: opacity,
        );
        expect(
          preferences.headerBackgroundOpacity(overlay: true),
          closeTo((opacity + 0.1).clamp(0.0, 1.0), 0.000001),
        );
        expect(preferences.headerBackgroundOpacity(overlay: false), 1.0);
      }
    },
  );

  test('missing stored opacity uses the default', () async {
    final loaded = await TeleprompterDisplaySettings().load();
    expect(loaded.overlayBackgroundOpacity, 0.5);
    expect(loaded.backgroundOpacity(overlay: false), 1.0);
  });

  test('display preferences persist across settings instances', () async {
    for (final opacity in [0.0, 0.25, 1.0]) {
      final preferences = TeleprompterDisplayPreferences(
        overlayBackgroundOpacity: opacity,
        fontSize: 40,
        textWidthFraction: 0.75,
        mirrorText: true,
        showCurrentWordIndicator: false,
      );
      await TeleprompterDisplaySettings().save(preferences);
      final loaded = await TeleprompterDisplaySettings().load();
      expect(loaded.overlayBackgroundOpacity, opacity);
      expect(loaded.backgroundOpacity(overlay: true), opacity);
      expect(loaded.backgroundOpacity(overlay: false), 1.0);
      expect(loaded.fontSize, 40);
      expect(loaded.textWidthFraction, 0.75);
      expect(loaded.mirrorText, isTrue);
      expect(loaded.showCurrentWordIndicator, isFalse);
    }
  });

  test(
    'invalid stored opacity falls back without losing other preferences',
    () async {
      final storage = SharedPreferencesAsync();
      final settings = TeleprompterDisplaySettings(preferences: storage);
      await settings.save(const TeleprompterDisplayPreferences(fontSize: 40));
      for (final opacity in [
        -0.1,
        1.1,
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        await storage.setDouble(
          'teleprompter_display_overlay_background_opacity',
          opacity,
        );
        final loaded = await settings.load();
        expect(loaded.overlayBackgroundOpacity, 0.5);
        expect(loaded.fontSize, 40);
        expect(loaded.backgroundOpacity(overlay: false), 1.0);
      }
    },
  );

  test(
    'overlay opacity defaults to half while normal presentation is opaque',
    () {
      const preferences = TeleprompterDisplayPreferences();
      expect(preferences.backgroundOpacity(overlay: true), 0.5);
      expect(preferences.backgroundOpacity(overlay: false), 1.0);
    },
  );

  test('opacity preference survives unrelated updates and does not affect normal presentation', () {
    for (final opacity in [0.0, 0.25, 1.0]) {
      final preferences = const TeleprompterDisplayPreferences()
          .copyWith(overlayBackgroundOpacity: opacity)
          .copyWith(fontSize: 40);
      expect(preferences.backgroundOpacity(overlay: true), opacity);
      expect(preferences.backgroundOpacity(overlay: false), 1.0);
    }
  });
}
