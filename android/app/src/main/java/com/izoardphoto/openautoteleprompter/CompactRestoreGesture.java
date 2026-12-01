package com.izoardphoto.openautoteleprompter;

import android.os.Handler;
import android.view.HapticFeedbackConstants;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewConfiguration;

/** A short tap restores; a stationary long press arms dragging, never restores. */
final class CompactRestoreGesture implements View.OnTouchListener {
    interface Move { void by(float dx, float dy); }
    private enum Phase { IDLE, PRESSED, DRAGGING, CANCELLED }

    private final View button;
    private final Handler handler;
    private final int slop;
    private final Move move;
    private Phase phase = Phase.IDLE;
    private float startX, startY, lastX, lastY;
    private final Runnable armDrag = this::beginDrag;

    CompactRestoreGesture(View button, Handler handler, int slop, Move move) {
        this.button = button;
        this.handler = handler;
        this.slop = slop;
        this.move = move;
    }

    private void beginDrag() {
        if (phase != Phase.PRESSED || !button.isEnabled()) return;
        phase = Phase.DRAGGING;
        button.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS);
    }

    void cancel() {
        handler.removeCallbacks(armDrag);
        phase = Phase.CANCELLED;
        button.setPressed(false);
    }

    @Override public boolean onTouch(View view, MotionEvent event) {
        if (!view.isEnabled()) {
            cancel();
            return true;
        }
        float x = event.getRawX();
        float y = event.getRawY();
        switch (event.getActionMasked()) {
            case MotionEvent.ACTION_DOWN:
                cancel();
                phase = Phase.PRESSED;
                startX = lastX = x;
                startY = lastY = y;
                view.setPressed(true);
                handler.postDelayed(armDrag, ViewConfiguration.getLongPressTimeout());
                return true;
            case MotionEvent.ACTION_MOVE:
                if (phase == Phase.PRESSED &&
                    Math.hypot(x - startX, y - startY) > slop) {
                    cancel();
                } else if (phase == Phase.DRAGGING) {
                    move.by(x - lastX, y - lastY);
                }
                lastX = x;
                lastY = y;
                return true;
            case MotionEvent.ACTION_UP:
                boolean click = phase == Phase.PRESSED &&
                    Math.hypot(x - startX, y - startY) <= slop &&
                    event.getEventTime() - event.getDownTime() <
                        ViewConfiguration.getLongPressTimeout();
                cancel();
                phase = Phase.IDLE;
                if (click) view.performClick();
                return true;
            case MotionEvent.ACTION_CANCEL:
            case MotionEvent.ACTION_POINTER_DOWN:
            case MotionEvent.ACTION_POINTER_UP:
                cancel();
                return true;
            default:
                return true;
        }
    }
}
