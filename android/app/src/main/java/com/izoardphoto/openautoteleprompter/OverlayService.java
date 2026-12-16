package com.izoardphoto.openautoteleprompter;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.pm.ServiceInfo;
import android.content.res.Configuration;
import java.util.Locale;
import android.graphics.Color;
import android.graphics.Insets;
import android.graphics.Rect;
import android.content.res.ColorStateList;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.RippleDrawable;
import android.graphics.drawable.Icon;
import android.graphics.PixelFormat;
import android.hardware.display.DisplayManager;
import android.os.Build;
import android.os.IBinder;
import android.os.Handler;
import android.os.Looper;
import android.Manifest;
import android.content.pm.PackageManager;
import android.provider.Settings;
import android.util.Log;
import android.view.Gravity;
import android.view.ViewConfiguration;
import android.view.WindowInsets;
import android.view.Display;
import android.view.WindowManager;
import android.view.ViewGroup;
import android.widget.ImageButton;
import android.widget.ImageView;
import android.widget.FrameLayout;
import androidx.core.content.ContextCompat;
import io.flutter.embedding.android.FlutterView;
import io.flutter.embedding.android.FlutterTextureView;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.embedding.engine.renderer.FlutterUiDisplayListener;
import io.flutter.plugin.common.MethodChannel;

/** Issue 42: full-screen transparent presentation using the existing engine. */
public class OverlayService extends Service {
    private static final String TAG = "TP_OVERLAY";
    // Retain the existing channel ID to preserve Android notification preferences.
    private static final String CHANNEL = "overlay_test";
    static final String EXTRA_LANGUAGE = "overlay.language";
    private Context textContext;

    private String label(int resource) {
        return (textContext == null ? this : textContext).getString(resource);
    }
    private static final String STOP = "overlay.stop";
    private static MethodChannel flutterChannel;
    private static MainActivity host;
    private static OverlayService running;
    private Context overlayContext;
    private WindowManager windows;
    private OverlayOrientationLayout panel;
    private OverlayOrientation orientation;
    private FlutterView flutterView;
    private boolean attached;
    private boolean receiverRegistered;
    private enum Phase { NEW, READY, VISIBLE, COLLAPSING, COMPACT, EXPANDING, STOPPING }
    private Phase phase = Phase.NEW;
    private boolean shutdownAcknowledged;
    private boolean sessionDisposing;
    private static final long TRANSITION_TIMEOUT_MS = 10000;
    private final Handler handler = new Handler(Looper.getMainLooper());
    private final Runnable transitionTimeout = () -> {
        Log.w(TAG, "event=transition_timeout|phase=" + phase);
        if (phase == Phase.STOPPING) {
            failClosed("shutdown_timeout");
        } else {
            requestHide();
        }
    };
    private final Runnable permissionCheck = new Runnable() {
        @Override public void run() {
            if (phase == Phase.STOPPING) return;
            if (!permissionsAvailable()) {
                Log.w(TAG, "event=permission_lost");
                requestHide();
                return;
            }
            handler.postDelayed(this, 1000);
        }
    };

    private boolean permissionsAvailable() {
        return Settings.canDrawOverlays(this) &&
            checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED;
    }

    private void enterPhase(Phase next) {
        handler.removeCallbacks(transitionTimeout);
        phase = next;
        if (next == Phase.READY || next == Phase.COLLAPSING ||
            next == Phase.EXPANDING || next == Phase.STOPPING) {
            handler.postDelayed(transitionTimeout, TRANSITION_TIMEOUT_MS);
        }
    }
    private boolean rendererAttached;
    private FlutterEngine sessionEngine;
    private ImageButton restoreButton;
    private CompactRestoreGesture restoreGesture;
    // Fractions in the physical reading orientation, not Android's rotation.
    private float compactX = 1f;
    private float compactY = 0f;
    private boolean compactPositionChosen;
    private boolean compact;

    static void setHost(MainActivity activity, MethodChannel channel) {
        host = activity;
        flutterChannel = channel;
    }

    static void clearHost(MainActivity activity) {
        if (host == activity) {
            host = null;
            flutterChannel = null;
        }
    }

    static boolean isReady(MainActivity activity) {
        return host == activity && running != null && running.phase == Phase.READY;
    }

