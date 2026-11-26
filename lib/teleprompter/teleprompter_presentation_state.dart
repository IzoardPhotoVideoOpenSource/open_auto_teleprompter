/// Presentation hosting state, independent of recognition and menu state.
enum TeleprompterPresentationState {
  normal,
  overlayActivating,
  overlayVisible,
  overlayHidden,
  overlayHiddenPaused,
  overlayStopping;

  bool get hasOverlay => switch (this) {
    overlayActivating ||
    overlayVisible ||
    overlayHidden ||
    overlayHiddenPaused => true,
    normal || overlayStopping => false,
  };

  bool get allowsManualScrolling => this == normal || this == overlayVisible;

  /// Automatic foreground resumption is only for the conventional host.
  /// The overlay has its own explicit restore acknowledgement.
  bool shouldResumeInForeground({
    required bool appVisible,
    required bool menuVisible,
  }) => this == normal && appVisible && !menuVisible;

  bool allowsRecognition({required bool appVisible}) => switch (this) {
    normal => appVisible,
    overlayActivating || overlayVisible => true,
    overlayHidden || overlayHiddenPaused || overlayStopping => false,
  };
}
