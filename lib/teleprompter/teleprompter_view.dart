import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:logging/logging.dart';

import '../logging/logging_config.dart';

import '../models/script_line.dart';
import '../models/teleprompter_document.dart';
import 'teleprompter_velocity_controller.dart';

// ============================================================================
// TeleprompterView
// ============================================================================
//
// Purpose:
//   Displays the parsed contents of a TeleprompterDocument.
//
//   The view understands the presentation semantics of ScriptLine:
//
//       spoken
//           Rendered as normal teleprompter text. The current spoken word can
//           optionally be indicated with a subtle underline and is
//           automatically scrolled to the reading position.
//
//       stageDirection
//           Rendered visibly but distinctly from spoken text. Stage directions
//           contain no matchable words and therefore never participate in
//           current-word highlighting.
//
//       heading
//           Rendered prominently as document structure, but excluded from
//           speech matching and current-word highlighting.
//
//       spacer
//           Produces visual spacing between script elements.
//
//   Speech matching remains entirely outside this widget. When manual
//   scrolling is enabled, the view reports the spoken word nearest the centre
//   of the screen so the session can synchronise the matcher to that position.
//
// ============================================================================
class TeleprompterView extends StatefulWidget {
  final TeleprompterDocument teleprompterScriptDocument;

  final int currentWordIndex;

  final int positionRequestId;

  final bool velocityFollowingActive;

  final TeleprompterVelocityController? velocityController;

  final int Function()? velocityElapsedMilliseconds;

  final double Function()? velocityBaseWordsPerMinute;

  final double fontSize;

  final double textWidthFraction;

  final bool mirrorText;

  final bool showCurrentWordIndicator;

  final bool manualScrollingEnabled;

  final bool manualRepositioning;

  final VoidCallback? onManualScrollStart;

  final ValueChanged<int>? onManualScrollEnd;

  final double lineHeight;

  final Color textColor;

  final Color currentWordIndicatorColor;

  final Color nonSpokenTextColor;

  const TeleprompterView({
    super.key,
    required this.teleprompterScriptDocument,
    required this.currentWordIndex,
    this.positionRequestId = 0,
    this.velocityFollowingActive = false,
    this.velocityController,
    this.velocityElapsedMilliseconds,
    this.velocityBaseWordsPerMinute,
    this.fontSize = 32,
    this.textWidthFraction = 1.0,
    this.mirrorText = false,
    this.showCurrentWordIndicator = false,
    this.manualScrollingEnabled = false,
    this.manualRepositioning = false,
    this.onManualScrollStart,
    this.onManualScrollEnd,
    this.lineHeight = 1.5,
    this.textColor = Colors.white,
    this.currentWordIndicatorColor = const Color(0xFFB8A45A),
    this.nonSpokenTextColor = Colors.white60,
  });

  @override
  State<TeleprompterView> createState() => TeleprompterViewState();
}

// ============================================================================
// _ScrollMode
// ============================================================================
//
// Purpose:
//   Distinguishes normal recognition following from explicit visual
//   repositioning operations.
//
// ============================================================================
enum _ScrollMode { quickReposition, immediate }