    static boolean attachFor(MainActivity activity, FlutterEngine engine) {
        if (!isReady(activity) || !running.attachRenderer(engine)) return false;
        running.enterPhase(Phase.VISIBLE);
        if (flutterChannel != null) flutterChannel.invokeMethod("activated", null);
        return true;
    }

    static void hideFor(MainActivity activity) {
        requestStopFor(activity);
    }

    static boolean requestCollapseFor(MainActivity activity) {
        if (host != activity || running == null ||
            running.phase != Phase.VISIBLE || !running.rendererAttached) {
            return false;
        }
        running.collapse();
        return true;
    }

    static boolean requestReturnFor(MainActivity activity) {
        if (host != activity || running == null ||
            running.phase != Phase.VISIBLE || !running.rendererAttached) {
            return false;
        }
        try {
            // Request foregrounding while the overlay is still visible.
            // MainActivity.onStart restores the existing renderer; the same
            // acknowledged shutdown path releases audio before normal resumption.
            activity.startActivity(new Intent(activity, MainActivity.class)
                .addFlags(Intent.FLAG_ACTIVITY_REORDER_TO_FRONT |
                    Intent.FLAG_ACTIVITY_SINGLE_TOP));
            running.requestHide();
            return true;
        } catch (RuntimeException error) {
            Log.e(TAG, "event=return_request_failed");
            Log.d(TAG, "event=return_request_failed", error);
            return false;
        }
    }

    static boolean requestStopFor(MainActivity activity) {
        if (host != activity || running == null) return false;
        running.requestHide();
        return true;
    }

    static boolean hasSession() {
        return running != null;
    }

    // Widget disposal cannot keep a UI method handler alive: the next script
    // may own that channel. Use explicit acknowledgements from the disposing
    // session instead, retaining the native shutdown watchdog.
    static boolean beginSessionDisposalFor(MainActivity activity) {
        if (host != activity) return false;
        if (running == null) {
            // Cancel a foreground service start that has not been delivered.
            activity.stopService(new Intent(activity, OverlayService.class));
            return false;
        }
        running.sessionDisposing = true;
        running.beginShutdown();
        return true;
    }

    static void completeSessionDisposalFor(MainActivity activity, boolean released) {
        if (host != activity || running == null || !running.sessionDisposing) return;
        if (released) running.acknowledgeShutdown();
        else running.failClosed("session_disposal_release_unconfirmed");
    }

    // Engine teardown cannot wait for a Dart reply. If the overlay still
    // owns an unacknowledged session, fail closed rather than destroy its
    // watchdog and foreground protection while capture may still be active.
    static void engineCleaningUp(MainActivity activity) {
        if (host != activity) return;
        if (running != null) {
            if (running.phase == Phase.COMPACT) {
                // COMPACT is reached only after the hidden acknowledgement.
                // Disable restoration synchronously before destroying the engine.
                running.beginShutdown();
                running.acknowledgeShutdown();
                Log.i(TAG, "event=engine_cleanup_from_compact");
            } else if (!running.shutdownAcknowledged) {
                running.failClosed("engine_destroyed_before_release");
                return;
            }
        }
        activity.stopService(new Intent(activity, OverlayService.class));
    }

    private final BroadcastReceiver screenReceiver = new BroadcastReceiver() {
        @Override public void onReceive(Context context, Intent intent) {
            if (Intent.ACTION_SCREEN_OFF.equals(intent.getAction())) requestHide();
        }
    };

    @Override public IBinder onBind(Intent intent) { return null; }

