import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:logging/logging.dart';

import '../logging/logging_config.dart';

import '../models/script_line.dart';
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
  final List<ScriptLine> lines;

  final int currentWordIndex;

  final int positionRequestId;

  final TeleprompterFollowMode followMode;

  final bool velocityFollowingActive;

  final TeleprompterVelocityController? velocityController;

  final int Function()? velocityElapsedMilliseconds;

  final double Function()? velocityBaseWordsPerMinute;

  final int spokenWordCount;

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

  final double readingPosition;

  const TeleprompterView({
    super.key,
    required this.lines,
    required this.currentWordIndex,
    this.positionRequestId = 0,
    this.followMode = TeleprompterFollowMode.positionDriven,
    this.velocityFollowingActive = false,
    this.velocityController,
    this.velocityElapsedMilliseconds,
    this.velocityBaseWordsPerMinute,
    this.spokenWordCount = 0,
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
    this.readingPosition = 0.30,
  });

  @override
  State<TeleprompterView> createState() => _TeleprompterViewState();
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
enum _ScrollMode { smoothFollow, quickReposition, immediate }

// ============================================================================
// _TeleprompterViewState
// ============================================================================
//
// Purpose:
//   Maintains scrolling state and rendered-line keys needed to locate the
//   currently spoken word on screen.
//
// ============================================================================
class _TeleprompterViewState extends State<TeleprompterView>
    with SingleTickerProviderStateMixin {
  static final Logger _logger = LoggingConfig.createLogger('TeleprompterView');
  final Stopwatch _scrollDiagnosticsClock = Stopwatch()..start();
  int _lastScrollSampleMs = -250;

  final ScrollController _scrollController = ScrollController();

  final GlobalKey _viewportKey = GlobalKey();

  late List<GlobalKey> _lineKeys;

  late final Ticker _scrollTicker;

  double? _targetScrollOffset;

  Duration _previousTickElapsed = Duration.zero;

  bool _manualScrollActive = false;

  // Visual progress is independent of ScriptMatcher.currentWordIndex.
  double? _velocityVisualWordPosition;
  double? _velocityPixelsPerWord;
  int? _velocityScaleReferenceWord;
  int _lastVelocitySampleMs = -250;
  double _stageAdvanceWordsPerSecond = 0;
  int? _stageAdvanceAfterWord;

  static const double _smoothFollowRate = 4.5;

  // Shared scale for all visible, non-spoken text. May become a display setting.
  static const double _nonSpokenFontScale = 0.65;

  static const double _settledDistance = 0.25;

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

    _scrollTicker = createTicker(_handleScrollTick);

    _createLineKeys();

    _scheduleScroll(mode: _ScrollMode.immediate);
  }

  bool get _velocityMode =>
      widget.followMode == TeleprompterFollowMode.velocityDriven;

  bool get _canRunVelocity =>
      _velocityMode &&
      widget.velocityFollowingActive &&
      !widget.manualRepositioning &&
      widget.velocityController != null &&
      widget.velocityElapsedMilliseconds != null &&
      widget.velocityBaseWordsPerMinute != null &&
      widget.spokenWordCount > 0;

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

    if (oldWidget.lines != widget.lines ||
        oldWidget.lines.length != widget.lines.length) {
      _createLineKeys();
    }

    final transportPositionChanged =
        oldWidget.positionRequestId != widget.positionRequestId;

    final layoutChanged =
        oldWidget.fontSize != widget.fontSize ||
        oldWidget.textWidthFraction != widget.textWidthFraction ||
        oldWidget.lines != widget.lines;

    final currentWordChanged =
        oldWidget.currentWordIndex != widget.currentWordIndex;

    final modeChanged = oldWidget.followMode != widget.followMode;
    final wasVelocityRunning =
        oldWidget.followMode == TeleprompterFollowMode.velocityDriven &&
        oldWidget.velocityFollowingActive &&
        !oldWidget.manualRepositioning;

    if (modeChanged || (wasVelocityRunning && !_canRunVelocity)) {
      _stopSmoothFollower();
      _velocityVisualWordPosition = null;
      _velocityPixelsPerWord = null;
      _velocityScaleReferenceWord = null;
    }

    if (_velocityMode) {
      if (transportPositionChanged || layoutChanged) {
        // Explicit transport/layout changes may reposition while stopped.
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
    } else {
      if (modeChanged) {
        // Re-enter the position follower at its confirmed word when
        // switching away from a speculative visual position.
        _scheduleScroll(mode: _ScrollMode.immediate);
      } else if (transportPositionChanged) {
        _scheduleScroll(mode: _ScrollMode.quickReposition);
      } else if (layoutChanged) {
        _scheduleScroll(mode: _ScrollMode.immediate);
      } else if (currentWordChanged && !widget.manualRepositioning) {
        _scheduleScroll(mode: _ScrollMode.smoothFollow);
      }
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
      widget.lines.length,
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
  //   nearest the centre of the viewport is reported to the session.
  //
  // ==========================================================================
  bool _handleScrollNotification(ScrollNotification notification) {
    if (!widget.manualScrollingEnabled) {
      return false;
    }

    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      if (!_manualScrollActive) {
        _manualScrollActive = true;

        _stopSmoothFollower();
        _velocityVisualWordPosition = null;
        _velocityPixelsPerWord = null;
        _velocityScaleReferenceWord = null;

        widget.onManualScrollStart?.call();
      }

      return false;
    }

    if (notification is ScrollEndNotification && _manualScrollActive) {
      _manualScrollActive = false;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }

        final nearestWordIndex = _findWordNearestViewportCenter();

        if (nearestWordIndex != null) {
          widget.onManualScrollEnd?.call(nearestWordIndex);
        }
      });
    }

    return false;
  }

  // ==========================================================================
  // _findWordNearestViewportCenter
  // ==========================================================================
  //
  // Purpose:
  //   Finds the visible spoken word whose rendered centre is nearest the centre
  //   of the teleprompter viewport.
  //
  //   Only visible spoken lines are inspected. Headings, stage directions and
  //   spacers contain no matchable words and are deliberately ignored.
  //
  // ==========================================================================
  int? _findWordNearestViewportCenter() {
    final viewportContext = _viewportKey.currentContext;

    if (viewportContext == null) {
      return null;
    }

    final viewportRenderObject = viewportContext.findRenderObject();

    if (viewportRenderObject is! RenderBox) {
      return null;
    }

    final viewportCenter = Offset(
      viewportRenderObject.size.width / 2,
      viewportRenderObject.size.height / 2,
    );

    int? nearestWordIndex;

    var nearestDistanceSquared = double.infinity;

    for (var lineIndex = 0; lineIndex < widget.lines.length; lineIndex++) {
      final line = widget.lines[lineIndex];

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

          final deltaX = wordCenter.dx - viewportCenter.dx;
          final deltaY = wordCenter.dy - viewportCenter.dy;

          final distanceSquared = deltaX * deltaX + deltaY * deltaY;

          if (distanceSquared < nearestDistanceSquared) {
            nearestDistanceSquared = distanceSquared;
            nearestWordIndex = globalWordIndex;
          }
        }
      }
    }

    return nearestWordIndex;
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

      // Explicit positioning stops the shared ticker. Start experimental
      // velocity following only after the initial/layout/seek positioning,
      // rather than starting a ticker which that callback immediately stops.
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

    final line = widget.lines[lineIndex];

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

    final desiredY = viewportRenderObject.size.height * widget.readingPosition;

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
    // Before recognition starts, use the same camera-centred coordinate
    // as the velocity follower. The legacy follower retains its own band.
    final targetOffset = _velocityMode
        ? _velocityCentreOffsetForWord(widget.currentWordIndex)
        : _scrollOffsetForWord(
            widget.currentWordIndex,
            includeLineProgress: mode == _ScrollMode.smoothFollow,
          );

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
      case _ScrollMode.smoothFollow:
        _setSmoothScrollTarget(clampedOffset.toDouble());

      case _ScrollMode.quickReposition:
        _stopSmoothFollower();

        _scrollController.animateTo(
          clampedOffset.toDouble(),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );

      case _ScrollMode.immediate:
        _stopSmoothFollower();

        _scrollController.jumpTo(clampedOffset.toDouble());
    }
  }

  // ==========================================================================
  // _setSmoothScrollTarget
  // ==========================================================================
  //
  // Purpose:
  //   Updates the continuous follower's destination without starting a new
  //   discrete animation for every matched word.
  //
  // ==========================================================================
  void _setSmoothScrollTarget(double targetScrollOffset) {
    _targetScrollOffset = targetScrollOffset;

    if (!_scrollTicker.isActive) {
      _previousTickElapsed = Duration.zero;

      _scrollTicker.start();
    }
  }

  // ==========================================================================
  // _handleScrollTick
  // ==========================================================================
  //
  // Purpose:
  //   Moves the visual scroll offset a small distance towards the latest target
  //   on every display frame.
  //
  //   New recognition results can replace the target while the follower is
  //   already moving, producing one continuous motion rather than a sequence
  //   of start/stop animations.
  //
  // ==========================================================================
  void _handleScrollTick(Duration elapsed) {
    if (_velocityMode) {
      _handleVelocityTick(elapsed);
      return;
    }

    if (!_scrollController.hasClients || _targetScrollOffset == null) {
      _stopSmoothFollower();

      return;
    }

    final targetScrollOffset = _targetScrollOffset!;

    final currentScrollOffset = _scrollController.offset;

    final distance = targetScrollOffset - currentScrollOffset;

    if (distance.abs() <= _settledDistance) {
      _logger.fine(
        'TP_SCROLL'
        '|event=settled'
        '|elapsed_ms=${_scrollDiagnosticsClock.elapsedMilliseconds}'
        '|offset_px=${targetScrollOffset.toStringAsFixed(1)}',
      );
      _scrollController.jumpTo(targetScrollOffset);

      _stopSmoothFollower();

      return;
    }

    final elapsedDelta = elapsed - _previousTickElapsed;

    _previousTickElapsed = elapsed;

    final deltaSeconds =
        elapsedDelta.inMicroseconds / Duration.microsecondsPerSecond;

    if (deltaSeconds <= 0) {
      return;
    }

    final followFraction = (deltaSeconds * _smoothFollowRate).clamp(0.0, 1.0);

    final nextScrollOffset = currentScrollOffset + distance * followFraction;

    final clampedOffset = nextScrollOffset.clamp(
      _scrollController.position.minScrollExtent,
      _scrollController.position.maxScrollExtent,
    );

    _scrollController.jumpTo(clampedOffset.toDouble());

    final elapsedMs = _scrollDiagnosticsClock.elapsedMilliseconds;
    if (elapsedMs - _lastScrollSampleMs >= 250) {
      _lastScrollSampleMs = elapsedMs;
      _logger.fine(
        'TP_SCROLL'
        '|event=sample'
        '|elapsed_ms=$elapsedMs'
        '|offset_px=${clampedOffset.toStringAsFixed(1)}'
        '|target_px=${targetScrollOffset.toStringAsFixed(1)}'
        '|remaining_px=${(targetScrollOffset - clampedOffset).toStringAsFixed(1)}',
      );
    }
  }

  // ==========================================================================
  // Experimental velocity following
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
    final first = (aroundWord - 12).clamp(0, widget.spokenWordCount - 1).toInt();
    final last = (aroundWord + 24).clamp(0, widget.spokenWordCount - 1).toInt();
    var totalDistance = 0.0;
    var intervals = 0;

    for (var index = first; index < last; index++) {
      if (_findLineForWord(index) != _findLineForWord(index + 1)) {
        continue;
      }
      final before = _scrollOffsetForWord(
        index,
        includeLineProgress: true,
      );
      final after = _scrollOffsetForWord(
        index + 1,
        includeLineProgress: true,
      );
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
    var index = _velocityVisualWordPosition!.floor().clamp(
      0,
      widget.spokenWordCount - 1,
    ).toInt();
    final initialOffset = _velocityVisualOffsetForWord(
      index,
    );
    if (initialOffset == null) {
      return _velocityVisualWordPosition!;
    }
    var current = initialOffset;

    while (index > 0 && scrollOffset < current) {
      index--;
      final previousOffset = _velocityVisualOffsetForWord(
        index,
        );
      if (previousOffset == null) {
        return _velocityVisualWordPosition!;
      }
      current = previousOffset;
    }

    while (index < widget.spokenWordCount - 1) {
      final next = _velocityVisualOffsetForWord(
        index + 1,
        );
      if (next == null || next > scrollOffset) {
        if (next == null || next <= current) return index.toDouble();
        final fraction = ((scrollOffset - current) / (next - current))
            .clamp(0.0, 1.0);
        return index + fraction.toDouble();
      }
      index++;
      current = next;
    }
    return index.toDouble();
  }

  // If a reliably confirmed spoken passage ends before a block of non-spoken
  // material, a VAD-confirmed pause can prepare the next spoken passage.
  // Its real rendered position includes stage directions, headings and
  // subsequent blank lines. Ordinary pauses never activate this behaviour.
  int? _nextSpokenWordAfterNonSpokenBlock(int confirmedWordIndex) {
    final currentLineIndex = _findLineForWord(confirmedWordIndex);
    if (currentLineIndex < 0) {
      return null;
    }
    final line = widget.lines[currentLineIndex];
    // Permit the last one or two words of a spoken line to be missed by
    // ASR before a VAD-confirmed pause. Never use this tolerance in prose.
    // Only the final three words of a line qualify.
    final lastWordIndex = line.startWordIndex + line.words.length - 1;
    if (lastWordIndex - confirmedWordIndex > 2) {
      return null;
    }

    var nextLineIndex = currentLineIndex + 1;
    if (nextLineIndex >= widget.lines.length ||
        widget.lines[nextLineIndex].isSpoken) {
      return null;
    }
    while (nextLineIndex < widget.lines.length &&
        !widget.lines[nextLineIndex].isSpoken) {
      nextLineIndex++;
    }
    if (nextLineIndex >= widget.lines.length ||
        widget.lines[nextLineIndex].words.isEmpty) {
      return null;
    }
    return widget.lines[nextLineIndex].startWordIndex;
  }

  // Experimental following targets the physical centre of the viewport.
  // The original follower retains its configured readingPosition.
  double? _velocityCentreOffsetForWord(int wordIndex) {
    final offset = _scrollOffsetForWord(
      wordIndex,
      includeLineProgress: false,
    );
    final viewport = _viewportKey.currentContext?.findRenderObject();
    if (offset == null || viewport is! RenderBox) {
      return null;
    }
    return offset +
        (widget.readingPosition - 0.5) * viewport.size.height;
  }

  // Fractional progress logging uses the same centre reference as the
  // spoken-row controller, retaining the narrow intra-line smoothing.
  double? _velocityVisualOffsetForWord(int wordIndex) {
    final offset = _scrollOffsetForWord(
      wordIndex,
      includeLineProgress: true,
    );
    final viewport = _viewportKey.currentContext?.findRenderObject();
    if (offset == null || viewport is! RenderBox) {
      return null;
    }
    return offset +
        (widget.readingPosition - 0.5) * viewport.size.height;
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
      // Initial layout has already centred the opening reading row. The
      // first ASR confirmation must not teleport the visible text to a
      // different row; it establishes feedback without moving the display.
      // The inverse geometry lookup uses the previous visual word as its
      // search seed. Initialise that seed before asking for the coordinate.
      _velocityVisualWordPosition = widget.currentWordIndex
          .clamp(0, widget.spokenWordCount - 1)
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
    final dt = (elapsed - previousElapsed).inMicroseconds /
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
    // confirmed word's vertical displacement from the centre reading row.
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

    if (dt <= 0 || _velocityVisualWordPosition == null ||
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

    final nextSpokenWord =
        output.state == TeleprompterVelocityState.sustainedSilence &&
                confirmedIndex != null
            ? _nextSpokenWordAfterNonSpokenBlock(confirmedIndex)
            : null;
    if (nextSpokenWord != null) {
      stageTargetOffset = _velocityCentreOffsetForWord(nextSpokenWord);
      if (stageTargetOffset != null && stageTargetOffset > currentOffset) {
        if (_stageAdvanceAfterWord != confirmedIndex) {
          _stageAdvanceAfterWord = confirmedIndex;
          _stageAdvanceWordsPerSecond = 0;
        }
        final baseWordsPerSecond = baseWpm / 60.0;
        _stageAdvanceWordsPerSecond =
            (_stageAdvanceWordsPerSecond + 3.0 * dt)
                .clamp(0.0, baseWordsPerSecond)
                .toDouble();
        desiredAdvancePixels =
            _stageAdvanceWordsPerSecond * _velocityPixelsPerWord! * dt;
      } else {
        desiredAdvancePixels = 0;
        stageTargetOffset = null;
        _stageAdvanceWordsPerSecond = 0;
      }
    } else {
      _stageAdvanceAfterWord = null;
      _stageAdvanceWordsPerSecond = 0;
    }

    final clamped = (currentOffset + desiredAdvancePixels)
        .clamp(
          _scrollController.position.minScrollExtent,
          stageTargetOffset == null
              ? _scrollController.position.maxScrollExtent
              : stageTargetOffset.clamp(
                  _scrollController.position.minScrollExtent,
                  _scrollController.position.maxScrollExtent,
                ),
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

    _targetScrollOffset = null;

    _previousTickElapsed = Duration.zero;
    _stageAdvanceAfterWord = null;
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

    for (var lineIndex = 0; lineIndex < widget.lines.length; lineIndex++) {
      final line = widget.lines[lineIndex];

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
  //   Headings share the smaller non-spoken text scale and italic styling
  //   with stage directions. Their padding retains a visual section break.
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
        textAlign: TextAlign.center,
        style: TextStyle(
          color: widget.nonSpokenTextColor,
          fontSize: widget.fontSize * _nonSpokenFontScale,
          height: widget.lineHeight,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.normal,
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
  //   scrolling settles, the word nearest the centre of the viewport becomes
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
        final verticalPadding = constraints.maxHeight * 0.40;

        final teleprompterSurface = SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: NotificationListener<ScrollNotification>(
            onNotification: _handleScrollNotification,
            child: SingleChildScrollView(
              key: _viewportKey,
              controller: _scrollController,
              physics: widget.manualScrollingEnabled
                  ? const ClampingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(vertical: verticalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List<Widget>.generate(widget.lines.length, (
                  lineIndex,
                ) {
                  final line = widget.lines[lineIndex];

                  return _buildLine(line, lineIndex);
                }),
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
