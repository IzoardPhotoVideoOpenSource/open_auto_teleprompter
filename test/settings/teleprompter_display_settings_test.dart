import 'package:auto_teleprompter/settings/teleprompter_display_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('overlay opacity defaults to half while normal presentation is opaque', () {
    const preferences = TeleprompterDisplayPreferences();
    expect(preferences.backgroundOpacity(overlay: true), 0.5);
    expect(preferences.backgroundOpacity(overlay: false), 1.0);
  });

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
