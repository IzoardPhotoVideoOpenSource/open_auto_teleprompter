import 'package:open_auto_teleprompter/l10n/app_localizations.dart';
import 'package:open_auto_teleprompter/permissions/application_permissions.dart';
import 'package:open_auto_teleprompter/permissions/permission_setup_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

class FakePermissions extends ApplicationPermissions {
  final Map<Permission, PermissionStatus> statuses;
  bool grantOnRequest = false;
  bool failCheck = false;
  int requests = 0;
  int settingsOpened = 0;
  bool permanentlyDeniedOnRequest = false;

  FakePermissions(this.statuses);

  @override
  Future<Map<Permission, PermissionStatus>> read() async {
    if (failCheck) {
      throw StateError('Permission query failed.');
    }
    return Map.of(statuses);
  }

  @override
  Future<PermissionStatus> request(Permission permission) async {
    requests++;
    if (grantOnRequest) {
      statuses[permission] = PermissionStatus.granted;
    }
    // Android reports ordinary denied on subsequent status checks even
    // when the result of requesting is permanentlyDenied.
    if (permanentlyDeniedOnRequest) {
      return PermissionStatus.permanentlyDenied;
    }
    return statuses[permission] ?? PermissionStatus.denied;
  }

  @override
  Future<void> openSettings() async {
    settingsOpened++;
  }
}

void main() {
  Widget app(
    FakePermissions permissions, {
    Locale locale = const Locale('en'),
  }) {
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

  testWidgets('denial blocks entry until every grant and explicit Continue', (
    tester,
  ) async {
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
    expect(permissions.settingsOpened, 0);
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

  testWidgets('revoked notification grant recovers through device settings', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final permissions = FakePermissions({
      Permission.microphone: PermissionStatus.granted,
      Permission.systemAlertWindow: PermissionStatus.granted,
      Permission.notification: PermissionStatus.denied,
    })..grantOnRequest = true;
    await tester.pumpWidget(app(permissions));
    await tester.pumpAndSettle();
    final allowNotifications = find.byKey(
      const ValueKey(Permission.notification),
    );
    await tester.tap(allowNotifications);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);

    // A grant is revoked in system settings while setup remains open.
    await tester.tap(find.text('Open device settings'));
    await tester.pumpAndSettle();
    expect(permissions.settingsOpened, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    permissions.statuses[Permission.notification] = PermissionStatus.denied;
    permissions.grantOnRequest = false;
    permissions.permanentlyDeniedOnRequest = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    // The OS refuses the request without a dialog, so Allow opens settings.
    await tester.tap(allowNotifications);
    await tester.pumpAndSettle();
    expect(permissions.requests, 2);
    expect(permissions.settingsOpened, 2);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    expect(find.text('Ready home'), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    permissions.statuses[Permission.notification] = PermissionStatus.granted;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(find.text('Ready home'), findsOneWidget);
  });

  testWidgets('already granted applicable permissions skip setup', (
    tester,
  ) async {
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

  testWidgets(
    'French setup omits inapplicable overlay and notification grants',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final permissions = FakePermissions({
        Permission.microphone: PermissionStatus.denied,
      });
      await tester.pumpWidget(app(permissions, locale: const Locale('fr')));
      await tester.pumpAndSettle();
      expect(
        find.text('Autorisations d’Open Auto Teleprompter'),
        findsOneWidget,
      );
      expect(find.text('Accès au microphone'), findsOneWidget);
      expect(
        find.text('Affichage par-dessus les autres applications'),
        findsNothing,
      );
      expect(find.text('Notifications'), findsNothing);
      expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    },
  );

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
