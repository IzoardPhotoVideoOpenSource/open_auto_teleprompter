package com.izoardphoto.openautoteleprompter;

import android.content.Intent;
import android.content.res.Configuration;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.android.FlutterView;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private FlutterEngine overlayEngine;
    private boolean activityViewDetached;
    private boolean activityResumed;
    private MethodChannel overlayChannel;

    private boolean supportsOverlay() {
        return Build.VERSION.SDK_INT >= 30 &&
            !getSystemService(android.app.ActivityManager.class).isLowRamDevice();
    }

    private void reportActivityVisibility(boolean visible) {
        if (overlayChannel != null) overlayChannel.invokeMethod("activityVisible", visible);
        ProductionLog.i("TP_OVERLAY", "event=activity_visibility|visible=" + visible);
    }

    @Override public void onConfigurationChanged(@NonNull Configuration configuration) {
        super.onConfigurationChanged(configuration);
        OrientationDiagnostics.log("activity", "configuration_changed", this,
            findViewById(FLUTTER_VIEW_ID));
    }

    @Override protected void onResume() {
        super.onResume();
        activityResumed = true;
        reportActivityVisibility(true);
        OrientationDiagnostics.log("activity", "resumed", this,
            findViewById(FLUTTER_VIEW_ID));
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
        OrientationDiagnostics.log("activity", "before_overlay_transfer", this, original);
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
            OrientationDiagnostics.log("activity", "renderer_restored", this, original);
            ProductionLog.i("TP_OVERLAY", "event=activity_renderer_restored");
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
            engine.getDartExecutor().getBinaryMessenger(), "com.izoardphoto.openautoteleprompter/overlay");
        overlayEngine = engine;
        overlayChannel = channel;
        // Log actual normal FlutterView bounds when they change, without altering layout.
        getWindow().getDecorView().addOnLayoutChangeListener((view, left, top, right, bottom,
            oldLeft, oldTop, oldRight, oldBottom) -> {
            if (right - left != oldRight - oldLeft || bottom - top != oldBottom - oldTop) {
                OrientationDiagnostics.log("activity", "window_layout", this,
                    findViewById(FLUTTER_VIEW_ID));
            }
        });
        OverlayService.setHost(this, channel);
        channel.setMethodCallHandler((call, result) -> {
            Intent service = new Intent(this, OverlayService.class);
            if ("capabilities".equals(call.method)) {
                java.util.Map<String, Boolean> capabilities = new java.util.HashMap<>();
                capabilities.put("overlay", supportsOverlay());
                capabilities.put("notificationRuntime", Build.VERSION.SDK_INT >= 33);
                capabilities.put("activityVisible", activityResumed);
                result.success(capabilities);
            } else if ("requestHide".equals(call.method)) {
                result.success(OverlayService.requestCollapseFor(this));
            } else if ("requestReturn".equals(call.method)) {
                result.success(OverlayService.requestReturnFor(this));
            } else if ("requestStop".equals(call.method)) {
                result.success(OverlayService.requestStopFor(this));
            } else if ("beginSessionDisposal".equals(call.method)) {
                result.success(OverlayService.beginSessionDisposalFor(this));
            } else if ("completeSessionDisposal".equals(call.method)) {
                OverlayService.completeSessionDisposalFor(this, Boolean.TRUE.equals(call.arguments));
                result.success(null);
            } else if ("failClosed".equals(call.method)) {
                ProductionLog.e("TP_OVERLAY", "event=fail_closed|reason=audio_release_unconfirmed");
                android.os.Process.killProcess(android.os.Process.myPid());
            } else if ("start".equals(call.method)) {
                if (!supportsOverlay() || !activityResumed || OverlayService.hasSession()) {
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
        OverlayService.engineCleaningUp(this);
        OverlayService.clearHost(this);
        if (overlayChannel != null) {
            overlayChannel.setMethodCallHandler(null);
            overlayChannel = null;
        }
        overlayEngine = null;
        super.cleanUpFlutterEngine(engine);
    }
}
