import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../settings/teleprompter_display_settings.dart';

enum ApplicationMenuPage { main, display }

/// Navigation only: the host owns presentation pauses, preferences and actions.
class ApplicationNavigationMenu extends StatefulWidget {
  final TeleprompterDisplayPreferences preferences;
  final bool showApplicationActions;
  final bool showOverlayAction;
  final bool overlayActionEnabled;
  final bool dismissBeforeOverlayAction;
  final bool showOverlayOpacity;
  final bool canDismiss;
  final String statusMessage;
  final String errorMessage;
  final String menuLabel;
  final String displayLabel;
  final String loadScriptLabel;
  final String overlayLabel;
  final VoidCallback onDismiss;
  final VoidCallback onLoadScript;
  final VoidCallback onOpenSettings;
  final VoidCallback onStartOverlay;
  final ValueChanged<TeleprompterDisplayPreferences> onPreferencesChanged;
  final VoidCallback onSavePreferences;

  const ApplicationNavigationMenu({
    super.key,
    required this.preferences,
    required this.menuLabel,
    required this.displayLabel,
    required this.loadScriptLabel,
    required this.overlayLabel,
    required this.onDismiss,
    required this.onLoadScript,
    required this.onOpenSettings,
    required this.onStartOverlay,
    required this.onPreferencesChanged,
    required this.onSavePreferences,
    this.showApplicationActions = true,
    this.showOverlayAction = false,
    this.overlayActionEnabled = false,
    this.dismissBeforeOverlayAction = false,
    this.showOverlayOpacity = false,
    this.canDismiss = true,
    this.statusMessage = '',
    this.errorMessage = '',
  });

  @override
  State<ApplicationNavigationMenu> createState() =>
      _ApplicationNavigationMenuState();
}

