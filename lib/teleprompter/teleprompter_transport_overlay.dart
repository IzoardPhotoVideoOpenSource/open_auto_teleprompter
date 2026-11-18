import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../settings/teleprompter_display_settings.dart';

// Full-height presentation menu: the teleprompter stays in place behind a
// dimmed barrier. The controls slide in from the left; outside taps dismiss.
class TeleprompterTransportOverlay extends StatelessWidget {
  final bool canDismiss;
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
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final roundedFontSize = fontSize.round();
    final textWidthPercent = (textWidthFraction * 100).round();

    return Theme(
      data: ThemeData.dark(),
      child: LayoutBuilder(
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
                onTap: canDismiss ? onDismiss : null,
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.72),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: -1, end: 0),
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  builder: (context, slideFraction, child) =>
                      FractionalTranslation(
                        translation: Offset(slideFraction, 0),
                        child: child,
                      ),
                  child: SizedBox(
                    width: menuWidth,
                    height: constraints.maxHeight,
                    child: Material(
                      color: const Color(0xFF202020),
                      elevation: 14,
                      child: SafeArea(
                        child: GestureDetector(
                          key: const Key('teleprompter-menu-surface'),
                          behavior: HitTestBehavior.opaque,
                          onTap: canDismiss ? onDismiss : null,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  localizations.displayControlsTooltip,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge,
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  localizations.fontSizeControlLabel(
                                    roundedFontSize,
                                  ),
                                ),
                                Slider(
                                  min: TeleprompterDisplayPreferences.minimumFontSize,
                                  max: TeleprompterDisplayPreferences.maximumFontSize,
                                  divisions: (
                                    TeleprompterDisplayPreferences.maximumFontSize -
                                    TeleprompterDisplayPreferences.minimumFontSize
                                  ).round(),
                                  value: fontSize,
                                  onChanged: onFontSizeChanged,
                                  onChangeEnd: onFontSizeChangeEnd,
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
                                  value: textWidthFraction,
                                  onChanged: onTextWidthFractionChanged,
                                  onChangeEnd: onTextWidthFractionChangeEnd,
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    localizations.currentWordIndicatorLabel,
                                  ),
                                  subtitle: Text(
                                    localizations.currentWordIndicatorExplanation,
                                  ),
                                  value: showCurrentWordIndicator,
                                  onChanged: onShowCurrentWordIndicatorChanged,
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(localizations.mirrorTextLabel),
                                  subtitle: Text(
                                    localizations.mirrorTextExplanation,
                                  ),
                                  value: mirrorText,
                                  onChanged: onMirrorTextChanged,
                                ),
                                const Divider(height: 36),
                                OutlinedButton.icon(
                                  onPressed: onChangeTeleprompterScript,
                                  icon: const Icon(Icons.folder_open),
                                  label: Text(
                                    localizations.chooseAnotherScriptButton,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: onOpenSettings,
                                  icon: const Icon(Icons.settings),
                                  label: Text(localizations.settingsTooltip),
                                ),
                                if (statusMessage.isNotEmpty) ...[
                                  const SizedBox(height: 20),
                                  Text(
                                    statusMessage,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                                if (errorMessage.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    errorMessage,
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
      ),
    );
  }
}
