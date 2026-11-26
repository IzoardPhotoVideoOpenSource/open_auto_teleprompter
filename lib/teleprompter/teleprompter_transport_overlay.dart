import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../settings/teleprompter_display_settings.dart';
import '../widgets/teleprompter_section_heading.dart';

// Full-height presentation menu: the teleprompter stays in place behind a
// dimmed barrier. The controls slide in from the left; outside taps dismiss.
class TeleprompterTransportOverlay extends StatefulWidget {
  final bool canDismiss;
  final bool showApplicationActions;
  final bool showOverlayOpacity;
  final double overlayBackgroundOpacity;
  final ValueChanged<double>? onOverlayBackgroundOpacityChanged;
  final ValueChanged<double>? onOverlayBackgroundOpacityChangeEnd;
  final String statusMessage;
  final String errorMessage;
  final double fontSize;
  final double textWidthFraction;
  final bool mirrorText;
  final bool showCurrentWordIndicator;

  final VoidCallback onChangeTeleprompterScript;
  final VoidCallback onOpenSettings;
  final VoidCallback onDismiss;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<double> onFontSizeChangeEnd;
  final ValueChanged<double> onTextWidthFractionChanged;
  final ValueChanged<double> onTextWidthFractionChangeEnd;
  final ValueChanged<bool> onMirrorTextChanged;
  final ValueChanged<bool> onShowCurrentWordIndicatorChanged;

  const TeleprompterTransportOverlay({
    super.key,
    required this.canDismiss,
    this.showApplicationActions = true,
    this.showOverlayOpacity = false,
    this.overlayBackgroundOpacity =
        TeleprompterDisplayPreferences.defaultOverlayBackgroundOpacity,
    this.onOverlayBackgroundOpacityChanged,
    this.onOverlayBackgroundOpacityChangeEnd,
    required this.statusMessage,
    required this.errorMessage,
    required this.fontSize,
    required this.textWidthFraction,
    required this.mirrorText,
    required this.showCurrentWordIndicator,
    required this.onChangeTeleprompterScript,
    required this.onOpenSettings,
    required this.onDismiss,
    required this.onFontSizeChanged,
    required this.onFontSizeChangeEnd,
    required this.onTextWidthFractionChanged,
    required this.onTextWidthFractionChangeEnd,
    required this.onMirrorTextChanged,
    required this.onShowCurrentWordIndicatorChanged,
  });

  @override
  State<TeleprompterTransportOverlay> createState() =>
      _TeleprompterTransportOverlayState();
}

class _TeleprompterTransportOverlayState
    extends State<TeleprompterTransportOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slideController;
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

  Future<void> _requestDismiss() async {
    if (!widget.canDismiss || _dismissing) {
      return;
    }
    _dismissing = true;
    // Close by returning to the left edge, reversing the opening motion.
    await _slideController.animateBack(0, curve: Curves.easeInCubic);
    if (mounted) {
      widget.onDismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final roundedFontSize = widget.fontSize.round();
    final textWidthPercent = (widget.textWidthFraction * 100).round();

    return LayoutBuilder(
      builder: (context, constraints) {
        final menuWidth = math.min(constraints.maxWidth * 0.88, 520.0);

        return Stack(
          fit: StackFit.expand,
          children: [
            // A separate barrier consumes taps outside the menu; none reach
            // the underlying teleprompter's tap/scroll recognizers.
            GestureDetector(
              key: const Key('teleprompter-menu-backdrop'),
              behavior: HitTestBehavior.opaque,
              onTap: widget.canDismiss ? _requestDismiss : null,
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
                  width: menuWidth,
                  height: constraints.maxHeight,
                  child: Material(
                    color: Theme.of(context).colorScheme.surface
                        .withValues(alpha: 0.88),
                    elevation: 14,
                    child: SafeArea(
                      child: GestureDetector(
                        key: const Key('teleprompter-menu-surface'),
                        behavior: HitTestBehavior.opaque,
                        onTap: widget.canDismiss ? _requestDismiss : null,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TeleprompterSectionHeading(
                                icon: Icons.tune,
                                title: localizations.displayControlsTooltip,
                              ),
                              const SizedBox(height: 24),
                              Text(
                                localizations.fontSizeControlLabel(
                                  roundedFontSize,
                                ),
                              ),
                              Slider(
                                min: TeleprompterDisplayPreferences
                                    .minimumFontSize,
                                max: TeleprompterDisplayPreferences
                                    .maximumFontSize,
                                divisions:
                                    (TeleprompterDisplayPreferences
                                                .maximumFontSize -
                                            TeleprompterDisplayPreferences
                                                .minimumFontSize)
                                        .round(),
                                value: widget.fontSize,
                                onChanged: widget.onFontSizeChanged,
                                onChangeEnd: widget.onFontSizeChangeEnd,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                localizations.textWidthControlLabel(
                                  textWidthPercent,
                                ),
                              ),
                              Slider(
                                min: TeleprompterDisplayPreferences
                                    .minimumTextWidthFraction,
                                max: TeleprompterDisplayPreferences
                                    .maximumTextWidthFraction,
                                divisions: 60,
                                value: widget.textWidthFraction,
                                onChanged: widget.onTextWidthFractionChanged,
                                onChangeEnd:
                                    widget.onTextWidthFractionChangeEnd,
                              ),
                              if (widget.showOverlayOpacity) ...[
                                const SizedBox(height: 8),
                                Text(
                                  localizations.overlayBackgroundOpacityLabel(
                                    (widget.overlayBackgroundOpacity * 100)
                                        .round(),
                                  ),
                                ),
                                Slider(
                                  key: const Key(
                                    'overlay-background-opacity-slider',
                                  ),
                                  min: 0,
                                  max: 1,
                                  divisions: 100,
                                  value: widget.overlayBackgroundOpacity,
                                  onChanged:
                                      widget.onOverlayBackgroundOpacityChanged,
                                  onChangeEnd: widget
                                      .onOverlayBackgroundOpacityChangeEnd,
                                ),
                              ],
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  localizations.currentWordIndicatorLabel,
                                ),
                                subtitle: Text(
                                  localizations.currentWordIndicatorExplanation,
                                ),
                                value: widget.showCurrentWordIndicator,
                                onChanged:
                                    widget.onShowCurrentWordIndicatorChanged,
                              ),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(localizations.mirrorTextLabel),
                                subtitle: Text(
                                  localizations.mirrorTextExplanation,
                                ),
                                value: widget.mirrorText,
                                onChanged: widget.onMirrorTextChanged,
                              ),
                              if (widget.showApplicationActions) ...[
                                const Divider(height: 36),
                                OutlinedButton.icon(
                                  onPressed: widget.onChangeTeleprompterScript,
                                  icon: const Icon(Icons.folder_open),
                                  label: Text(
                                    localizations.chooseAnotherScriptButton,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: widget.onOpenSettings,
                                  icon: const Icon(Icons.settings),
                                  label: Text(localizations.settingsTooltip),
                                ),
                              ],
                              if (widget.statusMessage.isNotEmpty) ...[
                                const SizedBox(height: 20),
                                Text(
                                  widget.statusMessage,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                              if (widget.errorMessage.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text(
                                  widget.errorMessage,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ],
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
        );
      },
    );
  }
}
