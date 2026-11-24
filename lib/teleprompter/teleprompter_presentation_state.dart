/// Presentation hosting state, independent of recognition and menu state.
/// Overlay activation is provisional until the native host accepts it.
enum TeleprompterPresentationState {
  normal,
  overlayVisible,
  overlayHidden,
  overlayStopping;

  bool get hasOverlay => this == overlayVisible || this == overlayHidden;

  bool get allowsManualScrolling => this == normal || this == overlayVisible;

  bool allowsRecognition({required bool appVisible}) => switch (this) {
    normal => appVisible,
    overlayVisible => true,
    overlayHidden || overlayStopping => false,
  };
}
