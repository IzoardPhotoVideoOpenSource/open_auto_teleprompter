import 'package:auto_teleprompter/teleprompter/teleprompter_session_view.dart';
import 'package:auto_teleprompter/settings/teleprompter_display_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('both hosts reserve header space and retain viewport state',
      (tester) async {
    const childKey = ValueKey('viewport-stateful-child');
    Widget host(bool overlay) => MaterialApp(
      home: Scaffold(
        body: TeleprompterPresentationLayout(
          overlay: overlay,
          preferences: const TeleprompterDisplayPreferences(),
          header: const Text('Header'),
          child: StatefulBuilder(
            key: childKey,
            builder: (context, setState) => const SizedBox.expand(),
          ),
        ),
      ),
    );

    await tester.pumpWidget(host(false));
    final header = find.byKey(const Key('presentation-header'));
    final viewport = find.byKey(const Key('presentation-viewport'));
    final normalHeight = tester.getSize(viewport).height;
    final state = tester.state(find.byKey(childKey));
    expect(state, isNotNull);
    expect(tester.getSize(header).height, 48);
    expect(tester.getTopLeft(viewport).dy, tester.getBottomLeft(header).dy);

    await tester.pumpWidget(host(true));
    expect(header, findsOneWidget);
    expect(tester.getSize(header).height, 48);
    expect(tester.getTopLeft(viewport).dy, tester.getBottomLeft(header).dy);
    expect(tester.getSize(viewport).height, normalHeight);
    final headerBackground = tester.widget<ColoredBox>(
      find.byKey(const Key('presentation-header-background')),
    );
    final viewportBackground = tester.widget<ColoredBox>(
      find.byKey(const Key('presentation-viewport-background')),
    );
    expect(headerBackground.color.a, closeTo(0.6, 0.001));
    expect(viewportBackground.color.a, closeTo(0.5, 0.001));
    expect(tester.state(find.byKey(childKey)), same(state));

    await tester.pumpWidget(host(false));
    expect(tester.getSize(viewport).height, normalHeight);
    expect(tester.state(find.byKey(childKey)), same(state));
  });
}
