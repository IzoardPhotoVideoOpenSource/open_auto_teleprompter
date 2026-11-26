package com.izoardphoto.auto_teleprompter;

import android.content.Context;
import android.util.Log;
import android.view.ViewGroup;
import android.widget.FrameLayout;

/** Measures the shared presentation in reading coordinates, then rotates it.
 * Android's child transformation also maps touch events into those coordinates.
 */
final class OverlayOrientationLayout extends ViewGroup {
    private final FrameLayout content;
    private int quarterTurns;

    OverlayOrientationLayout(Context context) {
        super(context);
        content = new FrameLayout(context);
        addView(content, new LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT));
    }

    FrameLayout content() { return content; }

    void setQuarterTurns(int turns) {
        if (quarterTurns == turns) return;
        quarterTurns = turns;
        requestLayout();
    }

    @Override protected void onMeasure(int widthSpec, int heightSpec) {
        int width = MeasureSpec.getSize(widthSpec);
        int height = MeasureSpec.getSize(heightSpec);
        boolean swap = quarterTurns % 2 != 0;
        content.measure(
            MeasureSpec.makeMeasureSpec(swap ? height : width, MeasureSpec.EXACTLY),
            MeasureSpec.makeMeasureSpec(swap ? width : height, MeasureSpec.EXACTLY));
        setMeasuredDimension(width, height);
    }

    @Override protected void onLayout(boolean changed, int left, int top, int right, int bottom) {
        int width = right - left;
        int height = bottom - top;
        int contentWidth = content.getMeasuredWidth();
        int contentHeight = content.getMeasuredHeight();
        content.layout(0, 0, contentWidth, contentHeight);
        content.setPivotX(contentWidth / 2f);
        content.setPivotY(contentHeight / 2f);
        content.setTranslationX((width - contentWidth) / 2f);
        content.setTranslationY((height - contentHeight) / 2f);
        content.setRotation(quarterTurns * 90f);
        Log.i("TP_ORIENTATION", "host=adapter_layout|window=" + width + "x" + height +
            "|content=" + contentWidth + "x" + contentHeight +
            "|relative_deg=" + quarterTurns * 90);
    }
}
