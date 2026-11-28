import 'package:auto_teleprompter/teleprompter/teleprompter_session_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('normal header reserves space and overlay retains viewport state',
      (tester) async {
    const childKey = ValueKey('viewport-stateful-child');
    Widget host(bool reserveHeader) => MaterialApp(
      home: Scaffold(
        body: TeleprompterPresentationLayout(
          reserveHeader: reserveHeader,
          header: const Text('Header'),
          child: StatefulBuilder(
            key: childKey,
            builder: (context, setState) => const SizedBox.expand(),
          ),
        ),
      ),
    );

    await tester.pumpWidget(host(true));
    final header = find.byKey(const Key('presentation-header'));
    final viewport = find.byKey(const Key('presentation-viewport'));
    final normalHeight = tester.getSize(viewport).height;
    final state = tester.state(find.byKey(childKey));
    expect(state, isNotNull);
    expect(tester.getSize(header).height, 48);
    expect(tester.getTopLeft(viewport).dy, tester.getBottomLeft(header).dy);

    await tester.pumpWidget(host(false));
    expect(header, findsNothing);
    expect(tester.getSize(viewport).height, normalHeight + 48);
    expect(tester.state(find.byKey(childKey)), same(state));

    await tester.pumpWidget(host(true));
    expect(tester.getSize(viewport).height, normalHeight);
    expect(tester.state(find.byKey(childKey)), same(state));
  });
}
