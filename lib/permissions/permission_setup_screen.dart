import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../l10n/app_localizations.dart';
import 'application_permissions.dart';

/// Shared screen for initial setup and permission review from Settings.
class PermissionSetupScreen extends StatefulWidget {
  final ApplicationPermissions permissions;
  final VoidCallback? onReady;

  const PermissionSetupScreen({
    super.key,
    this.permissions = const ApplicationPermissions(),
    this.onReady,
  });

  @override
  State<PermissionSetupScreen> createState() => _PermissionSetupScreenState();
}

class _PermissionSetupScreenState extends State<PermissionSetupScreen>
    with WidgetsBindingObserver {
  Map<Permission, PermissionStatus> _statuses = const {};
  bool _busy = false;
  bool _checkFailed = false;
  bool _initialCheck = true;

  bool get _ready =>
      !_checkFailed && ApplicationPermissions.allGranted(_statuses);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refresh());
    }
  }

  Future<void> _refresh({
    Future<void> Function()? action,
    bool continueWhenReady = false,
  }) async {
    if (_busy) {
      return;
    }

    setState(() {
      _busy = true;
      _checkFailed = false;
    });

    try {
      if (action != null) {
        await action();
      }
      final statuses = await widget.permissions.read();
      if (!mounted) {
        return;
      }
      final skipSetup =
          _initialCheck && ApplicationPermissions.allGranted(statuses);
      setState(() {
        _statuses = statuses;
        _initialCheck = false;
        _busy = false;
      });

      // Already-ready installations need no setup interaction. Once setup
      // has been shown, require explicit Continue after all grants.
      if (_ready && (skipSetup || continueWhenReady)) {
        widget.onReady?.call();
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _checkFailed = true;
        _busy = false;
      });
    }
  }

  Future<void> _requestPermission(Permission permission) async {
    // Android status checks cannot distinguish permanent denial from an
    // ordinary denial. Only the request result supplies that distinction.
    final result = await widget.permissions.request(permission);
    if (mounted && (result.isPermanentlyDenied || result.isRestricted)) {
      await widget.permissions.openSettings();
    }
  }

  Widget _permissionRow(
    Permission permission,
    String title,
    String explanation,
  ) {
    final strings = AppLocalizations.of(context);
    final status = _statuses[permission];
    if (status == null) {
      return const SizedBox.shrink();
    }
    final granted = status.isGranted;
    final useSettings = status.isPermanentlyDenied || status.isRestricted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(explanation),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(granted ? Icons.check_circle_outline : Icons.info_outline),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  granted
                      ? strings.permissionGranted
                      : strings.permissionNotGranted,
                ),
              ),
            ],
          ),
          if (!granted)
            OutlinedButton(
              key: ValueKey(permission),
              onPressed: _busy
                  ? null
                  : () => unawaited(
                      _refresh(
                        action: useSettings
                            ? widget.permissions.openSettings
                            : () => _requestPermission(permission),
                      ),
                    ),
              child: Text(
                useSettings
                    ? strings.permissionOpenSettingsButton
                    : strings.permissionAllowButton,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final setup = widget.onReady != null;
    return Scaffold(
      appBar: AppBar(title: Text(strings.permissionsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(strings.permissionsIntroduction),
            const SizedBox(height: 24),
            if (_busy) const LinearProgressIndicator(),
            _permissionRow(
              Permission.microphone,
              strings.permissionMicrophoneTitle,
              strings.permissionMicrophoneExplanation,
            ),
            _permissionRow(
              Permission.systemAlertWindow,
              strings.permissionOverlayTitle,
              strings.permissionOverlayExplanation,
            ),
            _permissionRow(
              Permission.notification,
              strings.permissionNotificationsTitle,
              strings.permissionNotificationsExplanation,
            ),
            Text(
              strings.permissionInternetTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(strings.permissionInternetExplanation),
            const SizedBox(height: 24),
            Text(strings.permissionsClosing),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => unawaited(
                      _refresh(action: widget.permissions.openSettings),
                    ),
              child: Text(strings.permissionOpenSettingsButton),
            ),
            if (_checkFailed) ...[
              Text(strings.permissionsUnableToCheck),
              OutlinedButton(
                onPressed: _busy ? null : () => unawaited(_refresh()),
                child: Text(strings.permissionsRetryButton),
              ),
            ],
            if (setup) ...[
              const SizedBox(height: 16),
              if (!_ready) Text(strings.permissionsRequired),
              FilledButton(
                key: const Key('permissions-continue'),
                onPressed: _ready && !_busy
                    ? () => unawaited(_refresh(continueWhenReady: true))
                    : null,
                child: Text(strings.permissionsContinueButton),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Gates entry to the Android application without persisting permission state.
class PermissionReadinessGate extends StatefulWidget {
  final Widget child;
  final ApplicationPermissions permissions;

  const PermissionReadinessGate({
    super.key,
    required this.child,
    this.permissions = const ApplicationPermissions(),
  });

  @override
  State<PermissionReadinessGate> createState() =>
      _PermissionReadinessGateState();
}

class _PermissionReadinessGateState extends State<PermissionReadinessGate> {
  bool _ready = false;

  @override
  Widget build(BuildContext context) {
    if (_ready) {
      return widget.child;
    }
    return PermissionSetupScreen(
      permissions: widget.permissions,
      onReady: () => setState(() => _ready = true),
    );
  }
}