    @Override public int onStartCommand(Intent intent, int flags, int startId) {
        if (intent != null && STOP.equals(intent.getAction())) {
            if (phase == Phase.NEW) stopSelf();
            else requestHide();
            return START_NOT_STICKY;
        }
        if (phase != Phase.NEW) return START_NOT_STICKY;
        if (host == null) {
            stopSelf();
            return START_NOT_STICKY;
        }
        running = this;
        try {
            String language = intent == null ? "en" : intent.getStringExtra(EXTRA_LANGUAGE);
            Configuration configuration = new Configuration(getResources().getConfiguration());
            configuration.setLocale(Locale.forLanguageTag("fr".equals(language) ? "fr" : "en"));
            textContext = createConfigurationContext(configuration);
            NotificationManager manager = getSystemService(NotificationManager.class);
            manager.createNotificationChannel(new NotificationChannel(CHANNEL,
                label(R.string.overlay_channel_name), NotificationManager.IMPORTANCE_LOW));
            PendingIntent stop = PendingIntent.getService(this, 1,
                new Intent(this, OverlayService.class).setAction(STOP),
                PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
            Notification notification = new Notification.Builder(this, CHANNEL)
                .setSmallIcon(R.drawable.ic_notification)
                .setLargeIcon(Icon.createWithResource(this, R.mipmap.ic_launcher))
                .setColor(Color.rgb(8, 240, 244))
                .setContentTitle(label(R.string.overlay_title))
                .setContentText(label(R.string.overlay_session_active))
                .setOngoing(true)
                .addAction(new Notification.Action.Builder(
                    Icon.createWithResource(this, android.R.drawable.ic_menu_close_clear_cancel),
                    label(R.string.overlay_stop), stop).build())
                .build();
            if (Build.VERSION.SDK_INT < 30) {
                stopSelf();
                return START_NOT_STICKY;
            }
            startForeground(42, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE);
            if (!permissionsAvailable()) {
                requestHide();
                return START_NOT_STICKY;
            }
            ContextCompat.registerReceiver(this, screenReceiver,
                new IntentFilter(Intent.ACTION_SCREEN_OFF), ContextCompat.RECEIVER_NOT_EXPORTED);
            receiverRegistered = true;
            // Use a display-associated window context rather than the stopped
            // Activity or an application-wide service configuration.
            DisplayManager displays = getSystemService(DisplayManager.class);
            Display display = displays.getDisplay(Display.DEFAULT_DISPLAY);
            if (display == null) throw new IllegalStateException("No primary display");
            overlayContext = createDisplayContext(display).createWindowContext(
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY, null);
            windows = overlayContext.getSystemService(WindowManager.class);
            OrientationDiagnostics.log("overlay_context", "created", overlayContext, null);
            orientation = new OverlayOrientation(overlayContext, display, () -> {
                if (panel != null) panel.setQuarterTurns(orientation.quarterTurns());
                updateCompactOrientation();
            });
            orientation.start();
            enterPhase(Phase.READY);
            handler.post(permissionCheck);
            Log.i(TAG, "event=service_ready");
            if (host == null) {
                requestHide();
            } else {
                host.overlayServiceReady();
            }
        } catch (RuntimeException error) {
            Log.e(TAG, "event=start_failed");
            Log.d(TAG, "event=start_failed", error);
            requestHide();
        }
        return START_NOT_STICKY;
    }

    @Override public void onConfigurationChanged(Configuration configuration) {
        super.onConfigurationChanged(configuration);
        OrientationDiagnostics.log("overlay_service", "configuration_changed", this, panel);
        updateCompactOrientation();
        if (flutterView != null) {
            OrientationDiagnostics.log("overlay_flutter", "service_configuration_changed",
                flutterView.getContext(), flutterView);
        }
    }

    private boolean attachRenderer(FlutterEngine existingEngine) {
        if (!permissionsAvailable()) return false;
        if (attached) return true;
        try {
            sessionEngine = existingEngine;
            panel = new OverlayOrientationLayout(overlayContext);
            panel.setQuarterTurns(orientation.quarterTurns());
            panel.setBackgroundColor(Color.TRANSPARENT);
            FlutterTextureView texture = new FlutterTextureView(overlayContext);
            texture.setOpaque(false);
            panel.observeTexture(texture);
            flutterView = new FlutterView(overlayContext, texture) {
                @Override protected void onConfigurationChanged(Configuration configuration) {
                    super.onConfigurationChanged(configuration);
                    OrientationDiagnostics.log("overlay_flutter", "configuration_changed",
                        getContext(), this);
                }

                @Override protected void onSizeChanged(int w, int h, int oldw, int oldh) {
                    super.onSizeChanged(w, h, oldw, oldh);
                    OrientationDiagnostics.log("overlay_flutter", "size_changed",
                        getContext(), this);
                }
            };
            panel.addOnLayoutChangeListener((view, left, top, right, bottom,
                oldLeft, oldTop, oldRight, oldBottom) -> {
                if (right - left != oldRight - oldLeft || bottom - top != oldBottom - oldTop) {
                    OrientationDiagnostics.log("overlay_window", "layout", view.getContext(), view);
                }
            });
            flutterView.addOnFirstFrameRenderedListener(new FlutterUiDisplayListener() {
                @Override public void onFlutterUiDisplayed() {
                    Log.i(TAG, "event=first_flutter_frame");
                    OrientationDiagnostics.log("overlay_flutter", "first_frame",
                        overlayContext, flutterView);
                }
                @Override public void onFlutterUiNoLongerDisplayed() {}
            });
            panel.content().addView(flutterView, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
            WindowManager.LayoutParams params = new WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT, WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE |
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON,
                PixelFormat.TRANSLUCENT);
            OrientationDiagnostics.log("overlay_service", "before_add_window", this, panel);
            OrientationDiagnostics.log("overlay_flutter", "before_add_window", overlayContext, flutterView);
            windows.addView(panel, params);
            attached = true;
            // Mark ownership before attachment so partial failures are cleaned up.
            rendererAttached = true;
            flutterView.attachToFlutterEngine(existingEngine);
            // The Activity is stopped, but the separate presentation is visible.
            // Flutter's inactive (no focus) state still permits frames.
            existingEngine.getLifecycleChannel().appIsResumed();
            Log.i(TAG, "event=flutter_attached");
            return true;
        } catch (RuntimeException error) {
            Log.e(TAG, "event=renderer_attach_failed");
            Log.d(TAG, "event=renderer_attach_failed", error);
            detachRenderer();
            return false;
        }
    }

    private void detachRenderer() {
        if (rendererAttached) {
            rendererAttached = false;
            try {
                flutterView.detachFromFlutterEngine();
                if (sessionEngine != null) sessionEngine.getLifecycleChannel().appIsPaused();
            } catch (RuntimeException error) {
                Log.e(TAG, "event=renderer_detach_failed");
                Log.d(TAG, "event=renderer_detach_failed", error);
            }
        }
        if (attached) {
            attached = false;
            try {
                windows.removeViewImmediate(panel);
            } catch (RuntimeException error) {
                Log.e(TAG, "event=window_remove_failed");
                Log.d(TAG, "event=window_remove_failed", error);
            }
        }
        flutterView = null;
        panel = null;
    }

    // Keep the service that was started with a visible Activity, but release
    // actual microphone capture while only the compact control is visible.
    private void collapse() {
        if (phase != Phase.VISIBLE || !rendererAttached) return;
        enterPhase(Phase.COLLAPSING);
        detachRenderer();
        try {
            restoreButton = new ImageButton(overlayContext);
            restoreButton.setImageResource(R.mipmap.ic_launcher);
            restoreButton.setImageTintList(null);
            restoreButton.setScaleType(ImageView.ScaleType.FIT_CENTER);
            GradientDrawable background = new GradientDrawable();
            background.setColor(0xff303030);
            background.setCornerRadius(dp(12));
            restoreButton.setBackground(new RippleDrawable(
                ColorStateList.valueOf(0x40ffffff), background, null));
            restoreButton.setPadding(0, 0, 0, 0);
            restoreButton.setContentDescription(label(R.string.overlay_restore_description));
            restoreButton.setEnabled(false);
            restoreButton.setImageAlpha(153);
            restoreButton.setOnClickListener(v -> expand());
            restoreGesture = new CompactRestoreGesture(restoreButton, handler,
                ViewConfiguration.get(overlayContext).getScaledTouchSlop(),
                (dx, dy) -> moveCompact(dx, dy));
            restoreButton.setOnTouchListener(restoreGesture);
            WindowManager.LayoutParams params = new WindowManager.LayoutParams(
                dp(56), dp(56), WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE |
                    WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
                PixelFormat.TRANSLUCENT);
            params.setFitInsetsTypes(WindowInsets.Type.systemBars() |
                WindowInsets.Type.displayCutout());
            params.setFitInsetsIgnoringVisibility(true);
            positionCompact(params);
            restoreButton.setRotation(orientation.quarterTurns() * 90f);
            windows.addView(restoreButton, params);
            compact = true;
            if (flutterChannel == null) {
                requestHide();
                return;
            }
            flutterChannel.invokeMethod("hidden", null, new MethodChannel.Result() {
                @Override public void success(Object result) {
                    if (phase != Phase.COLLAPSING || !compact) return;
                    if (!Boolean.TRUE.equals(result)) {
                        requestHide();
                        return;
                    }
                    enterPhase(Phase.COMPACT);
                    restoreButton.setEnabled(true);
                    restoreButton.setImageAlpha(255);
                    updateNotification(false);
                    Log.i(TAG, "event=compact_ready");
                }
                @Override public void error(String code, String message, Object details) {
                    requestHide();
                }
                @Override public void notImplemented() { requestHide(); }
            });
        } catch (RuntimeException error) {
            Log.e(TAG, "event=collapse_failed");
            Log.d(TAG, "event=collapse_failed", error);
            requestHide();
        }
    }

    // WindowManager positions a TOP|LEFT window relative to its fitted
    // display area. Use the same inset policy for our travel limits.
    private Rect compactTravel(WindowManager.LayoutParams params) {
        android.view.WindowMetrics metrics = windows.getCurrentWindowMetrics();
        Rect bounds = metrics.getBounds();
        Insets insets = metrics.getWindowInsets().getInsetsIgnoringVisibility(
            WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());
        return new Rect(0, 0,
            Math.max(0, bounds.width() - insets.left - insets.right - params.width),
            Math.max(0, bounds.height() - insets.top - insets.bottom - params.height));
    }

    private static float unit(float value) {
        return Math.max(0f, Math.min(1f, value));
    }

    private void positionCompact(WindowManager.LayoutParams params) {
        Rect travel = compactTravel(params);
        float x = compactX;
        float y = compactY;
        if (!compactPositionChosen) {
            int physicalHeight = orientation.quarterTurns() % 2 == 0
                ? travel.height() : travel.width();
            y = physicalHeight == 0 ? 0f : unit((float) dp(48) / physicalHeight);
        }
        float[] position = CompactRestorePosition.toWindow(x, y, orientation.quarterTurns());
        params.gravity = Gravity.TOP | Gravity.LEFT;
        params.x = Math.round(position[0] * travel.width());
        params.y = Math.round(position[1] * travel.height());
    }

    private void moveCompact(float dx, float dy) {
        if (phase != Phase.COMPACT || !compact || restoreButton == null) return;
        WindowManager.LayoutParams params =
            (WindowManager.LayoutParams) restoreButton.getLayoutParams();
        Rect travel = compactTravel(params);
        params.x = Math.max(0, Math.min(travel.width(), Math.round(params.x + dx)));
        params.y = Math.max(0, Math.min(travel.height(), Math.round(params.y + dy)));
        float x = travel.width() == 0 ? 0f : (float) params.x / travel.width();
        float y = travel.height() == 0 ? 0f : (float) params.y / travel.height();
        float[] position = CompactRestorePosition.fromWindow(x, y, orientation.quarterTurns());
        compactX = position[0];
        compactY = position[1];
        compactPositionChosen = true;
        try {
            windows.updateViewLayout(restoreButton, params);
        } catch (RuntimeException error) {
            Log.e(TAG, "event=compact_move_failed");
            Log.d(TAG, "event=compact_move_failed", error);
            requestHide();
        }
    }

    private void updateCompactOrientation() {
        if (!compact || restoreButton == null) return;
        if (restoreGesture != null) restoreGesture.cancel();
        WindowManager.LayoutParams params =
            (WindowManager.LayoutParams) restoreButton.getLayoutParams();
        positionCompact(params);
        restoreButton.setRotation(orientation.quarterTurns() * 90f);
        try {
            windows.updateViewLayout(restoreButton, params);
        } catch (RuntimeException error) {
            Log.e(TAG, "event=compact_orientation_failed");
            Log.d(TAG, "event=compact_orientation_failed", error);
            requestHide();
        }
    }

    private void stopOrientation() {
        if (orientation != null) {
            orientation.stop();
            orientation = null;
        }
    }

    private void removeCompact() {
        if (restoreGesture != null) {
            restoreGesture.cancel();
            restoreGesture = null;
        }
        if (compact) {
            compact = false;
            try {
                windows.removeViewImmediate(restoreButton);
            } catch (RuntimeException error) {
                Log.e(TAG, "event=compact_remove_failed");
                Log.d(TAG, "event=compact_remove_failed", error);
            }
        }
        restoreButton = null;
    }

    private void expand() {
        if (phase != Phase.COMPACT || !compact || sessionEngine == null || host == null) return;
        enterPhase(Phase.EXPANDING);
        removeCompact();
        if (!attachRenderer(sessionEngine) || flutterChannel == null) {
            requestHide();
            return;
        }
        flutterChannel.invokeMethod("restored", null, new MethodChannel.Result() {
            @Override public void success(Object result) {
                if (phase != Phase.EXPANDING) return;
                enterPhase(Phase.VISIBLE);
                updateNotification(Boolean.TRUE.equals(result));
                Log.i(TAG, "event=restored");
            }
            @Override public void error(String code, String message, Object details) {
                requestHide();
            }
            @Override public void notImplemented() { requestHide(); }
        });
    }

    private void updateNotification(boolean presenting) {
        PendingIntent stop = PendingIntent.getService(this, 1,
            new Intent(this, OverlayService.class).setAction(STOP),
            PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
        Notification notification = new Notification.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setLargeIcon(Icon.createWithResource(this, R.mipmap.ic_launcher))
            .setColor(Color.rgb(8, 240, 244))
            .setContentTitle(label(R.string.overlay_title))
            .setContentText(label(presenting ? R.string.overlay_session_active : R.string.overlay_microphone_paused))
            .setOngoing(true)
            .addAction(new Notification.Action.Builder(
                    Icon.createWithResource(this, android.R.drawable.ic_menu_close_clear_cancel),
                    label(R.string.overlay_stop), stop).build())
            .build();
        getSystemService(NotificationManager.class).notify(42, notification);
    }

    // A missing shutdown acknowledgement means we cannot establish that the
    // recorder has released its native microphone. Terminate only our own
    // process as a last resort; the OS then releases its audio resources.
    private void failClosed(String reason) {
        Log.e(TAG, "event=fail_closed|reason=" + reason);
        android.os.Process.killProcess(android.os.Process.myPid());
    }

    private void beginShutdown() {
        if (phase == Phase.STOPPING) return;
        enterPhase(Phase.STOPPING);
        stopOrientation();
        handler.removeCallbacks(permissionCheck);
        removeCompact();
        detachRenderer();
        Log.i(TAG, "event=hidden");
    }

    private void acknowledgeShutdown() {
        shutdownAcknowledged = true;
        handler.removeCallbacks(transitionTimeout);
        Log.i(TAG, "event=shutdown_acknowledged");
        stopSelf();
    }

    private void requestHide() {
        if (phase == Phase.STOPPING) return;
        beginShutdown();
        // Ask Dart to stop audio before releasing foreground-service protection.
        if (flutterChannel != null) {
            flutterChannel.invokeMethod("stopped", null, new MethodChannel.Result() {
                @Override public void success(Object result) {
                    if (sessionDisposing) return;
                    if (Boolean.TRUE.equals(result)) acknowledgeShutdown();
                    else failClosed("shutdown_not_acknowledged");
                }
                @Override public void error(String code, String message, Object details) {
                    if (sessionDisposing) return;
                    Log.e(TAG, "event=stop_failed");
                    Log.d(TAG, "event=stop_failed_detail|code=" + code);
                    failClosed("shutdown_error");
                }
                @Override public void notImplemented() {
                    if (!sessionDisposing) failClosed("shutdown_not_implemented");
                }
            });
        } else {
            failClosed("shutdown_channel_missing");
        }
    }

    private int dp(int value) {
        return Math.round(value * overlayContext.getResources().getDisplayMetrics().density);
    }

    @Override public void onTaskRemoved(Intent rootIntent) {
        requestHide();
        super.onTaskRemoved(rootIntent);
    }

    @Override public void onDestroy() {
        if (running == this && !shutdownAcknowledged) {
            failClosed("service_destroyed_before_release");
            return;
        }
        handler.removeCallbacksAndMessages(null);
        stopOrientation();
        removeCompact();
        detachRenderer();
        sessionEngine = null;
        if (receiverRegistered) {
            receiverRegistered = false;
            try {
                unregisterReceiver(screenReceiver);
            } catch (IllegalArgumentException error) {
                Log.w(TAG, "event=receiver_unregister_failed");
                Log.d(TAG, "event=receiver_unregister_failed", error);
            }
        }
        if (running == this) running = null;
        textContext = null;
        windows = null;
        overlayContext = null;
        stopForeground(STOP_FOREGROUND_REMOVE);
        Log.i(TAG, "event=stopped");
        super.onDestroy();
    }
}
