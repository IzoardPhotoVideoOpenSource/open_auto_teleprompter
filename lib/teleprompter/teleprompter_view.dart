import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../models/script_line.dart';

// ============================================================================
// TeleprompterView
// ============================================================================
//
// Purpose:
//   Displays the teleprompter script as native Flutter text, highlights the
//   current word, and automatically scrolls according to the actual rendered
//   position of that word.
//
//   Unlike the earlier implementation, scrolling is no longer based merely
//   on logical source-script lines.
//
//   Instead:
//
//     1. The current global word index identifies the containing ScriptLine.
//     2. The word's character range within that line is calculated.
//     3. Flutter's RenderParagraph is queried for the actual laid-out box
//        occupied by that character range.
//     4. The ScrollController moves that rendered word towards the configured
//        reading position.
//
//   Consequently scrolling works correctly even when a single source-script
//   line wraps onto several visual lines.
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

  // Position of the desired reading point within the viewport.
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
  //   Creates a native word-position-tracking teleprompter.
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
  //   Creates the mutable scrolling state used by TeleprompterView.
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
//   Maintains:
//
//     • the teleprompter ScrollController
//     • one render key for each logical script line
//     • the most recently processed word position
//
//   The line keys allow us to access each RichText's RenderParagraph after
//   Flutter has performed text layout.
//
// ============================================================================
class _TeleprompterViewState extends State<TeleprompterView> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _viewportKey = GlobalKey();

  late List<GlobalKey> _lineKeys;

  int _lastScrolledWordIndex = -1;

  // ==========================================================================
  // initState
  // ==========================================================================
  //
  // Purpose:
  //   Creates the GlobalKeys used to locate each rendered script line.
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
  //   Creates one stable GlobalKey for each logical ScriptLine.
  //
  //   The key will later give access to the RenderParagraph representing that
  //   line so that the current word's actual rendered position can be found.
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
  //   Reacts whenever Flutter supplies a new currentWordIndex.
  //
  //   Every newly matched word is scheduled for position measurement after
  //   the frame has been laid out.
  //
  //   Although this method is called for each word, scrolling normally occurs
  //   only when the highlighted word moves onto another rendered visual line.
  //   Words sharing the same visual line have essentially the same vertical
  //   coordinate.
  //
  // ==========================================================================
  @override
  void didUpdateWidget(covariant TeleprompterView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ------------------------------------------------------------------------
    // Recreate measurement keys if the number of logical lines changes.
    // ------------------------------------------------------------------------

    if (oldWidget.lines.length != widget.lines.length) {
      _createLineKeys();

      _lastScrolledWordIndex = -1;
    }

    // ------------------------------------------------------------------------
    // Matcher reset.
    // ------------------------------------------------------------------------

    if (widget.currentWordIndex < 0 && oldWidget.currentWordIndex >= 0) {
      _lastScrolledWordIndex = -1;

      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToStart());

      return;
    }

    // ------------------------------------------------------------------------
    // Ignore rebuilds that have not changed the matched word.
    // ------------------------------------------------------------------------

    if (widget.currentWordIndex < 0 ||
        widget.currentWordIndex == _lastScrolledWordIndex) {
      return;
    }

    _lastScrolledWordIndex = widget.currentWordIndex;

    // ------------------------------------------------------------------------
    // Measure the word only after Flutter has laid out the updated RichText.
    // ------------------------------------------------------------------------

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToWord(widget.currentWordIndex),
    );
  }

  // ==========================================================================
  // _findLineForWord
  // ==========================================================================
  //
  // Purpose:
  //   Converts a global script word index into the logical ScriptLine
  //   containing that word.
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
  // _wordCharacterRange
  // ==========================================================================
  //
  // Purpose:
  //   Determines the character offsets occupied by a particular global script
  //   word inside its own RichText paragraph.
  //
  //   RenderParagraph works with text-character offsets rather than word
  //   indices, so this conversion is necessary before asking Flutter for the
  //   word's rendered rectangle.
  //
  //   The returned range is:
  //
  //       start = first character of the word
  //       end   = first character immediately after the word
  //
  // ==========================================================================
  ({int start, int end})? _wordCharacterRange(
    ScriptLine line,
    int globalWordIndex,
  ) {
    final localWordIndex = globalWordIndex - line.startWordIndex;

    if (localWordIndex < 0 || localWordIndex >= line.words.length) {
      return null;
    }

    var start = 0;

    for (var index = 0; index < localWordIndex; index++) {
      // One character is added for the space rendered after each preceding
      // word.
      start += line.words[index].length + 1;
    }

    final end = start + line.words[localWordIndex].length;

    return (start: start, end: end);
  }

  // ==========================================================================
  // _scrollToWord
  // ==========================================================================
  //
  // Purpose:
  //   Finds the current word's real on-screen vertical position and smoothly
  //   moves it towards the configured reading position.
  //
  //   The RenderParagraph returned by RichText knows exactly how text has
  //   wrapped. getBoxesForSelection() therefore gives the position of the
  //   word on its rendered visual line rather than merely its logical source
  //   line.
  //
  // ==========================================================================
  void _scrollToWord(int globalWordIndex) {
    if (!_scrollController.hasClients) {
      return;
    }

    // ------------------------------------------------------------------------
    // Identify the logical line containing this word.
    // ------------------------------------------------------------------------

    final lineIndex = _findLineForWord(globalWordIndex);

    if (lineIndex < 0 || lineIndex >= _lineKeys.length) {
      return;
    }

    final line = widget.lines[lineIndex];

    // ------------------------------------------------------------------------
    // Convert the word index into character offsets inside its RichText.
    // ------------------------------------------------------------------------

    final range = _wordCharacterRange(line, globalWordIndex);

    if (range == null) {
      return;
    }

    // ------------------------------------------------------------------------
    // Obtain the rendered paragraph and viewport.
    // ------------------------------------------------------------------------

    final lineContext = _lineKeys[lineIndex].currentContext;

    final viewportContext = _viewportKey.currentContext;

    if (lineContext == null || viewportContext == null) {
      return;
    }

    final lineRenderObject = lineContext.findRenderObject();

    final viewportRenderObject = viewportContext.findRenderObject();

    if (lineRenderObject is! RenderParagraph ||
        viewportRenderObject is! RenderBox) {
      return;
    }

    // ------------------------------------------------------------------------
    // Ask Flutter for the actual rendered box occupied by the word.
    // ------------------------------------------------------------------------

    final boxes = lineRenderObject.getBoxesForSelection(
      TextSelection(baseOffset: range.start, extentOffset: range.end),
    );

    if (boxes.isEmpty) {
      return;
    }

    // A normal teleprompter word occupies a single text box. If an unusually
    // long word itself wraps, use the first rendered box.
    final wordRect = boxes.first.toRect();

    // ------------------------------------------------------------------------
    // Convert the word's local position into global screen coordinates.
    // ------------------------------------------------------------------------

    final wordCentreGlobal = lineRenderObject.localToGlobal(wordRect.center);

    final viewportTopGlobal = viewportRenderObject.localToGlobal(Offset.zero);

    // ------------------------------------------------------------------------
    // Word position relative to the top of the teleprompter viewport.
    // ------------------------------------------------------------------------

    final wordYWithinViewport = wordCentreGlobal.dy - viewportTopGlobal.dy;

    // ------------------------------------------------------------------------
    // Desired word position inside the viewport.
    // ------------------------------------------------------------------------

    final targetY = viewportRenderObject.size.height * widget.readingPosition;

    // ------------------------------------------------------------------------
    // Calculate how far the viewport must move.
    // ------------------------------------------------------------------------

    final delta = wordYWithinViewport - targetY;

    // ------------------------------------------------------------------------
    // Avoid starting animations for insignificant layout differences.
    // ------------------------------------------------------------------------

    if (delta.abs() < 1.0) {
      return;
    }

    final targetOffset = (_scrollController.offset + delta)
        .clamp(
          _scrollController.position.minScrollExtent,
          _scrollController.position.maxScrollExtent,
        )
        .toDouble();

    // ------------------------------------------------------------------------
    // Smoothly reposition the highlighted word.
    // ------------------------------------------------------------------------

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  // ==========================================================================
  // _scrollToStart
  // ==========================================================================
  //
  // Purpose:
  //   Returns the teleprompter to its initial scroll position when speech
  //   tracking is reset.
  //
  // ==========================================================================
  void _scrollToStart() {
    if (!_scrollController.hasClients) {
      return;
    }

    _scrollController.animateTo(
      _scrollController.position.minScrollExtent,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  // ==========================================================================
  // _buildLine
  // ==========================================================================
  //
  // Purpose:
  //   Builds one logical script line as a RichText paragraph.
  //
  //   The GlobalKey attached to RichText later allows _scrollToWord() to
  //   obtain its RenderParagraph and locate any individual word after text
  //   wrapping has been performed.
  //
  // ==========================================================================
  Widget _buildLine(
    ScriptLine line,
    int lineIndex,
    TextStyle normalStyle,
    TextStyle highlightedStyle,
  ) {
    // ------------------------------------------------------------------------
    // Preserve blank source-script lines.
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
  //   Builds the native scrolling teleprompter viewport.
  //
  //   Leading and trailing padding allow the beginning and end of the script
  //   to approach the configured reading position rather than being confined
  //   to the extreme top or bottom of the scrollable area.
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

          final targetY = viewportHeight * widget.readingPosition;

          final estimatedLineHeight = widget.fontSize * widget.lineHeight;

          // ------------------------------------------------------------------
          // Allow the first word's centre to sit approximately on the reading
          // position when the scroll offset is zero.
          // ------------------------------------------------------------------

          final topSpace = (targetY - estimatedLineHeight / 2)
              .clamp(0.0, viewportHeight)
              .toDouble();

          // ------------------------------------------------------------------
          // Similarly provide enough trailing space for the final words.
          // ------------------------------------------------------------------

          final bottomSpace =
              (viewportHeight - targetY + estimatedLineHeight / 2)
                  .clamp(0.0, viewportHeight)
                  .toDouble();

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
  //   Releases the ScrollController when the teleprompter is destroyed.
  //
  // ==========================================================================
  @override
  void dispose() {
    _scrollController.dispose();

    super.dispose();
  }
}
