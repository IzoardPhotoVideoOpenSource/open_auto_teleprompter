package com.izoardphoto.openautoteleprompter;

/** Convert normalized reading-orientation coordinates to Android window axes. */
final class CompactRestorePosition {
    private CompactRestorePosition() {}

    static float[] toWindow(float x, float y, int turns) {
        switch (turns) {
            case 1: return new float[] {1f - y, x};
            case 2: return new float[] {1f - x, 1f - y};
            case 3: return new float[] {y, 1f - x};
            default: return new float[] {x, y};
        }
    }

    static float[] fromWindow(float x, float y, int turns) {
        return toWindow(x, y, (4 - turns) % 4);
    }
}
