import 'package:open_auto_teleprompter/teleprompter/teleprompter_presentation_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('foreground return resumes only normal presentation without a menu', () {
    for (final state in TeleprompterPresentationState.values) {
      for (final visible in [false, true]) {
        for (final menu in [false, true]) {
          expect(
            state.shouldResumeInForeground(
              appVisible: visible,
              menuVisible: menu,
            ),
            state == TeleprompterPresentationState.normal && visible && !menu,
          );
        }
      }
    }
  });

  test('normal presentation permits recognition only while visible', () {
    const state = TeleprompterPresentationState.normal;
    expect(state.hasOverlay, isFalse);
    expect(state.allowsRecognition(appVisible: true), isTrue);
    expect(state.allowsRecognition(appVisible: false), isFalse);
    expect(state.allowsManualScrolling, isTrue);
  });

  test('activation permits ongoing capture during renderer handoff', () {
    const state = TeleprompterPresentationState.overlayActivating;
    expect(state.hasOverlay, isTrue);
    expect(state.allowsRecognition(appVisible: false), isTrue);
    expect(state.allowsManualScrolling, isFalse);
  });

  test('visible overlay permits recognition independently of Activity', () {
    const state = TeleprompterPresentationState.overlayVisible;
    expect(state.hasOverlay, isTrue);
    expect(state.allowsRecognition(appVisible: false), isTrue);
    expect(state.allowsRecognition(appVisible: true), isTrue);
    expect(state.allowsManualScrolling, isTrue);
  });

  test('hidden and stopping presentations block recognition and scrolling', () {
    for (final state in [
      TeleprompterPresentationState.overlayHidden,
      TeleprompterPresentationState.overlayHiddenPaused,
      TeleprompterPresentationState.overlayStopping,
    ]) {
      expect(state.allowsRecognition(appVisible: true), isFalse);
      expect(state.allowsRecognition(appVisible: false), isFalse);
      expect(state.allowsManualScrolling, isFalse);
    }
    expect(TeleprompterPresentationState.overlayHidden.hasOverlay, isTrue);
    expect(TeleprompterPresentationState.overlayStopping.hasOverlay, isFalse);
  });
}
