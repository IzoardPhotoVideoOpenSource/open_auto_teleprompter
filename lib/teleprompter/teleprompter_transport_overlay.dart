import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

// ============================================================================
// TeleprompterTransportOverlay
// ============================================================================
//
// Purpose:
//   Presents teleprompter transport controls as an overlay on top of the
//   teleprompter text.
//
//   The overlay is intended for the paused state. It provides:
//     - jump to start;
//     - seek to an arbitrary spoken-word position;
//     - jump to end;
//     - Start/Resume.
//
//   The teleprompter session remains responsible for recognition and matching;
//   this widget is deliberately presentation-only.
//
// ============================================================================
class TeleprompterTransportOverlay extends StatelessWidget {
  final int currentWordIndex;

  final int wordCount;

  final bool hasStartedOnce;

  final bool canSeek;

  final bool canResume;

  final String statusMessage;

  final String errorMessage;

  final ValueChanged<int> onSeek;

  final VoidCallback onJumpToStart;

  final VoidCallback onJumpToEnd;

  final VoidCallback onResume;

  const TeleprompterTransportOverlay({
    super.key,
    required this.currentWordIndex,
    required this.wordCount,
    required this.hasStartedOnce,
    required this.canSeek,
    required this.canResume,
    required this.statusMessage,
    required this.errorMessage,
    required this.onSeek,
    required this.onJumpToStart,
    required this.onJumpToEnd,
    required this.onResume,
  });

  // ==========================================================================
  // _maximumWordIndex
  // ==========================================================================
  //
  // Purpose:
  //   Returns the highest valid spoken-word index in the current teleprompter
  //   script.
  //
  // ==========================================================================
  int get _maximumWordIndex {
    if (wordCount <= 1) {
      return 0;
    }

    return wordCount - 1;
  }

  // ==========================================================================
  // _sliderMaximum
  // ==========================================================================
  //
  // Purpose:
  //   Supplies Slider with a non-zero range even for a one-word script.
  //
  //   Seeking remains disabled when the script contains fewer than two words.
  //
  // ==========================================================================
  double get _sliderMaximum {
    if (_maximumWordIndex == 0) {
      return 1;
    }

    return _maximumWordIndex.toDouble();
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the paused transport-control overlay.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    final sliderValue = currentWordIndex.clamp(0, _maximumWordIndex).toDouble();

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
                      onChanged: canSeek && _maximumWordIndex > 0
                          ? (value) {
                              onSeek(value.round());
                            }
                          : null,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton.filledTonal(
                        onPressed: canSeek ? onJumpToStart : null,
                        tooltip: localizations.jumpToStartTooltip,
                        icon: const Icon(Icons.first_page),
                      ),
                      FilledButton.icon(
                        onPressed: canResume ? onResume : null,
                        icon: const Icon(Icons.play_arrow),
                        label: Text(
                          hasStartedOnce
                              ? localizations.resumeButton
                              : localizations.startButton,
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: canSeek ? onJumpToEnd : null,
                        tooltip: localizations.jumpToEndTooltip,
                        icon: const Icon(Icons.last_page),
                      ),
                    ],
                  ),
                  if (statusMessage.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(statusMessage, textAlign: TextAlign.center),
                  ],
                  if (errorMessage.isNotEmpty) ...[
                    const SizedBox(height: 10),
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
    );
  }
}