class _ApplicationNavigationMenuState extends State<ApplicationNavigationMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slideController;
  ApplicationMenuPage _page = ApplicationMenuPage.main;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..animateTo(1, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _dismiss({bool activateOverlay = false}) async {
    if (!widget.canDismiss || _dismissing) {
      return;
    }
    setState(() => _dismissing = true);
    await _slideController.animateBack(0, curve: Curves.easeInCubic);
    if (mounted) {
      if (activateOverlay) {
        widget.onStartOverlay();
      } else {
        widget.onDismiss();
      }
    }
  }

  void _back() {
    if (_dismissing) {
      return;
    }
    if (_page == ApplicationMenuPage.display) {
      setState(() => _page = ApplicationMenuPage.main);
    } else {
      _dismiss();
    }
  }

  List<Widget> _mainEntries(AppLocalizations strings) => [
    ListTile(
      key: const Key('application-menu-display'),
      leading: const Icon(Icons.tune),
      title: Text(widget.displayLabel),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => setState(() => _page = ApplicationMenuPage.display),
    ),
    if (widget.showOverlayAction)
      ListTile(
        key: const Key('application-menu-overlay'),
        leading: const Icon(Icons.open_in_new),
        title: Text(widget.overlayLabel),
        enabled: widget.overlayActionEnabled,
        onTap: widget.overlayActionEnabled
            ? () {
                if (widget.dismissBeforeOverlayAction) {
                  _dismiss(activateOverlay: true);
                } else {
                  widget.onStartOverlay();
                }
              }
            : null,
      ),
    if (widget.showApplicationActions) ...[
      ListTile(
        key: const Key('application-menu-load-script'),
        leading: const Icon(Icons.folder_open),
        title: Text(widget.loadScriptLabel),
        onTap: widget.onLoadScript,
      ),
      ListTile(
        key: const Key('application-menu-settings'),
        leading: const Icon(Icons.settings),
        title: Text(strings.settingsTooltip),
        onTap: widget.onOpenSettings,
      ),
    ],
  ];

  List<Widget> _displayEntries(AppLocalizations strings) {
    final preferences = widget.preferences;
    return [
      Text(strings.fontSizeControlLabel(preferences.fontSize.round())),
      Slider(
        key: const Key('application-menu-font-size'),
        min: TeleprompterDisplayPreferences.minimumFontSize,
        max: TeleprompterDisplayPreferences.maximumFontSize,
        divisions: (TeleprompterDisplayPreferences.maximumFontSize -
                TeleprompterDisplayPreferences.minimumFontSize)
            .round(),
        value: preferences.fontSize,
        onChanged: (value) => widget.onPreferencesChanged(
          preferences.copyWith(fontSize: value),
        ),
        onChangeEnd: (_) => widget.onSavePreferences(),
      ),
      Text(strings.textWidthControlLabel(
        (preferences.textWidthFraction * 100).round(),
      )),
      Slider(
        key: const Key('application-menu-text-width'),
        min: TeleprompterDisplayPreferences.minimumTextWidthFraction,
        max: TeleprompterDisplayPreferences.maximumTextWidthFraction,
        divisions: 60,
        value: preferences.textWidthFraction,
        onChanged: (value) => widget.onPreferencesChanged(
          preferences.copyWith(textWidthFraction: value),
        ),
        onChangeEnd: (_) => widget.onSavePreferences(),
      ),
      if (widget.showOverlayOpacity) ...[
        Text(strings.overlayBackgroundOpacityLabel(
          (preferences.overlayBackgroundOpacity * 100).round(),
        )),
        Slider(
          key: const Key('overlay-background-opacity-slider'),
          min: 0,
          max: 1,
          divisions: 100,
          value: preferences.overlayBackgroundOpacity,
          onChanged: (value) => widget.onPreferencesChanged(
            preferences.copyWith(overlayBackgroundOpacity: value),
          ),
          onChangeEnd: (_) => widget.onSavePreferences(),
        ),
      ],
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(strings.currentWordIndicatorLabel),
        subtitle: Text(strings.currentWordIndicatorExplanation),
        value: preferences.showCurrentWordIndicator,
        onChanged: (value) {
          widget.onPreferencesChanged(
            preferences.copyWith(showCurrentWordIndicator: value),
          );
          widget.onSavePreferences();
        },
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(strings.mirrorTextLabel),
        subtitle: Text(strings.mirrorTextExplanation),
        value: preferences.mirrorText,
        onChanged: (value) {
          widget.onPreferencesChanged(preferences.copyWith(mirrorText: value));
          widget.onSavePreferences();
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final display = _page == ApplicationMenuPage.display;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            key: const Key('application-menu-backdrop'),
            behavior: HitTestBehavior.opaque,
            onTap: widget.canDismiss ? _dismiss : null,
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.52)),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: AnimatedBuilder(
              animation: _slideController,
              builder: (context, child) => FractionalTranslation(
                translation: Offset(_slideController.value - 1, 0),
                child: child,
              ),
              child: SizedBox(
                key: const Key('application-menu-panel'),
                width: math.min(constraints.maxWidth * 0.88, 520.0),
                height: constraints.maxHeight,
                child: Material(
                  color: Theme.of(context).colorScheme.surface
                      .withValues(alpha: 0.88),
                  elevation: 14,
                  child: SafeArea(
                    child: AbsorbPointer(
                      absorbing: _dismissing,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  key: const Key('application-menu-back'),
                                  tooltip: display
                                      ? MaterialLocalizations.of(context)
                                          .backButtonTooltip
                                      : MaterialLocalizations.of(context)
                                          .closeButtonTooltip,
                                  onPressed: display || widget.canDismiss
                                      ? _back
                                      : null,
                                  icon: const Icon(Icons.arrow_back),
                                ),
                                Expanded(
                                  child: Text(
                                    display ? widget.displayLabel : widget.menuLabel,
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ...(display ? _displayEntries(strings) : _mainEntries(strings)),
                            if (widget.statusMessage.isNotEmpty)
                              Text(widget.statusMessage),
                            if (widget.errorMessage.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(
                                  widget.errorMessage,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
