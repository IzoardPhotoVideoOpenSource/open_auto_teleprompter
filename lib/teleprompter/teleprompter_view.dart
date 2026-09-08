import 'package:flutter/material.dart';

import '../models/script_line.dart';

// ============================================================================
// TeleprompterView
// ============================================================================
//
// Purpose:
//   Displays the teleprompter script as native Flutter text, highlights the
//   currently matched word, and automatically scrolls when recognition moves
//   onto a new logical script line.
//
//   This is the first scrolling implementation.
//
//   Scrolling is deliberately line-based rather than word-based. The goal is
//   first to establish a stable and predictable scrolling mechanism before
//   attempting more precise word-position tracking.
//
// ============================================================================
class TeleprompterView extends StatefulWidget {
  final List<ScriptLine> lines;

  final int currentWordIndex;

  final double fontSize;
  final double lineHeight;

  final Color textColor;
  final Color highlightColor;
  final Color highlightTextColor;

  // Position of the reading line within the visible teleprompter.
  //
  // 0.0 = top
  // 0.5 = centre
  // 1.0 = bottom
  //
  final double readingPosition;

  // ==========================================================================
  // TeleprompterView
  // ==========================================================================
  //
  // Purpose:
  //   Creates a native scrolling teleprompter display.
  //
  // ==========================================================================
  const TeleprompterView({
    super.key,
    required this.lines,
    required this.currentWordIndex,
    this.fontSize = 32,
    this.lineHeight = 1.5,
    this.textColor = Colors.white,
    this.highlightColor = Colors.amber,
    this.highlightTextColor = Colors.black,
    this.readingPosition = 0.30,
  });

  // ==========================================================================
  // createState
  // ==========================================================================
  //
  // Purpose:
  //   Creates the mutable state required for scrolling.
  //
  // ==========================================================================
  @override
  State<TeleprompterView> createState() => _TeleprompterViewState();
}

