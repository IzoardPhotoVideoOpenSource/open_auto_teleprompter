package com.izoardphoto.openautoteleprompter;

import android.util.Log;

/** Native host diagnostics: detailed information is development-only. */
final class ProductionLog {
    private ProductionLog() {}

    static void i(String tag, String message) {
        if (BuildConfig.DEBUG) Log.i(tag, message);
    }

    // Callers must supply only reviewed, non-sensitive operational messages.
    static void w(String tag, String message) {
        Log.w(tag, message);
    }

    static void e(String tag, String message) {
        Log.e(tag, message);
    }

    static void w(String tag, String message, Throwable error) {
        if (BuildConfig.DEBUG) Log.w(tag, message, error);
        else Log.w(tag, message);
    }

    static void e(String tag, String message, Throwable error) {
        if (BuildConfig.DEBUG) Log.e(tag, message, error);
        else Log.e(tag, message);
    }
}