// ============================================================================
// TeleprompterViewState
// ============================================================================
//
// Purpose:
//   Maintains scrolling state and rendered-line keys needed to locate the
//   currently spoken word on screen.
//
// ============================================================================
class TeleprompterViewState extends State<TeleprompterView>
    with SingleTickerProviderStateMixin {
  // Position the spoken reading row at 30% of the visible viewport.
  static const double _readingRowFraction = 0.30;
  static const double _minimumVisibleConfirmedWordFraction = 0.10;

  static final Logger _logger = LoggingConfig.createLogger('TeleprompterView');
  final Stopwatch _scrollDiagnosticsClock = Stopwatch()..start();

  late final ScrollController _scrollController = ScrollController(
    onAttach: _handleScrollPositionAttach,
    onDetach: _handleScrollPositionDetach,
  );

  final GlobalKey _viewportKey = GlobalKey();

  late List<GlobalKey> _lineKeys;

  late final Ticker _scrollTicker;

  Duration _previousTickElapsed = Duration.zero;

  Size _lastViewportSize = Size.zero;

  bool _manualScrollActive = false;
  bool _manualPointerReleased = false;

  // Visual progress is independent of ScriptMatcher.currentWordIndex.
  double? _velocityVisualWordPosition;
  double? _velocityPixelsPerWord;
  int? _velocityScaleReferenceWord;
  int _lastVelocitySampleMs = -250;
  double _stageAdvanceWordsPerSecond = 0;
  int? _stageAdvanceTargetWordIndex;

  // Shared scale for all visible, non-spoken text. May become a display setting.
  static const double _nonSpokenFontScale = 0.65;

  // ==========================================================================
  // initState
  // ==========================================================================
  //
  // Purpose:
  //   Creates one render key for each logical document line.
  //
  // ==========================================================================
  @override
  void initState() {
    super.initState();

    _scrollTicker = createTicker(_handleVelocityTick);

    _createLineKeys();

    _scheduleScroll(mode: _ScrollMode.immediate);
  }

  bool get _canRunVelocity =>
      widget.velocityFollowingActive &&
      !widget.manualRepositioning &&
      widget.velocityController != null &&
      widget.velocityElapsedMilliseconds != null &&
      widget.velocityBaseWordsPerMinute != null &&
      widget.teleprompterScriptDocument.wordCount > 0;

  // ==========================================================================
  // didUpdateWidget
  // ==========================================================================
  //
  // Purpose:
  //   Responds to document or current-word changes.
  //
  //   New line keys are generated if the document structure changes. A scroll
  //   calculation is scheduled whenever the current word changes.
  //
  // ==========================================================================
  @override
  void didUpdateWidget(TeleprompterView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.teleprompterScriptDocument !=
        widget.teleprompterScriptDocument) {
      _createLineKeys();
    }

    final transportPositionChanged =
        oldWidget.positionRequestId != widget.positionRequestId;

    final layoutChanged =
        oldWidget.fontSize != widget.fontSize ||
        oldWidget.textWidthFraction != widget.textWidthFraction ||
        oldWidget.teleprompterScriptDocument !=
            widget.teleprompterScriptDocument;

    final wasVelocityRunning =
        oldWidget.velocityFollowingActive && !oldWidget.manualRepositioning;
    if (wasVelocityRunning && !_canRunVelocity) {
      _stopSmoothFollower();
      _velocityVisualWordPosition = null;
      _velocityPixelsPerWord = null;
      _velocityScaleReferenceWord = null;
    }
    if (transportPositionChanged || layoutChanged) {
      _velocityVisualWordPosition = null;
      _velocityPixelsPerWord = null;
      _velocityScaleReferenceWord = null;
      _scheduleScroll(
        mode: transportPositionChanged
            ? _ScrollMode.quickReposition
            : _ScrollMode.immediate,
      );
    }
    if (_canRunVelocity) {
      _startVelocityTicker();
    }
  }

  // ==========================================================================
  // dispose
  // ==========================================================================
  //
  // Purpose:
  //   Releases the ScrollController owned by this widget.
  //
  // ==========================================================================
  @override
  void dispose() {
    _scrollTicker.dispose();

    _scrollController.dispose();

    super.dispose();
  }

  // ==========================================================================
  // _createLineKeys
  // ==========================================================================
  //
  // Purpose:
  //   Creates a render key corresponding to every logical document line.
  //
  //   Only spoken-line keys are used for word-position lookup, but maintaining
  //   a one-to-one relationship with document lines keeps indexing simple and
  //   deterministic.
  //
  // ==========================================================================
  void _createLineKeys() {
    _lineKeys = List<GlobalKey>.generate(
      widget.teleprompterScriptDocument.lines.length,
      (_) => GlobalKey(),
    );
  }

  // ==========================================================================
  // _handleScrollNotification
  // ==========================================================================
  //
  // Purpose:
  //   Detects user-driven vertical scrolling without treating programmatic
  //   smooth-follow movement as manual transport.
  //
  //   A touch drag stops the automatic smooth follower immediately. When the
  //   drag and any resulting ballistic scroll have settled, the spoken word
  //   nearest the reading row is reported to the session.
  //
  // ==========================================================================
  void _handleScrollPositionAttach(ScrollPosition position) {
    position.isScrollingNotifier.addListener(_handleScrollingStateChange);
  }

  void _handleScrollPositionDetach(ScrollPosition position) {
    position.isScrollingNotifier.removeListener(_handleScrollingStateChange);
  }

  void _handleScrollingStateChange() {
    if (!_manualScrollActive || !_scrollController.hasClients) return;

    final scrolling = _scrollController.position.isScrollingNotifier.value;
    _logger.fine(
      'TP_TRANSPORT|event=scroll_activity_changed|scrolling=$scrolling'
      '|finger_released=$_manualPointerReleased'
      '|offset_px=${_scrollController.offset.toStringAsFixed(1)}',
    );

    if (!scrolling && _manualPointerReleased) {
      _completeManualScroll();
    }
  }

  void _handleManualPointerRelease() {
    if (!_manualScrollActive || !_scrollController.hasClients) return;

    _manualPointerReleased = true;
    final scrolling = _scrollController.position.isScrollingNotifier.value;
    _logger.fine(
      'TP_TRANSPORT|event=manual_pointer_release|scrolling=$scrolling'
      '|offset_px=${_scrollController.offset.toStringAsFixed(1)}',
    );

    // An idle drag can finish immediately. A ballistic fling must continue
    // until Flutter reports that its scroll activity has become idle.
    if (!scrolling) _completeManualScroll();
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (!widget.manualScrollingEnabled) {
      return false;
    }

    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      if (!_manualScrollActive) {
        _manualScrollActive = true;
        _manualPointerReleased = false;

        _stopSmoothFollower();
        _velocityVisualWordPosition = null;
        _velocityPixelsPerWord = null;
        _velocityScaleReferenceWord = null;

        widget.onManualScrollStart?.call();
      }

      return false;
    }

    if (notification is ScrollEndNotification && _manualScrollActive) {
      _logger.fine(
        'TP_TRANSPORT|event=scroll_end_notification'
        '|finger_released=$_manualPointerReleased',
      );
    }

    return false;
  }

  void _completeManualScroll() {
    if (!_manualScrollActive) {
      return;
    }

    _manualScrollActive = false;
    _manualPointerReleased = false;
    _logger.fine('TP_TRANSPORT|event=manual_scroll_idle');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      final nearestWordIndex = _findWordNearestReadingRow();

      if (nearestWordIndex != null) {
        _logManualSelectionGeometry(nearestWordIndex, 'selected');
        widget.onManualScrollEnd?.call(nearestWordIndex);
      } else {
        _logger.warning(
          'TP_TRANSPORT|event=manual_scroll_selection_unavailable',
        );
      }
    });
    // addPostFrameCallback does not itself schedule a frame. A slow drag
    // can stop the velocity ticker and leave the app with no future frame,
    // indefinitely deferring recognition restart until another touch.
    WidgetsBinding.instance.scheduleFrame();
  }

  // ==========================================================================
  // _findWordNearestReadingRow
  // ==========================================================================
  //
  // Purpose:
  //   Finds the spoken word nearest the reading row. Visible spoken lines
  //   are preferred; if none is visible (for example, the viewport ends on a
  //   long stage direction), use the nearest spoken line outside the viewport.
  //
  //   Without this fallback an ended scroll could leave speech recognition
  //   suspended indefinitely because no selection is returned.
  //
  // ==========================================================================
  int? _findWordNearestReadingRow() {
    final viewportContext = _viewportKey.currentContext;

    if (viewportContext == null) {
      return null;
    }

    final viewportRenderObject = viewportContext.findRenderObject();

    if (viewportRenderObject is! RenderBox) {
      return null;
    }

    final readingRowPosition = Offset(
      viewportRenderObject.size.width / 2,
      viewportRenderObject.size.height * _readingRowFraction,
    );

    int? nearestWordIndex;
    int? nearestOffscreenSpokenWordIndex;

    var nearestDistanceSquared = double.infinity;
    var nearestOffscreenLineDistance = double.infinity;

    for (
      var lineIndex = 0;
      lineIndex < widget.teleprompterScriptDocument.lines.length;
      lineIndex++
    ) {
      final line = widget.teleprompterScriptDocument.lines[lineIndex];

      if (!line.isSpoken || line.words.isEmpty) {
        continue;
      }

      final lineContext = _lineKeys[lineIndex].currentContext;

      if (lineContext == null) {
        continue;
      }

      final renderObject = lineContext.findRenderObject();

      if (renderObject is! RenderParagraph) {
        continue;
      }

      final lineTopLeft = renderObject.localToGlobal(
        Offset.zero,
        ancestor: viewportRenderObject,
      );

      final lineBottom = lineTopLeft.dy + renderObject.size.height;

      if (lineBottom < 0 || lineTopLeft.dy > viewportRenderObject.size.height) {
        // The full document is laid out eagerly, so offscreen spoken
        // paragraphs can provide a fallback when no spoken text is visible.
        // For a line above the viewport its last word is nearest; for one
        // below, its first word is nearest.
        final lineDistance = lineBottom < 0
            ? -lineBottom
            : lineTopLeft.dy - viewportRenderObject.size.height;
        if (lineDistance < nearestOffscreenLineDistance) {
          nearestOffscreenLineDistance = lineDistance;
          nearestOffscreenSpokenWordIndex = lineBottom < 0
              ? line.globalWordIndex(line.words.length - 1)
              : line.globalWordIndex(0);
        }
        continue;
      }

      for (
        var localWordIndex = 0;
        localWordIndex < line.words.length;
        localWordIndex++
      ) {
        final globalWordIndex = line.globalWordIndex(localWordIndex);

        final characterRange = _wordCharacterRange(line, globalWordIndex);

        if (characterRange == null) {
          continue;
        }

        final boxes = renderObject.getBoxesForSelection(
          TextSelection(
            baseOffset: characterRange.$1,
            extentOffset: characterRange.$2,
          ),
        );

        if (boxes.isEmpty) {
          continue;
        }

        for (final box in boxes) {
          final wordRect = box.toRect();

          final wordCenter = renderObject.localToGlobal(
            wordRect.center,
            ancestor: viewportRenderObject,
          );

          final deltaX = wordCenter.dx - readingRowPosition.dx;
          final deltaY = wordCenter.dy - readingRowPosition.dy;

          final distanceSquared = deltaX * deltaX + deltaY * deltaY;

          if (distanceSquared < nearestDistanceSquared) {
            nearestDistanceSquared = distanceSquared;
            nearestWordIndex = globalWordIndex;
          }
        }
      }
    }

    return nearestWordIndex ?? nearestOffscreenSpokenWordIndex;
  }

  // Diagnostics only: record the selected spoken word's actual rendered
  // geometry before and after the transport reposition animation.
  void _logManualSelectionGeometry(int wordIndex, String phase) {
    final viewport = _viewportKey.currentContext?.findRenderObject();
    final lineIndex = _findLineForWord(wordIndex);
    if (viewport is! RenderBox ||
        lineIndex < 0 ||
        lineIndex >= _lineKeys.length) {
      _logger.fine(
        'TP_SELECTION_GEOMETRY|phase=$phase|word=$wordIndex'
        '|available=false|reason=viewport_or_line',
      );
      return;
    }

    final paragraph = _lineKeys[lineIndex].currentContext?.findRenderObject();
    final line = widget.teleprompterScriptDocument.lines[lineIndex];
    final range = _wordCharacterRange(line, wordIndex);
    if (paragraph is! RenderParagraph || range == null) {
      _logger.fine(
        'TP_SELECTION_GEOMETRY|phase=$phase|word=$wordIndex'
        '|line=$lineIndex|available=false|reason=paragraph_or_range',
      );
      return;
    }

    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: range.$1, extentOffset: range.$2),
    );
    if (boxes.isEmpty) {
      _logger.fine(
        'TP_SELECTION_GEOMETRY|phase=$phase|word=$wordIndex'
        '|line=$lineIndex|available=false|reason=no_selection_boxes',
      );
      return;
    }

    final wordRect =
        paragraph.localToGlobal(
          boxes.first.toRect().topLeft,
          ancestor: viewport,
        ) &
        boxes.first.toRect().size;
    final viewSize = viewport.size;
    final readingRow = viewSize.height * _readingRowFraction;
    final visible = wordRect.overlaps(Offset.zero & viewSize);
    final localIndex = wordIndex - line.startWordIndex;
    final word = line.words[localIndex];
    final offset = _scrollController.hasClients
        ? _scrollController.offset.toStringAsFixed(1)
        : 'unattached';
    _logger.fine(
      'TP_SELECTION_GEOMETRY|phase=$phase|word=$wordIndex'
      '|text=$word|line=$lineIndex|local_word=$localIndex'
      '|visible=$visible|x_px=${wordRect.center.dx.toStringAsFixed(1)}'
      '|y_px=${wordRect.center.dy.toStringAsFixed(1)}'
      '|reading_row_px=${readingRow.toStringAsFixed(1)}'
      '|delta_y_px=${(wordRect.center.dy - readingRow).toStringAsFixed(1)}'
      '|viewport_height_px=${viewSize.height.toStringAsFixed(1)}'
      '|offset_px=$offset',
    );
  }

  // ==========================================================================
  // _scheduleScroll
  // ==========================================================================
  //
  // Purpose:
  //   Defers word-position measurement until after Flutter has completed the
  //   current layout pass.
  //
  //   Normal speech progression uses smooth-follow behaviour. Explicit
  //   transport seeks use a short repositioning animation, while layout
  //   changes caused by display controls reposition immediately.
  //
  // ==========================================================================
  void _scheduleScroll({required _ScrollMode mode}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      _scrollToCurrentWord(mode: mode);

      // Restart velocity following after explicit layout or seek positioning.
      if (_canRunVelocity) {
        _startVelocityTicker();
      }
    });
  }

  // ==========================================================================
  // _scrollOffsetForWord
  // ==========================================================================
  //
  // Purpose:
  //   Returns the absolute, unclamped scroll offset for a spoken word using
  //   its rendered geometry. A smooth-follow coordinate includes horizontal
  //   progress through the visual line; transport positioning does not.
  //
  //   This measurement is independent of scrolling, allowing a future
  //   velocity follower to derive layout-aware pixels-per-word from adjacent
  //   word coordinates, even across wraps and non-spoken elements.
  //
  //   Returns null if geometry is unavailable. Do not clamp here: clamping
  //   would flatten measured spacing near the ends of the document.
  //
  // ==========================================================================
  // Resolve a neighbouring rendered row, not a source Markdown line.
  int adjacentSpokenRow(int wordIndex, int direction) {
    final lastWord = widget.teleprompterScriptDocument.wordCount - 1;
    if (wordIndex < 0 || wordIndex > lastWord || direction == 0) {
      return wordIndex;
    }
    final origin = _scrollOffsetForWord(wordIndex, includeLineProgress: false);
    if (origin == null) return wordIndex;
    final tolerance = widget.fontSize * widget.lineHeight / 2;
    final step = direction < 0 ? -1 : 1;
    for (var candidate = wordIndex + step;
        candidate >= 0 && candidate <= lastWord;
        candidate += step) {
      final offset = _scrollOffsetForWord(candidate, includeLineProgress: false);
      if (offset == null) break;
      if ((offset - origin).abs() > tolerance) {
        // Anchor to the first spoken word on the target visual row.
        var first = candidate;
        while (first > 0) {
          final previous = _scrollOffsetForWord(first - 1, includeLineProgress: false);
          if (previous == null || (previous - offset).abs() > tolerance) break;
          first--;
        }
        return first;
      }
    }
    return direction < 0 ? 0 : lastWord;
  }

  double? _scrollOffsetForWord(
    int wordIndex, {
    required bool includeLineProgress,
  }) {
    if (!_scrollController.hasClients) {
      return null;
    }

    final lineIndex = _findLineForWord(wordIndex);

    if (lineIndex < 0 || lineIndex >= _lineKeys.length) {
      return null;
    }

    final line = widget.teleprompterScriptDocument.lines[lineIndex];

    if (!line.isSpoken) {
      return null;
    }

    final lineContext = _lineKeys[lineIndex].currentContext;

    if (lineContext == null) {
      return null;
    }

    final renderObject = lineContext.findRenderObject();

    if (renderObject is! RenderParagraph) {
      return null;
    }

    final viewportContext = _viewportKey.currentContext;

    if (viewportContext == null) {
      return null;
    }

    final viewportRenderObject = viewportContext.findRenderObject();

    if (viewportRenderObject is! RenderBox) {
      return null;
    }

    final characterRange = _wordCharacterRange(line, wordIndex);

    if (characterRange == null) {
      return null;
    }

    final boxes = renderObject.getBoxesForSelection(
      TextSelection(
        baseOffset: characterRange.$1,
        extentOffset: characterRange.$2,
      ),
    );

    if (boxes.isEmpty) {
      return null;
    }

    final wordRect = boxes.first.toRect();

    final wordTop = renderObject.localToGlobal(
      Offset(wordRect.left, wordRect.top),
      ancestor: viewportRenderObject,
    );

    final wordCenterY = wordTop.dy + wordRect.height / 2;

    final desiredY = viewportRenderObject.size.height * _readingRowFraction;

    var targetOffset = _scrollController.offset + wordCenterY - desiredY;

    if (includeLineProgress && renderObject.size.width > 0) {
      final wordCenterX = wordRect.left + wordRect.width / 2;

      var lineProgress = (wordCenterX / renderObject.size.width).clamp(
        0.0,
        1.0,
      );

      if (Directionality.of(context) == TextDirection.rtl) {
        lineProgress = 1.0 - lineProgress;
      }

      final visualLineHeight = widget.fontSize * widget.lineHeight;

      targetOffset += (lineProgress - 0.5) * visualLineHeight;
    }

    return targetOffset;
  }

  // ==========================================================================
  // _scrollToCurrentWord
  // ==========================================================================
  //
  // Purpose:
  //   Calculates the visual target corresponding to the current spoken word.
  //
  //   During normal speech following, horizontal progress through the current
  //   wrapped line is converted into a small vertical progression. This means
  //   the scroll target advances on every matched word rather than only when
  //   the text wraps onto a new visual line.
  //
  //   The highlighted word therefore moves through a narrow reading band while
  //   the script itself travels smoothly upwards.
  //
  // ==========================================================================
  void _scrollToCurrentWord({required _ScrollMode mode}) {
    final targetOffset = _velocityCentreOffsetForWord(widget.currentWordIndex);

    if (targetOffset == null) {
      return;
    }

    final clampedOffset = targetOffset.clamp(
      _scrollController.position.minScrollExtent,
      _scrollController.position.maxScrollExtent,
    );

    _logger.fine(
      'TP_SCROLL'
      '|event=target'
      '|mode=${mode.name}'
      '|word=${widget.currentWordIndex}'
      '|elapsed_ms=${_scrollDiagnosticsClock.elapsedMilliseconds}'
      '|current_px=${_scrollController.offset.toStringAsFixed(1)}'
      '|target_px=${clampedOffset.toStringAsFixed(1)}'
      '|distance_px=${(clampedOffset - _scrollController.offset).toStringAsFixed(1)}',
    );

    switch (mode) {
      case _ScrollMode.quickReposition:
        _stopSmoothFollower();

        final reposition = _scrollController.animateTo(
          clampedOffset.toDouble(),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
        // Log the actual geometry when Flutter finishes the transport motion.
        // The animation may be interrupted by a subsequent user gesture.
        reposition.then((_) {
          if (mounted && _scrollController.hasClients) {
            _logManualSelectionGeometry(widget.currentWordIndex, 'after_seek');
          }
        });

      case _ScrollMode.immediate:
        _stopSmoothFollower();

        _scrollController.jumpTo(clampedOffset.toDouble());
    }
  }

  // ==========================================================================
  // Velocity-controlled speech following
  // ==========================================================================
  //
  // The controller is owned by the session. This widget owns only visual word
  // progress, rendered geometry and frame-by-frame physical movement.
  //
  void _startVelocityTicker() {
    if (!_scrollTicker.isActive) {
      _previousTickElapsed = Duration.zero;
      _scrollTicker.start();
    }
  }

  // Use only neighbouring words within the same spoken document line to
  // calibrate normal physical scrolling speed. In particular, the distance
  // across a heading or stage direction must never increase this scale.
  double _measureNormalPixelsPerWord(int aroundWord) {
    final first = (aroundWord - 12)
        .clamp(0, widget.teleprompterScriptDocument.wordCount - 1)
        .toInt();
    final last = (aroundWord + 24)
        .clamp(0, widget.teleprompterScriptDocument.wordCount - 1)
        .toInt();
    var totalDistance = 0.0;
    var intervals = 0;

    for (var index = first; index < last; index++) {
      if (_findLineForWord(index) != _findLineForWord(index + 1)) {
        continue;
      }
      final before = _scrollOffsetForWord(index, includeLineProgress: true);
      final after = _scrollOffsetForWord(index + 1, includeLineProgress: true);
      if (before == null || after == null) {
        continue;
      }
      final distance = after - before;
      if (distance > 0) {
        totalDistance += distance;
        intervals++;
      }
    }

    // Short passages can lack two spoken words in one line.
    return intervals > 0
        ? totalDistance / intervals
        : widget.fontSize * widget.lineHeight / 10.0;
  }

  // Derive the visual word coordinate from *actual physical movement*, not
  // the other way around. During non-spoken material, this value progresses
  // slowly between the two surrounding spoken words as pixels move at the
  // ordinary reading rate.
  double _visualWordAtScrollOffset(double scrollOffset) {
    var index = _velocityVisualWordPosition!
        .floor()
        .clamp(0, widget.teleprompterScriptDocument.wordCount - 1)
        .toInt();
    final initialOffset = _velocityVisualOffsetForWord(index);
    if (initialOffset == null) {
      return _velocityVisualWordPosition!;
    }
    var current = initialOffset;

    while (index > 0 && scrollOffset < current) {
      index--;
      final previousOffset = _velocityVisualOffsetForWord(index);
      if (previousOffset == null) {
        return _velocityVisualWordPosition!;
      }
      current = previousOffset;
    }

    while (index < widget.teleprompterScriptDocument.wordCount - 1) {
      final next = _velocityVisualOffsetForWord(index + 1);
      if (next == null || next > scrollOffset) {
        if (next == null || next <= current) return index.toDouble();
        final fraction = ((scrollOffset - current) / (next - current)).clamp(
          0.0,
          1.0,
        );
        return index + fraction.toDouble();
      }
      index++;
      current = next;
    }
    return index.toDouble();
  }

  // Only an explicit stage direction or Markdown heading can authorise
  // scrolling in silence. Ordinary paragraph breaks cannot.
  int? _nextSpokenWordAfterNonSpokenContentBlock(int confirmedWordIndex) {
    final currentLineIndex = _findLineForWord(confirmedWordIndex);
    if (currentLineIndex < 0) {
      return null;
    }
    final line = widget.teleprompterScriptDocument.lines[currentLineIndex];
    // Permit the last one or two words of a spoken line to be missed by
    // ASR before a VAD-confirmed pause. Never use this tolerance in prose.
    // Only the final three words of a line qualify.
    final lastWordIndex = line.startWordIndex + line.words.length - 1;
    if (lastWordIndex - confirmedWordIndex > 2) {
      return null;
    }

    var nextLineIndex = currentLineIndex + 1;
    if (nextLineIndex >= widget.teleprompterScriptDocument.lines.length ||
        widget.teleprompterScriptDocument.lines[nextLineIndex].isSpoken) {
      return null;
    }
    var containsTransitionContent = false;
    while (nextLineIndex < widget.teleprompterScriptDocument.lines.length &&
        !widget.teleprompterScriptDocument.lines[nextLineIndex].isSpoken) {
      final nextLine = widget.teleprompterScriptDocument.lines[nextLineIndex];
      if (nextLine.isStageDirection || nextLine.isHeading) {
        containsTransitionContent = true;
      }
      nextLineIndex++;
    }
    if (!containsTransitionContent ||
        nextLineIndex >= widget.teleprompterScriptDocument.lines.length ||
        widget.teleprompterScriptDocument.lines[nextLineIndex].words.isEmpty) {
      return null;
    }
    return widget
        .teleprompterScriptDocument
        .lines[nextLineIndex]
        .startWordIndex;
  }

  // Speech following targets the reading row (30% down the viewport).
  double? _velocityCentreOffsetForWord(int wordIndex) {
    final offset = _scrollOffsetForWord(wordIndex, includeLineProgress: false);
    return offset;
  }

  // Fractional progress logging uses the same reading-row reference as the
  // spoken-row controller, retaining the narrow intra-line smoothing.
  double? _velocityVisualOffsetForWord(int wordIndex) {
    final offset = _scrollOffsetForWord(wordIndex, includeLineProgress: true);
    return offset;
  }

  void _handleVelocityTick(Duration elapsed) {
    if (!_canRunVelocity || !_scrollController.hasClients) {
      _stopSmoothFollower();
      return;
    }

    final controller = widget.velocityController!;
    final confirmedIndex = controller.confirmedWordIndex;
    final elapsedMs = widget.velocityElapsedMilliseconds!();
    final baseWpm = widget.velocityBaseWordsPerMinute!();

    if (confirmedIndex != null && _velocityVisualWordPosition == null) {
      // Initial layout has already placed the opening word at the reading row. The
      // first ASR confirmation must not teleport the visible text to a
      // different row; it establishes feedback without moving the display.
      // The inverse geometry lookup uses the previous visual word as its
      // search seed. Initialise that seed before asking for the coordinate.
      _velocityVisualWordPosition = widget.currentWordIndex
          .clamp(0, widget.teleprompterScriptDocument.wordCount - 1)
          .toDouble();
      _velocityVisualWordPosition = _visualWordAtScrollOffset(
        _scrollController.offset,
      );
      _velocityPixelsPerWord = null;
      _velocityScaleReferenceWord = null;
      _logger.fine(
        'TP_VELOCITY|event=anchor|word=$confirmedIndex'
        '|elapsed_ms=$elapsedMs'
        '|offset_px=${_scrollController.offset.toStringAsFixed(1)}'
        '|mode=retain_visual_position',
      );
    }

    final previousElapsed = _previousTickElapsed;
    _previousTickElapsed = elapsed;
    final dt =
        (elapsed - previousElapsed).inMicroseconds /
        Duration.microsecondsPerSecond;

    final currentVisualWord = _velocityVisualWordPosition?.floor();
    if (currentVisualWord != null &&
        (_velocityPixelsPerWord == null ||
            _velocityScaleReferenceWord == null ||
            (currentVisualWord - _velocityScaleReferenceWord!).abs() >= 20)) {
      _velocityPixelsPerWord = _measureNormalPixelsPerWord(currentVisualWord);
      _velocityScaleReferenceWord = currentVisualWord;
    }

    // The difference between the desired and current scroll offsets is the
    // confirmed word's vertical displacement from the 30% reading row.
    // Unlike an index error, this accounts for actual wrapping and layout.
    final confirmedTarget = confirmedIndex == null
        ? null
        : _velocityCentreOffsetForWord(confirmedIndex);
    final errorPixels = confirmedTarget == null
        ? null
        : confirmedTarget - _scrollController.offset;
    final output = controller.update(
      elapsedMs: elapsedMs,
      baseWordsPerMinute: baseWpm,
      displayErrorPixels: errorPixels,
      normalPixelsPerWord: _velocityPixelsPerWord,
    );

    if (dt <= 0 ||
        _velocityVisualWordPosition == null ||
        _velocityPixelsPerWord == null) {
      return;
    }

    // Integrate in physical space, including through any non-spoken lines.
    // When VAD reports sustained silence *at a confirmed passage boundary*,
    // prepare the next passage at a normal, smoothly accelerated scroll rate.
    // The exact target comes from rendered geometry; it includes blank lines.
    // There is no automatic movement in silence anywhere else.
    final currentOffset = _scrollController.offset;
    double desiredAdvancePixels =
        output.wordsPerSecond * _velocityPixelsPerWord! * dt;
    double? stageTargetOffset;

    final inSustainedSilence =
        output.state == TeleprompterVelocityState.sustainedSilence;
    if (!inSustainedSilence) {
      _stageAdvanceTargetWordIndex = null;
    }
    final nextSpokenWord = inSustainedSilence && confirmedIndex != null
        ? _stageAdvanceTargetWordIndex ??
              _nextSpokenWordAfterNonSpokenContentBlock(confirmedIndex)
        : null;
    if (nextSpokenWord != null) {
      stageTargetOffset = _velocityCentreOffsetForWord(nextSpokenWord);
      if (stageTargetOffset != null && stageTargetOffset > currentOffset) {
        if (_stageAdvanceTargetWordIndex != nextSpokenWord) {
          _stageAdvanceTargetWordIndex = nextSpokenWord;
          _stageAdvanceWordsPerSecond = 0;
        }
        final baseWordsPerSecond = baseWpm / 60.0;
        _stageAdvanceWordsPerSecond = (_stageAdvanceWordsPerSecond + 3.0 * dt)
            .clamp(0.0, baseWordsPerSecond)
            .toDouble();
        desiredAdvancePixels =
            _stageAdvanceWordsPerSecond * _velocityPixelsPerWord! * dt;
      } else {
        desiredAdvancePixels = 0;
        _stageAdvanceWordsPerSecond = 0;
      }
    } else {
      _stageAdvanceTargetWordIndex = null;
      _stageAdvanceWordsPerSecond = 0;
    }

    // Do not let automatic speculative scrolling carry the last confirmed
    // spoken word above 10% of the viewport. This also covers recognitionStale
    // when VAD incorrectly reports speech during a real-world pause.
    //
    // Explicit stage-direction advance is exempt: its measured destination
    // is the next spoken passage, and the preceding word is meant to leave
    // the display while that non-spoken block is traversed.
    final viewportHeight = _viewportKey.currentContext?.size?.height;
    final confirmedTopLimit =
        stageTargetOffset == null &&
            confirmedTarget != null &&
            viewportHeight != null
        ? confirmedTarget +
              (_readingRowFraction - _minimumVisibleConfirmedWordFraction) *
                  viewportHeight
        : null;
    final maxOffset = stageTargetOffset ?? confirmedTopLimit;
    final upperLimit = maxOffset == null
        ? _scrollController.position.maxScrollExtent
        : maxOffset.clamp(
            _scrollController.position.minScrollExtent,
            _scrollController.position.maxScrollExtent,
          );

    // The guard must never jump backwards if a manual position or a late
    // confirmation already places the confirmed word above the limit.
    final clamped = (currentOffset + desiredAdvancePixels)
        .clamp(
          _scrollController.position.minScrollExtent,
          upperLimit < currentOffset ? currentOffset : upperLimit,
        )
        .toDouble();

    if (clamped != currentOffset) {
      _scrollController.jumpTo(clamped);
      _velocityVisualWordPosition = _visualWordAtScrollOffset(clamped);
    }

    if (elapsedMs - _lastVelocitySampleMs >= 250) {
      _lastVelocitySampleMs = elapsedMs;
      _logger.fine(
        'TP_VELOCITY'
        '|event=sample'
        '|state=${output.state.name}'
        '|elapsed_ms=$elapsedMs'
        '|confirmed=${confirmedIndex ?? -1}'
        '|match_age_ms=${output.matchAgeMs ?? -1}'
        '|visual_word=${_velocityVisualWordPosition!.toStringAsFixed(2)}'
        '|centre_error_px=${errorPixels?.toStringAsFixed(1) ?? "na"}'
        '|correction_words=${output.appliedErrorWords.toStringAsFixed(2)}'
        '|target_wps=${output.targetWordsPerSecond.toStringAsFixed(2)}'
        '|current_wps=${output.wordsPerSecond.toStringAsFixed(2)}'
        '|normal_px_per_word=${_velocityPixelsPerWord!.toStringAsFixed(2)}'
        '|current_px_per_s=${((clamped - currentOffset) / dt).toStringAsFixed(1)}'
        '|top_guard=${confirmedTopLimit != null && desiredAdvancePixels > 0 && clamped < currentOffset + desiredAdvancePixels}'
        '|stage_advance=${stageTargetOffset != null}'
        '|stage_target_px=${stageTargetOffset?.toStringAsFixed(1) ?? "na"}'
        '|offset_px=${clamped.toStringAsFixed(1)}',
      );
    }
  }

  // ==========================================================================
  // _stopSmoothFollower
  // ==========================================================================
  //
  // Purpose:
  //   Stops continuous following and clears its pending target.
  //
  // ==========================================================================
  void _stopSmoothFollower() {
    if (_scrollTicker.isActive) {
      _scrollTicker.stop();
    }

    _previousTickElapsed = Duration.zero;
    _stageAdvanceTargetWordIndex = null;
    _stageAdvanceWordsPerSecond = 0;
  }

  // ==========================================================================
  // _findLineForWord
  // ==========================================================================
  //
  // Purpose:
  //   Finds the document line containing a global spoken-word index.
  //
  //   Non-spoken lines contain no words and are therefore skipped.
  //
  // ==========================================================================
  int _findLineForWord(int wordIndex) {
    if (wordIndex < 0) {
      return -1;
    }

    for (
      var lineIndex = 0;
      lineIndex < widget.teleprompterScriptDocument.lines.length;
      lineIndex++
    ) {
      final line = widget.teleprompterScriptDocument.lines[lineIndex];

      if (!line.isSpoken || line.words.isEmpty) {
        continue;
      }

      final firstWord = line.startWordIndex;

      final lastWordExclusive = firstWord + line.words.length;

      if (wordIndex >= firstWord && wordIndex < lastWordExclusive) {
        return lineIndex;
      }
    }

    return -1;
  }

  // ==========================================================================
  // _wordCharacterRange
  // ==========================================================================
  //
  // Purpose:
  //   Converts a global spoken-word index into character offsets within the
  //   rendered RichText for its ScriptLine.
  //
  //   Spoken words are rendered with one space between consecutive words, so
  //   the same rule is used when calculating character positions.
  //
  // ==========================================================================
  (int, int)? _wordCharacterRange(ScriptLine line, int globalWordIndex) {
    final localWordIndex = globalWordIndex - line.startWordIndex;

    if (localWordIndex < 0 || localWordIndex >= line.words.length) {
      return null;
    }

    var start = 0;

    for (var i = 0; i < localWordIndex; i++) {
      start += line.words[i].length + 1;
    }

    final end = start + line.words[localWordIndex].length;

    return (start, end);
  }

  // ==========================================================================
  // _buildSpokenLine
  // ==========================================================================
  //
  // Purpose:
  //   Builds one spoken script line.
  //
  //   Each word is represented by its own TextSpan so the current spoken word
  //   can be highlighted without altering the underlying document.
  //
  // ==========================================================================
  Widget _buildSpokenLine(ScriptLine line, int lineIndex) {
    final normalStyle = TextStyle(
      color: widget.textColor,
      fontSize: widget.fontSize,
      height: widget.lineHeight,
    );

    final currentWordStyle = normalStyle.copyWith(
      decoration: TextDecoration.underline,
      decorationColor: widget.currentWordIndicatorColor,
      decorationThickness: 1.5,
    );

    final spans = <InlineSpan>[];

    for (var wordIndex = 0; wordIndex < line.words.length; wordIndex++) {
      final globalWordIndex = line.globalWordIndex(wordIndex);

      final isCurrentWord = globalWordIndex == widget.currentWordIndex;

      final isLastWord = wordIndex == line.words.length - 1;

      spans.add(
        TextSpan(
          text:
              '${line.words[wordIndex]}'
              '${isLastWord ? '' : ' '}',
          style: widget.showCurrentWordIndicator && isCurrentWord
              ? currentWordStyle
              : normalStyle,
        ),
      );
    }

    return Align(
      alignment: Alignment.center,
      child: FractionallySizedBox(
        widthFactor: widget.textWidthFraction,
        child: RichText(
          key: _lineKeys[lineIndex],
          text: TextSpan(children: spans),
        ),
      ),
    );
  }

  // ==========================================================================
  // _buildStageDirection
  // ==========================================================================
  //
  // Purpose:
  //   Builds visible presentation-only stage-direction text.
  //
  //   Stage directions use a smaller italic style and muted colour so they are
  //   immediately distinguishable from words that should be spoken.
  //
  // ==========================================================================
  Widget _buildStageDirection(ScriptLine line, int lineIndex) {
    return Padding(
      key: _lineKeys[lineIndex],
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Align(
        alignment: Alignment.center,
        child: Text(
          line.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: widget.nonSpokenTextColor,
            fontSize: widget.fontSize * _nonSpokenFontScale,
            height: widget.lineHeight,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // _buildHeading
  // ==========================================================================
  //
  // Purpose:
  //   Builds visible non-spoken Markdown heading text.
  //
  //   Headings use smaller, bold, left-aligned text to distinguish section
  //   titles from spoken prose and italic stage directions.
  //
  //   Headings do not participate in speech matching or current-word
  //   highlighting.
  //
  // ==========================================================================
  Widget _buildHeading(ScriptLine line, int lineIndex) {
    return Padding(
      key: _lineKeys[lineIndex],
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
      child: Text(
        line.text,
        textAlign: TextAlign.left,
        style: TextStyle(
          color: widget.nonSpokenTextColor,
          fontSize: widget.fontSize * _nonSpokenFontScale,
          height: widget.lineHeight,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ==========================================================================
  // _buildSpacer
  // ==========================================================================
  //
  // Purpose:
  //   Preserves an intentional blank line in the parsed document.
  //
  // ==========================================================================
  Widget _buildSpacer(int lineIndex) {
    return SizedBox(
      key: _lineKeys[lineIndex],
      height: widget.fontSize * widget.lineHeight * 0.55,
    );
  }

  // ==========================================================================
  // _buildLine
  // ==========================================================================
  //
  // Purpose:
  //   Selects the appropriate presentation for one semantic ScriptLine.
  //
  // ==========================================================================
  Widget _buildLine(ScriptLine line, int lineIndex) {
    switch (line.type) {
      case ScriptLineType.spoken:
        return _buildSpokenLine(line, lineIndex);

      case ScriptLineType.stageDirection:
        return _buildStageDirection(line, lineIndex);

      case ScriptLineType.heading:
        return _buildHeading(line, lineIndex);

      case ScriptLineType.spacer:
        return _buildSpacer(lineIndex);
    }
  }

  // ============================================================================
  // build
  // ============================================================================
  //
  // Purpose:
  //   Builds the scrollable teleprompter surface.
  //
  //   The entire script is laid out eagerly so every spoken word can be
  //   measured when transport controls seek to an arbitrary position.
  //
  //   User-driven vertical scrolling can be enabled by the session while the
  //   teleprompter is running. Manual scrolling is treated as transport: when
  //   scrolling settles, the word nearest the reading row becomes
  //   the new logical speech-following position.
  //
  //   The teleprompter surface itself remains full-width. The text-width
  //   preference is applied only to spoken lines, while headings and stage
  //   directions retain the full available width.
  //
  //   Horizontal mirroring applies only to this teleprompter surface; controls
  //   remain normally oriented.
  //
  // ============================================================================
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // PiP mode notifications can precede the actual Android resize.
        // Re-anchor against the laid-out viewport whenever its size changes,
        // including subsequent PiP resizing and return to full screen.
        final viewportSize = constraints.biggest;
        if (viewportSize.isFinite &&
            !viewportSize.isEmpty &&
            viewportSize != _lastViewportSize) {
          final previousSize = _lastViewportSize;
          _lastViewportSize = viewportSize;
          if (!previousSize.isEmpty) {
            _velocityVisualWordPosition = null;
            _velocityPixelsPerWord = null;
            _velocityScaleReferenceWord = null;
            _logger.fine(
              'TP_SCROLL|event=viewport_resized'
              '|width=${viewportSize.width.toStringAsFixed(1)}'
              '|height=${viewportSize.height.toStringAsFixed(1)}',
            );
            _scheduleScroll(mode: _ScrollMode.immediate);
          }
        }
        // Preserve top padding at startup, and enough room at the end for
        // the final spoken word to reach the 30% reading row.
        final topPadding = constraints.maxHeight * 0.40;
        final bottomPadding = constraints.maxHeight * (1 - _readingRowFraction);

        final teleprompterSurface = SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: Listener(
            onPointerUp: (_) => _handleManualPointerRelease(),
            onPointerCancel: (_) => _handleManualPointerRelease(),
            child: NotificationListener<ScrollNotification>(
              onNotification: _handleScrollNotification,
              child: SingleChildScrollView(
                key: _viewportKey,
                controller: _scrollController,
                physics: widget.manualScrollingEnabled
                    ? const ClampingScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.only(
                  top: topPadding,
                  bottom: bottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List<Widget>.generate(
                    widget.teleprompterScriptDocument.lines.length,
                    (lineIndex) {
                      final line =
                          widget.teleprompterScriptDocument.lines[lineIndex];

                      return _buildLine(line, lineIndex);
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        return Center(
          child: Transform.flip(
            flipX: widget.mirrorText,
            child: teleprompterSurface,
          ),
        );
      },
    );
  }
}
