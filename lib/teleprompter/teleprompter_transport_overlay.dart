import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../settings/teleprompter_display_settings.dart';

// Paused presentation controls. The teleprompter remains visible underneath.
// Repositioning is performed directly by dragging the teleprompter text.
class TeleprompterTransportOverlay extends StatefulWidget {
  final bool canResume;
  final String statusMessage;
  final String errorMessage;
  final double fontSize;
  final double textWidthFraction;
  final bool mirrorText;
  final bool showCurrentWordIndicator;

  final VoidCallback onChangeTeleprompterScript;
  final VoidCallback onOpenSettings;
  final VoidCallback onResume;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<double> onFontSizeChangeEnd;
  final ValueChanged<double> onTextWidthFractionChanged;
  final ValueChanged<double> onTextWidthFractionChangeEnd;
  final ValueChanged<bool> onMirrorTextChanged;
  final ValueChanged<bool> onShowCurrentWordIndicatorChanged;

  const TeleprompterTransportOverlay({
    super.key,
    required this.canResume,
    required this.statusMessage,
    required this.errorMessage,
    required this.fontSize,
    required this.textWidthFraction,
    required this.mirrorText,
    required this.showCurrentWordIndicator,
    required this.onChangeTeleprompterScript,
    required this.onOpenSettings,
    required this.onResume,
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
    extends State<TeleprompterTransportOverlay> {
  bool _displayControlsVisible = false;

  void _toggleDisplayControls() {
    setState(() {
      _displayControlsVisible = !_displayControlsVisible;
    });
  }

  Widget _buildDisplayControls(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final roundedFontSize = widget.fontSize.round();
    final textWidthPercent = (widget.textWidthFraction * 100).round();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 24),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(localizations.fontSizeControlLabel(roundedFontSize)),
        ),
        Slider(
          min: TeleprompterDisplayPreferences.minimumFontSize,
          max: TeleprompterDisplayPreferences.maximumFontSize,
          divisions:
              (TeleprompterDisplayPreferences.maximumFontSize -
                      TeleprompterDisplayPreferences.minimumFontSize)
                  .round(),
          value: widget.fontSize,
          onChanged: widget.onFontSizeChanged,
          onChangeEnd: widget.onFontSizeChangeEnd,
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(localizations.textWidthControlLabel(textWidthPercent)),
        ),
        Slider(
          min: TeleprompterDisplayPreferences.minimumTextWidthFraction,
          max: TeleprompterDisplayPreferences.maximumTextWidthFraction,
          divisions: 60,
          value: widget.textWidthFraction,
          onChanged: widget.onTextWidthFractionChanged,
          onChangeEnd: widget.onTextWidthFractionChangeEnd,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(localizations.currentWordIndicatorLabel),
          subtitle: Text(localizations.currentWordIndicatorExplanation),
          value: widget.showCurrentWordIndicator,
          onChanged: widget.onShowCurrentWordIndicatorChanged,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(localizations.mirrorTextLabel),
          subtitle: Text(localizations.mirrorTextExplanation),
          value: widget.mirrorText,
          onChanged: widget.onMirrorTextChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Theme(
      data: ThemeData.dark(),
      child: SafeArea(
      minimum: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: Colors.black.withValues(alpha: 0.84),
          borderRadius: BorderRadius.circular(20),
          elevation: 8,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: widget.onChangeTeleprompterScript,
                        icon: const Icon(Icons.folder_open),
                        label: Text(localizations.chooseAnotherScriptButton),
                      ),
                      OutlinedButton.icon(
                        onPressed: _toggleDisplayControls,
                        icon: const Icon(Icons.text_fields),
                        label: Text(localizations.displayControlsTooltip),
                      ),
                      OutlinedButton.icon(
                        onPressed: widget.onOpenSettings,
                        icon: const Icon(Icons.settings),
                        label: Text(localizations.settingsTooltip),
                      ),
                    ],
                  ),
                  if (_displayControlsVisible) _buildDisplayControls(context),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: widget.canResume ? widget.onResume : null,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(localizations.resumeButton),
                  ),
                  if (widget.statusMessage.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(widget.statusMessage, textAlign: TextAlign.center),
                  ],
                  if (widget.errorMessage.isNotEmpty) ...[
                    const SizedBox(height: 10),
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
    );
  }
}
