import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../models/script_line.dart';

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
//           be highlighted and automatically scrolled to the reading position.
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
//   Speech matching remains entirely outside this widget.
//
// ============================================================================
class TeleprompterView extends StatefulWidget {
  final List<ScriptLine> lines;

  final int currentWordIndex;

  final int positionRequestId;

  final double fontSize;

  final double textWidthFraction;

  final bool mirrorText;

  final double lineHeight;

  final Color textColor;

  final Color highlightColor;

  final Color highlightTextColor;

  final Color stageDirectionColor;

  final double readingPosition;

  const TeleprompterView({
    super.key,
    required this.lines,
    required this.currentWordIndex,
    this.positionRequestId = 0,
    this.fontSize = 32,
    this.textWidthFraction = 1.0,
    this.mirrorText = false,
    this.lineHeight = 1.5,
    this.textColor = Colors.white,
    this.highlightColor = Colors.amber,
    this.highlightTextColor = Colors.black,
    this.stageDirectionColor = Colors.white60,
    this.readingPosition = 0.30,
  });

  @override
  State<TeleprompterView> createState() => _TeleprompterViewState();
}

// ============================================================================
// _TeleprompterViewState
// ============================================================================
//
// Purpose:
//   Maintains scrolling state and rendered-line keys needed to locate the
//   currently spoken word on screen.
//
// ============================================================================
class _TeleprompterViewState extends State<TeleprompterView> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _viewportKey = GlobalKey();

  late List<GlobalKey> _lineKeys;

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

    _createLineKeys();

    _scheduleScroll();
  }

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

    if (oldWidget.currentWordIndex != widget.currentWordIndex ||
        oldWidget.positionRequestId != widget.positionRequestId ||
        oldWidget.fontSize != widget.fontSize ||
        oldWidget.textWidthFraction != widget.textWidthFraction ||
        oldWidget.lines != widget.lines) {
      _scheduleScroll();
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
  // _scheduleScroll
  // ==========================================================================
  //
  // Purpose:
  //   Defers word-position measurement until after Flutter has completed the
  //   current layout pass.
  //
  // ==========================================================================
  void _scheduleScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _scrollToCurrentWord();
      }
    });
  }

  // ==========================================================================
  // _scrollToCurrentWord
  // ==========================================================================
  //
  // Purpose:
  //   Scrolls the current spoken word towards the configured reading position.
  //
  //   The position of the actual rendered word is measured from
  //   RenderParagraph, so scrolling remains accurate even when spoken lines
  //   wrap across several visual lines.
  //
  //   Headings, stage directions and spacers remain part of the visual layout
  //   but can never themselves become the current spoken word.
  //
  // ==========================================================================
  void _scrollToCurrentWord() {
    if (!_scrollController.hasClients) {
      return;
    }

    final lineIndex = _findLineForWord(widget.currentWordIndex);

    if (lineIndex < 0 || lineIndex >= _lineKeys.length) {
      return;
    }

    final line = widget.lines[lineIndex];

    if (!line.isSpoken) {
      return;
    }

    final context = _lineKeys[lineIndex].currentContext;

    if (context == null) {
      return;
    }

    final renderObject = context.findRenderObject();

    if (renderObject is! RenderParagraph) {
      return;
    }

    final viewportContext = _viewportKey.currentContext;

    if (viewportContext == null) {
      return;
    }

    final viewportRenderObject = viewportContext.findRenderObject();

    if (viewportRenderObject is! RenderBox) {
      return;
    }

    final characterRange = _wordCharacterRange(line, widget.currentWordIndex);

    if (characterRange == null) {
      return;
    }

    final boxes = renderObject.getBoxesForSelection(
      TextSelection(
        baseOffset: characterRange.$1,
        extentOffset: characterRange.$2,
      ),
    );

    if (boxes.isEmpty) {
      return;
    }

    final wordRect = boxes.first.toRect();

    final wordTop = renderObject.localToGlobal(
      Offset(wordRect.left, wordRect.top),
      ancestor: viewportRenderObject,
    );

    final wordCenterY = wordTop.dy + wordRect.height / 2;

    final desiredY = viewportRenderObject.size.height * widget.readingPosition;

    final targetOffset = _scrollController.offset + wordCenterY - desiredY;

    final clampedOffset = targetOffset.clamp(
      _scrollController.position.minScrollExtent,
      _scrollController.position.maxScrollExtent,
    );

    _scrollController.animateTo(
      clampedOffset.toDouble(),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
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

    final highlightStyle = normalStyle.copyWith(
      color: widget.highlightTextColor,
      backgroundColor: widget.highlightColor,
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
          style: isCurrentWord ? highlightStyle : normalStyle,
        ),
      );
    }

    return RichText(
      key: _lineKeys[lineIndex],
      text: TextSpan(children: spans),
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
            color: widget.stageDirectionColor,
            fontSize: widget.fontSize * 0.78,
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
  //   Headings are larger and bold so document structure is immediately
  //   apparent while prompting. They do not participate in speech matching or
  //   current-word highlighting.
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
          color: widget.textColor,
          fontSize: widget.fontSize * 1.20,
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
  //   User-driven vertical scrolling is disabled. Text width is expressed as
  //   a fraction of the available display width. Horizontal mirroring applies
  //   only to this teleprompter surface; controls remain normally oriented.
  //
  // ============================================================================
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final verticalPadding = constraints.maxHeight * 0.40;
        final textWidth = constraints.maxWidth * widget.textWidthFraction;

        final teleprompterSurface = SizedBox(
          width: textWidth,
          height: constraints.maxHeight,
          child: SingleChildScrollView(
            key: _viewportKey,
            controller: _scrollController,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(vertical: verticalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List<Widget>.generate(widget.lines.length, (lineIndex) {
                final line = widget.lines[lineIndex];

                return _buildLine(line, lineIndex);
              }),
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
