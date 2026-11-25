package com.izoardphoto.auto_teleprompter;

import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.android.FlutterView;
import android.util.Log;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private FlutterEngine overlayEngine;
    private boolean activityViewDetached;
    private boolean activityResumed;
    private MethodChannel overlayChannel;

    private boolean supportsOverlay() {
        return Build.VERSION.SDK_INT >= 26 &&
            !(Build.VERSION.SDK_INT >= 29 &&
                getSystemService(android.app.ActivityManager.class).isLowRamDevice());
    }

    private void reportActivityVisibility(boolean visible) {
        if (overlayChannel != null) overlayChannel.invokeMethod("activityVisible", visible);
        Log.i("TP_OVERLAY", "event=activity_visibility|visible=" + visible);
    }

    @Override protected void onResume() {
        super.onResume();
        activityResumed = true;
        reportActivityVisibility(true);
    }

    @Override protected void onPause() {
        activityResumed = false;
        reportActivityVisibility(false);
        super.onPause();
    }

    // Transfer only the rendering attachment, not the Dart session.
    @Override protected void onStop() {
        super.onStop();
        if (!OverlayService.isReady(this) || overlayEngine == null) return;
        FlutterView original = findViewById(FLUTTER_VIEW_ID);
        if (original == null) {
            OverlayService.hideFor(this);
            return;
        }
        original.detachFromFlutterEngine();
        activityViewDetached = true;
        if (!OverlayService.attachFor(this, overlayEngine)) {
            OverlayService.hideFor(this);
        }
    }

    @Override protected void onStart() {
        super.onStart();
        if (!activityViewDetached) return;
        OverlayService.hideFor(this);
        FlutterView original = findViewById(FLUTTER_VIEW_ID);
        if (original != null && overlayEngine != null) {
            original.attachToFlutterEngine(overlayEngine);
            Log.i("TP_OVERLAY", "event=activity_renderer_restored");
        }
        activityViewDetached = false;
    }

    // Only background the Activity once foreground service protection exists.
    void overlayServiceReady() {
        if (!activityResumed || isFinishing() || isDestroyed() || !moveTaskToBack(true)) {
            OverlayService.hideFor(this);
        }
    }

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        MethodChannel channel = new MethodChannel(
            engine.getDartExecutor().getBinaryMessenger(), "auto_teleprompter/overlay");
        overlayEngine = engine;
        overlayChannel = channel;
        OverlayService.setHost(this, channel);
        channel.setMethodCallHandler((call, result) -> {
            Intent service = new Intent(this, OverlayService.class);
            if ("capabilities".equals(call.method)) {
                java.util.Map<String, Boolean> capabilities = new java.util.HashMap<>();
                capabilities.put("overlay", supportsOverlay());
                capabilities.put("activityVisible", activityResumed);
                result.success(capabilities);
            } else if ("requestStop".equals(call.method)) {
                result.success(OverlayService.requestStopFor(this));
            } else if ("failClosed".equals(call.method)) {
                Log.e("TP_OVERLAY", "event=fail_closed|reason=audio_release_unconfirmed");
                android.os.Process.killProcess(android.os.Process.myPid());
            } else if ("start".equals(call.method)) {
                if (!supportsOverlay() || !activityResumed) {
                    result.success(false);
                    return;
                }
                if (!Settings.canDrawOverlays(this)) {
                    startActivity(new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                        Uri.parse("package:" + getPackageName())));
                    result.success(false);
                    return;
                }
                try {
                    service.putExtra(OverlayService.EXTRA_LANGUAGE, "fr".equals(call.arguments) ? "fr" : "en");
                    startForegroundService(service);
                    result.success(true);
                } catch (RuntimeException error) {
                    result.error("OVERLAY_START", error.toString(), null);
                }
            } else {
                result.notImplemented();
            }
        });
    }

    @Override
    public void cleanUpFlutterEngine(@NonNull FlutterEngine engine) {
        OverlayService.hideFor(this);
        stopService(new Intent(this, OverlayService.class));
        OverlayService.clearHost(this);
        if (overlayChannel != null) {
            overlayChannel.setMethodCallHandler(null);
            overlayChannel = null;
        }
        overlayEngine = null;
        super.cleanUpFlutterEngine(engine);
    }
}
