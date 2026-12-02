package com.izoardphoto.openautoteleprompter;

import android.content.Context;
import android.content.res.Configuration;
import android.hardware.display.DisplayManager;
import android.util.Log;
import android.view.Display;
import android.view.Surface;
import android.view.View;

/** Issue 42: observe orientation and bounds without changing presentation. */
final class OrientationDiagnostics {
    private OrientationDiagnostics() {}

    static void log(String host, String event, Context context, View view) {
        Configuration config = context.getResources().getConfiguration();
        DisplayManager displays = context.getSystemService(DisplayManager.class);
        Display display = view == null ? null : view.getDisplay();
        if (display == null && displays != null) {
            display = displays.getDisplay(Display.DEFAULT_DISPLAY);
        }
        int rotation = display == null ? -1 : display.getRotation();
        int degrees;
        switch (rotation) {
            case Surface.ROTATION_0: degrees = 0; break;
            case Surface.ROTATION_90: degrees = 90; break;
            case Surface.ROTATION_180: degrees = 180; break;
            case Surface.ROTATION_270: degrees = 270; break;
            default: degrees = -1;
        }
        Log.i("TP_ORIENTATION", "host=" + host + "|event=" + event +
            "|rotation_deg=" + degrees +
            "|config_orientation=" + config.orientation +
            "|config_width_dp=" + config.screenWidthDp +
            "|config_height_dp=" + config.screenHeightDp +
            "|view_width_px=" + (view == null ? -1 : view.getWidth()) +
            "|view_height_px=" + (view == null ? -1 : view.getHeight()));
    }
}
