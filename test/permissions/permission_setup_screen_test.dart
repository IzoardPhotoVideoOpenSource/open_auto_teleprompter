import 'package:auto_teleprompter/l10n/app_localizations.dart';
import 'package:auto_teleprompter/permissions/application_permissions.dart';
import 'package:auto_teleprompter/permissions/permission_setup_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

class FakePermissions extends ApplicationPermissions {
  final Map<Permission, PermissionStatus> statuses;
  bool grantOnRequest = false;
  bool failCheck = false;
  int requests = 0;

  FakePermissions(this.statuses);

  @override
  Future<Map<Permission, PermissionStatus>> read() async {
    if (failCheck) {
      throw StateError('Permission query failed.');
    }
    return Map.of(statuses);
  }

  @override
  Future<void> request(Permission permission) async {
    requests++;
    if (grantOnRequest) {
      statuses[permission] = PermissionStatus.granted;
    }
  }
}

void main() {
  Widget app(FakePermissions permissions, {Locale locale = const Locale('en')}) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: PermissionReadinessGate(
        permissions: permissions,
        child: const Scaffold(body: Text('Ready home')),
      ),
    );
  }

  final continueButton = find.byKey(const Key('permissions-continue'));

  testWidgets('denial blocks entry until every grant and explicit Continue', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final permissions = FakePermissions({
      Permission.microphone: PermissionStatus.denied,
      Permission.systemAlertWindow: PermissionStatus.denied,
      Permission.notification: PermissionStatus.granted,
    });
    await tester.pumpWidget(app(permissions));
    await tester.pumpAndSettle();
    expect(find.text('Ready home'), findsNothing);
    expect(permissions.requests, 0);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey(Permission.microphone)));
    await tester.pumpAndSettle();
    expect(permissions.requests, 1);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    permissions.grantOnRequest = true;
    await tester.tap(find.byKey(const ValueKey(Permission.microphone)));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey(Permission.systemAlertWindow)));
    await tester.pumpAndSettle();
    expect(find.text('Ready home'), findsNothing);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(find.text('Ready home'), findsOneWidget);
  });

  testWidgets('already granted applicable permissions skip setup', (tester) async {
    final permissions = FakePermissions({
      Permission.microphone: PermissionStatus.granted,
    });
    await tester.pumpWidget(app(permissions));
    await tester.pumpAndSettle();
    expect(find.text('Ready home'), findsOneWidget);
    expect(permissions.requests, 0);
  });

  testWidgets('failed permission query cannot bypass setup', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final permissions = FakePermissions({
      Permission.microphone: PermissionStatus.granted,
    })..failCheck = true;
    await tester.pumpWidget(app(permissions));
    await tester.pumpAndSettle();
    expect(find.text('Unable to check permissions.'), findsOneWidget);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    expect(find.text('Ready home'), findsNothing);
  });

  testWidgets('French setup omits inapplicable overlay and notification grants', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final permissions = FakePermissions({
      Permission.microphone: PermissionStatus.denied,
    });
    await tester.pumpWidget(app(permissions, locale: const Locale('fr')));
    await tester.pumpAndSettle();
    expect(find.text('Autorisations d’AutoTeleprompter'), findsOneWidget);
    expect(find.text('Accès au microphone'), findsOneWidget);
    expect(find.text('Affichage par-dessus les autres applications'), findsNothing);
    expect(find.text('Notifications'), findsNothing);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
  });

  testWidgets('return from device settings refreshes grants', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final permissions = FakePermissions({
      Permission.microphone: PermissionStatus.denied,
    });
    await tester.pumpWidget(app(permissions));
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    permissions.statuses[Permission.microphone] = PermissionStatus.granted;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);
    expect(find.text('Ready home'), findsNothing);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(find.text('Ready home'), findsOneWidget);
  });
}
