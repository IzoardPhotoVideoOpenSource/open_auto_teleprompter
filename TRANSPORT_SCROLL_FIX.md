# Transport scrolling fix

This patch makes the transport word position authoritative for both matching and
visual scrolling.

Changes:

- `TeleprompterView` now uses `SingleChildScrollView + Column`, so the whole
  script is laid out and arbitrary transport seeks can measure any target word.
- User-driven vertical scrolling is disabled with `NeverScrollableScrollPhysics`
  so the visual offset cannot drift away from the matcher position.
- `positionRequestId` lets an explicit transport command force a visual
  reposition even when the requested word is already the current matcher word.
- `TeleprompterSessionView` increments that request id on every transport seek.

No matching algorithm changes are included.
