package com.izoardphoto.openautoteleprompter;

import android.content.Context;
import android.graphics.SurfaceTexture;
import android.view.TextureView;
import android.view.MotionEvent;
import android.view.ViewGroup;
import android.widget.FrameLayout;

/** Measures the shared presentation in reading coordinates, then rotates it.
 * Android's child transformation also maps touch events into those coordinates.
 */
final class OverlayOrientationLayout extends ViewGroup {
    private final FrameLayout content;
    private int quarterTurns;
    private boolean resizing;
    private boolean layoutReady;
    private boolean discardTouchSequence;
    private MotionEvent lastTouch;
    private long previousTimestamp;
    private TextureView texture;
    private final Runnable resizeTimeout = () -> finishResize("timeout");

    OverlayOrientationLayout(Context context) {
        super(context);
        content = new FrameLayout(context);
        addView(content, new LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT));
    }

    FrameLayout content() { return content; }

    // Preserve Flutter's listener; it owns the surface lifecycle. Observe
    // updates after forwarding its notifications, never replace its logic.
    void observeTexture(TextureView view) {
        texture = view;
        TextureView.SurfaceTextureListener original = view.getSurfaceTextureListener();
        if (original == null) throw new IllegalStateException("Missing Flutter texture listener");
        view.setSurfaceTextureListener(new TextureView.SurfaceTextureListener() {
            @Override public void onSurfaceTextureAvailable(SurfaceTexture surface, int w, int h) {
                original.onSurfaceTextureAvailable(surface, w, h);
            }
            @Override public void onSurfaceTextureSizeChanged(SurfaceTexture surface, int w, int h) {
                original.onSurfaceTextureSizeChanged(surface, w, h);
            }
            @Override public boolean onSurfaceTextureDestroyed(SurfaceTexture surface) {
                return original.onSurfaceTextureDestroyed(surface);
            }
            @Override public void onSurfaceTextureUpdated(SurfaceTexture surface) {
                original.onSurfaceTextureUpdated(surface);
                if (resizing && layoutReady && surface.getTimestamp() != previousTimestamp) {
                    finishResize("texture_updated");
                }
            }
        });
    }

    private void beginResize() {
        if (texture == null || !texture.isAvailable()) return;
        SurfaceTexture surface = texture.getSurfaceTexture();
        if (surface == null) return;
        cancelActiveTouch();
        previousTimestamp = surface.getTimestamp();
        resizing = true;
        layoutReady = false;
        // Keep the texture composited so it can acquire fresh buffers; a
        // completely transparent or invisible view may stop texture updates.
        content.setAlpha(0.01f);
        removeCallbacks(resizeTimeout);
        postDelayed(resizeTimeout, 500);
        ProductionLog.i("TP_ORIENTATION", "host=adapter_layout|event=resize_begin");
    }

    private void finishResize(String reason) {
        if (!resizing) return;
        resizing = false;
        layoutReady = false;
        removeCallbacks(resizeTimeout);
        content.setAlpha(1f);
        ProductionLog.i("TP_ORIENTATION", "host=adapter_layout|event=resize_reveal|reason=" + reason);
    }

    private void clearLastTouch() {
        if (lastTouch != null) {
            lastTouch.recycle();
            lastTouch = null;
        }
    }

    private void cancelActiveTouch() {
        if (lastTouch == null) return;
        MotionEvent cancellation = MotionEvent.obtain(lastTouch);
        clearLastTouch();
        discardTouchSequence = true;
        cancellation.setAction(MotionEvent.ACTION_CANCEL);
        try {
            // Dispatch through the original child transform before it changes.
            super.dispatchTouchEvent(cancellation);
            ProductionLog.i("TP_ORIENTATION", "host=adapter_layout|event=touch_cancelled_for_rotation");
        } finally {
            cancellation.recycle();
        }
    }

    @Override protected void onDetachedFromWindow() {
        clearLastTouch();
        discardTouchSequence = false;
        finishResize("detached");
        super.onDetachedFromWindow();
    }

    @Override public boolean dispatchTouchEvent(MotionEvent event) {
        int action = event.getActionMasked();
        if (action == MotionEvent.ACTION_DOWN) {
            clearLastTouch();
            discardTouchSequence = resizing;
        }
        if (resizing || discardTouchSequence) {
            // Never deliver the tail of a cancelled gesture, even after reveal.
            return true;
        }
        clearLastTouch();
        if (action != MotionEvent.ACTION_UP && action != MotionEvent.ACTION_CANCEL) {
            lastTouch = MotionEvent.obtain(event);
        }
        return super.dispatchTouchEvent(event);
    }

    void setQuarterTurns(int turns) {
        if (quarterTurns == turns) return;
        cancelActiveTouch();
        if (quarterTurns % 2 != turns % 2) beginResize();
        quarterTurns = turns;
        requestLayout();
    }

    @Override protected void onMeasure(int widthSpec, int heightSpec) {
        int width = MeasureSpec.getSize(widthSpec);
        int height = MeasureSpec.getSize(heightSpec);
        boolean swap = quarterTurns % 2 != 0;
        int targetWidth = swap ? height : width;
        int targetHeight = swap ? width : height;
        if (content.getWidth() > 0 && content.getHeight() > 0 &&
            (content.getWidth() != targetWidth || content.getHeight() != targetHeight) &&
            !resizing) beginResize();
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
        if (resizing) layoutReady = true;
        ProductionLog.i("TP_ORIENTATION", "host=adapter_layout|window=" + width + "x" + height +
            "|content=" + contentWidth + "x" + contentHeight +
            "|relative_deg=" + quarterTurns * 90);
    }
}
