# Swipe-to-reposition teleprompter update

This increment modifies only:

- `lib/teleprompter/teleprompter_view.dart`
- `lib/teleprompter/teleprompter_session_view.dart`

Behaviour:

1. While speech recognition is running, vertical touch scrolling is enabled.
2. Beginning a manual drag stops speech recognition without leaving immersive
   teleprompter mode or showing the normal pause controls.
3. The smooth automatic follower is suspended during the gesture.
4. When the scroll and any fling settle, the visible spoken word nearest the
   centre of the screen becomes the new logical current word.
5. `ScriptMatcher` is moved to the same word.
6. Recognition restarts automatically, but only after the previous recognition
   session has emitted its stopped event.
7. Ordinary taps still pause the teleprompter and reveal controls.
8. The existing slider transport remains available while normally paused.

Suggested validation:

```bash
dart format lib
flutter analyze
flutter test
flutter run -d CPH2791
```

Manual test:

- Start the teleprompter and speak normally.
- While it is listening, swipe vertically through the script.
- Confirm speech following stops during the swipe.
- Release the screen and let any fling settle.
- If the optional current-word indicator is enabled, confirm the underline moves
  to a word near the centre of the display.
- Continue speaking from that point and confirm recognition resumes there.
- Repeat with a long swipe and with a short corrective swipe.
- Confirm an ordinary tap still pauses and reveals the controls.
