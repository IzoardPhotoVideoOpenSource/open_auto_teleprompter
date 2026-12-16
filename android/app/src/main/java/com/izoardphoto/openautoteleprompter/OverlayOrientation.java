package com.izoardphoto.openautoteleprompter;

import android.content.Context;
import android.hardware.display.DisplayManager;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.view.Display;
import android.view.OrientationEventListener;
import android.view.Surface;

/** Physical orientation relative to the rotation already applied by Android. */
final class OverlayOrientation {
    private final Display display;
    private final DisplayManager displays;
    private final Runnable changed;
    private final OrientationEventListener sensor;
    private int physicalTurns;
    private int relativeTurns;
    private int previousDisplayTurns = -1;
    private boolean active;

    private final DisplayManager.DisplayListener displayListener =
        new DisplayManager.DisplayListener() {
            @Override public void onDisplayAdded(int id) {}
            @Override public void onDisplayRemoved(int id) {}
            @Override public void onDisplayChanged(int id) {
                if (id == display.getDisplayId()) update();
            }
        };

    OverlayOrientation(Context context, Display display, Runnable changed) {
        this.display = display;
        this.displays = context.getSystemService(DisplayManager.class);
        this.changed = changed;
        physicalTurns = (4 - displayTurns()) % 4;
        sensor = new OrientationEventListener(context) {
            @Override public void onOrientationChanged(int angle) {
                if (!active || angle == ORIENTATION_UNKNOWN) return;
                int distance = Math.abs(angle - physicalTurns * 90);
                distance = Math.min(distance, 360 - distance);
                // Hysteresis: do not switch around a 45-degree boundary.
                if (distance >= 55) {
                    physicalTurns = ((angle + 45) / 90) % 4;
                    update();
                }
            }
        };
    }

    void start() {
        if (active) return;
        active = true;
        displays.registerDisplayListener(displayListener, new Handler(Looper.getMainLooper()));
        if (sensor.canDetectOrientation()) sensor.enable();
        update();
    }

    void stop() {
        if (!active) return;
        active = false;
        sensor.disable();
        displays.unregisterDisplayListener(displayListener);
    }

    int quarterTurns() { return relativeTurns; }

    private int displayTurns() {
        switch (display.getRotation()) {
            case Surface.ROTATION_90: return 1;
            case Surface.ROTATION_180: return 2;
            case Surface.ROTATION_270: return 3;
            default: return 0;
        }
    }

    private void update() {
        if (!active) return;
        int systemTurns = displayTurns();
        // Sensor angles and Android display rotations use opposite directions.
        if (!sensor.canDetectOrientation()) physicalTurns = (4 - systemTurns) % 4;
        // View rotation is clockwise in screen coordinates, the inverse
        // of the combined sensor/display orientation convention.
        int next = (8 - physicalTurns - systemTurns) % 4;
        if (next == relativeTurns && systemTurns == previousDisplayTurns) return;
        previousDisplayTurns = systemTurns;
        relativeTurns = next;
        Log.i("TP_ORIENTATION", "host=adapter|physical_deg=" + physicalTurns * 90 +
            "|display_deg=" + systemTurns * 90 + "|relative_deg=" + next * 90);
        changed.run();
    }
}
