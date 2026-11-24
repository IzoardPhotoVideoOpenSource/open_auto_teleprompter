/// Presentation hosting state, independent of recognition and menu state.
enum TeleprompterPresentationState {
  normal,
  overlayActivating,
  overlayVisible,
  overlayHidden,
  overlayHiddenPaused,
  overlayStopping;

  bool get hasOverlay => switch (this) {
    overlayActivating || overlayVisible || overlayHidden || overlayHiddenPaused => true,
    normal || overlayStopping => false,
  };

  bool get allowsManualScrolling => this == normal || this == overlayVisible;

  bool allowsRecognition({required bool appVisible}) => switch (this) {
    normal => appVisible,
    overlayActivating || overlayVisible => true,
    overlayHidden || overlayHiddenPaused || overlayStopping => false,
  };
}
