import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../settings/teleprompter_display_settings.dart';
import 'teleprompter_velocity_controller.dart';

// ============================================================================
// TeleprompterTransportOverlay
// ============================================================================
//
// Purpose:
//   Presents paused teleprompter controls as an overlay on top of the text.
//
//   The primary row provides transport controls. A compact secondary display
//   panel can be opened with the typography button to adjust font size, text
//   width, horizontal mirroring, and the optional current-word indicator.
//
//   Display controls affect only the teleprompter text. The overlay itself is
//   never mirrored.
//
// ============================================================================
class TeleprompterTransportOverlay extends StatefulWidget {
  final int currentWordIndex;
  final int wordCount;
  final bool hasStartedOnce;
  final bool canSeek;
  final bool canResume;
  final String statusMessage;
  final String errorMessage;

  final double fontSize;
  final double textWidthFraction;
  final bool mirrorText;
  final bool showCurrentWordIndicator;

  final TeleprompterFollowMode followMode;
  final ValueChanged<TeleprompterFollowMode> onFollowModeChanged;

  final ValueChanged<int> onSeek;
  final VoidCallback onJumpToStart;
  final VoidCallback onJumpToEnd;
  final VoidCallback onResume;

  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<double> onFontSizeChangeEnd;
  final ValueChanged<double> onTextWidthFractionChanged;
  final ValueChanged<double> onTextWidthFractionChangeEnd;
  final ValueChanged<bool> onMirrorTextChanged;
  final ValueChanged<bool> onShowCurrentWordIndicatorChanged;

  const TeleprompterTransportOverlay({
    super.key,
    required this.currentWordIndex,
    required this.wordCount,
    required this.hasStartedOnce,
    required this.canSeek,
    required this.canResume,
    required this.statusMessage,
    required this.errorMessage,
    required this.fontSize,
    required this.textWidthFraction,
    required this.mirrorText,
    required this.showCurrentWordIndicator,
    required this.followMode,
    required this.onFollowModeChanged,
    required this.onSeek,
    required this.onJumpToStart,
    required this.onJumpToEnd,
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

// ============================================================================
// _TeleprompterTransportOverlayState
// ============================================================================
//
// Purpose:
//   Owns only the temporary expanded/collapsed state of the display-control
//   panel.
//
// ============================================================================
class _TeleprompterTransportOverlayState
    extends State<TeleprompterTransportOverlay> {
  bool _displayControlsVisible = false;

  int get _maximumWordIndex => widget.wordCount <= 1 ? 0 : widget.wordCount - 1;

  double get _sliderMaximum =>
      _maximumWordIndex == 0 ? 1 : _maximumWordIndex.toDouble();

  // ========================================================================
  // _toggleDisplayControls
  // ========================================================================
  //
  // Purpose:
  //   Shows or hides the secondary presentation controls.
  //
  // ========================================================================
  void _toggleDisplayControls() {
    setState(() {
      _displayControlsVisible = !_displayControlsVisible;
    });
  }

  // ========================================================================
  // _buildDisplayControls
  // ========================================================================
  //
  // Purpose:
  //   Builds the live teleprompter presentation controls.
  //
  // ========================================================================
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
        // Temporary experimental control; keep the selected mode local to
        // this session until velocity following has been field validated.
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Experimental velocity following'),
          subtitle: const Text('Off: confirmed-position following'),
          value: widget.followMode == TeleprompterFollowMode.velocityDriven,
          onChanged: (enabled) => widget.onFollowModeChanged(
            enabled
                ? TeleprompterFollowMode.velocityDriven
                : TeleprompterFollowMode.positionDriven,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final sliderValue = widget.currentWordIndex
        .clamp(0, _maximumWordIndex)
        .toDouble();

    return SafeArea(
      minimum: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: Colors.black.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(20),
          elevation: 8,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: localizations.teleprompterProgressLabel,
                    child: Slider(
                      min: 0,
                      max: _sliderMaximum,
                      value: sliderValue,
                      onChanged: widget.canSeek && _maximumWordIndex > 0
                          ? (value) => widget.onSeek(value.round())
                          : null,
                    ),
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 14,
                    runSpacing: 10,
                    children: [
                      IconButton.filledTonal(
                        onPressed: widget.canSeek ? widget.onJumpToStart : null,
                        tooltip: localizations.jumpToStartTooltip,
                        icon: const Icon(Icons.first_page),
                      ),
                      FilledButton.icon(
                        onPressed: widget.canResume ? widget.onResume : null,
                        icon: const Icon(Icons.play_arrow),
                        label: Text(
                          widget.hasStartedOnce
                              ? localizations.resumeButton
                              : localizations.startButton,
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: widget.canSeek ? widget.onJumpToEnd : null,
                        tooltip: localizations.jumpToEndTooltip,
                        icon: const Icon(Icons.last_page),
                      ),
                      IconButton.filledTonal(
                        onPressed: _toggleDisplayControls,
                        tooltip: localizations.displayControlsTooltip,
                        isSelected: _displayControlsVisible,
                        icon: const Icon(Icons.text_fields),
                      ),
                    ],
                  ),
                  if (_displayControlsVisible) _buildDisplayControls(context),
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
    );
  }
}