// ============================================================================
// _TeleprompterViewState
// ============================================================================
//
// Purpose:
//   Maintains the ScrollController and rendered line locations required to
//   keep the current script line near the configured reading position.
//
// ============================================================================
class _TeleprompterViewState extends State<TeleprompterView> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _viewportKey = GlobalKey();

  late List<GlobalKey> _lineKeys;

  int _lastScrolledLineIndex = -1;

  // ==========================================================================
  // initState
  // ==========================================================================
  //
  // Purpose:
  //   Creates one GlobalKey for each logical script line.
  //
  //   These keys allow the rendered vertical position of an individual line
  //   to be measured after Flutter has laid out the screen.
  //
  // ==========================================================================
  @override
  void initState() {
    super.initState();

    _createLineKeys();
  }

  // ==========================================================================
  // _createLineKeys
  // ==========================================================================
  //
  // Purpose:
  //   Creates a stable GlobalKey for every logical script line.
  //
  // ==========================================================================
  void _createLineKeys() {
    _lineKeys = List.generate(
      widget.lines.length,
      (_) => GlobalKey(),
      growable: false,
    );
  }

  // ==========================================================================
  // didUpdateWidget
  // ==========================================================================
  //
  // Purpose:
  //   Responds when Flutter rebuilds TeleprompterView with a new current word.
  //
  //   If recognition has moved onto another logical script line, scrolling is
  //   scheduled after the new frame has been laid out.
  //
  // ==========================================================================
  @override
  void didUpdateWidget(covariant TeleprompterView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ------------------------------------------------------------------------
    // Rebuild line keys if the script structure has changed.
    // ------------------------------------------------------------------------

    if (oldWidget.lines.length != widget.lines.length) {
      _createLineKeys();

      _lastScrolledLineIndex = -1;
    }

    // ------------------------------------------------------------------------
    // Returning to index -1 means tracking has been reset.
    // ------------------------------------------------------------------------

    if (widget.currentWordIndex < 0 && oldWidget.currentWordIndex >= 0) {
      _lastScrolledLineIndex = -1;

      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToStart());

      return;
    }

    // ------------------------------------------------------------------------
    // Determine which logical line contains the new current word.
    // ------------------------------------------------------------------------

    final lineIndex = _findLineForWord(widget.currentWordIndex);

    // ------------------------------------------------------------------------
    // Only scroll when the logical line changes.
    // ------------------------------------------------------------------------

    if (lineIndex >= 0 && lineIndex != _lastScrolledLineIndex) {
      _lastScrolledLineIndex = lineIndex;

      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToLine(lineIndex),
      );
    }
  }

  // ==========================================================================
  // _findLineForWord
  // ==========================================================================
  //
  // Purpose:
  //   Converts the global word index used by ScriptMatcher into the index of
  //   the logical ScriptLine containing that word.
  //
  // ==========================================================================
  int _findLineForWord(int wordIndex) {
    if (wordIndex < 0) {
      return -1;
    }

    for (var lineIndex = 0; lineIndex < widget.lines.length; lineIndex++) {
      final line = widget.lines[lineIndex];

      if (line.words.isEmpty) {
        continue;
      }

      final firstWord = line.startWordIndex;

      final lastWord = firstWord + line.words.length - 1;

      if (wordIndex >= firstWord && wordIndex <= lastWord) {
        return lineIndex;
      }
    }

    return -1;
  }

  // ==========================================================================
  // _scrollToLine
  // ==========================================================================
  //
  // Purpose:
  //   Smoothly moves the internal teleprompter ScrollController so that the
  //   requested logical line is positioned at the configured reading point
  //   within the visible viewport.
  //
  //   The calculation uses the actual rendered screen positions of the target
  //   line and viewport rather than estimating line heights.
  //
  //   Consequently it continues to work when:
  //
  //     • text wraps onto multiple display lines
  //     • font size changes
  //     • screen width changes
  //     • logical script lines have different heights
  //
  // ==========================================================================
  void _scrollToLine(int lineIndex) {
    if (!_scrollController.hasClients) {
      return;
    }

    if (lineIndex < 0 || lineIndex >= _lineKeys.length) {
      return;
    }

    final lineContext = _lineKeys[lineIndex].currentContext;

    final viewportContext = _viewportKey.currentContext;

    if (lineContext == null || viewportContext == null) {
      return;
    }

    final lineBox = lineContext.findRenderObject();

    final viewportBox = viewportContext.findRenderObject();

    if (lineBox is! RenderBox || viewportBox is! RenderBox) {
      return;
    }

    // ------------------------------------------------------------------------
    // Current rendered position of the line relative to the viewport.
    // ------------------------------------------------------------------------

    final lineGlobalY = lineBox.localToGlobal(Offset.zero).dy;

    final viewportGlobalY = viewportBox.localToGlobal(Offset.zero).dy;

    final lineYWithinViewport = lineGlobalY - viewportGlobalY;

    // ------------------------------------------------------------------------
    // Desired vertical position of the line.
    // ------------------------------------------------------------------------

    final targetY = viewportBox.size.height * widget.readingPosition;

    // ------------------------------------------------------------------------
    // Amount by which the scroll position must change.
    // ------------------------------------------------------------------------

    final delta = lineYWithinViewport - targetY;

    final targetOffset = (_scrollController.offset + delta)
        .clamp(
          _scrollController.position.minScrollExtent,
          _scrollController.position.maxScrollExtent,
        )
        .toDouble();

    // ------------------------------------------------------------------------
    // Smoothly move the line to the reading position.
    // ------------------------------------------------------------------------

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  // ==========================================================================
  // _scrollToStart
  // ==========================================================================
  //
  // Purpose:
  //   Returns the teleprompter to the beginning when ScriptMatcher is reset.
  //
  // ==========================================================================
  void _scrollToStart() {
    if (!_scrollController.hasClients) {
      return;
    }

    _scrollController.animateTo(
      _scrollController.position.minScrollExtent,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  // ==========================================================================
  // _buildLine
  // ==========================================================================
  //
  // Purpose:
  //   Builds one logical script line as native Flutter RichText.
  //
  //   Words retain the same global indices used by ScriptMatcher, allowing
  //   the current word to be highlighted accurately.
  //
  // ==========================================================================
  Widget _buildLine(
    ScriptLine line,
    int lineIndex,
    TextStyle normalStyle,
    TextStyle highlightedStyle,
  ) {
    // ------------------------------------------------------------------------
    // Preserve completely blank script lines.
    // ------------------------------------------------------------------------

    if (line.words.isEmpty) {
      return SizedBox(
        key: _lineKeys[lineIndex],
        height: widget.fontSize * widget.lineHeight,
      );
    }

    final spans = <InlineSpan>[];

    for (var wordIndex = 0; wordIndex < line.words.length; wordIndex++) {
      final globalWordIndex = line.globalWordIndex(wordIndex);

      spans.add(
        TextSpan(
          text:
              '${line.words[wordIndex]}'
              '${wordIndex < line.words.length - 1 ? ' ' : ''}',

          style: globalWordIndex == widget.currentWordIndex
              ? highlightedStyle
              : normalStyle,
        ),
      );
    }

    return RichText(
      key: _lineKeys[lineIndex],

      text: TextSpan(style: normalStyle, children: spans),
    );
  }

  // ==========================================================================
  // build
  // ==========================================================================
  //
  // Purpose:
  //   Builds the scrolling native teleprompter.
  //
  //   A LayoutBuilder provides the viewport height. This allows leading and
  //   trailing space to be inserted so that even the first and last lines can
  //   reach the configured reading position.
  //
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final normalStyle = TextStyle(
      fontSize: widget.fontSize,
      height: widget.lineHeight,
      color: widget.textColor,
    );

    final highlightedStyle = normalStyle.copyWith(
      color: widget.highlightTextColor,
      backgroundColor: widget.highlightColor,
      fontWeight: FontWeight.w600,
    );

    return Container(
      key: _viewportKey,

      width: double.infinity,

      color: Colors.black,

      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewportHeight = constraints.maxHeight;

          final topSpace = viewportHeight * widget.readingPosition;

          final bottomSpace = viewportHeight * (1.0 - widget.readingPosition);

          return ListView(
            controller: _scrollController,

            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: topSpace,
              bottom: bottomSpace,
            ),

            children: [
              for (
                var lineIndex = 0;
                lineIndex < widget.lines.length;
                lineIndex++
              )
                _buildLine(
                  widget.lines[lineIndex],
                  lineIndex,
                  normalStyle,
                  highlightedStyle,
                ),
            ],
          );
        },
      ),
    );
  }

  // ==========================================================================
  // dispose
  // ==========================================================================
  //
  // Purpose:
  //   Releases the ScrollController when the teleprompter widget is destroyed.
  //
  // ==========================================================================
  @override
  void dispose() {
    _scrollController.dispose();

    super.dispose();
  }
}
