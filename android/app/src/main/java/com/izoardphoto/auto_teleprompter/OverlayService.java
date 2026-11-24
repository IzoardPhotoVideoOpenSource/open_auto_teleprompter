package com.izoardphoto.auto_teleprompter;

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
import android.graphics.Color;
import android.graphics.PixelFormat;
import android.os.Build;
import android.os.IBinder;
import android.provider.Settings;
import android.util.Log;
import android.view.Gravity;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;
import androidx.core.content.ContextCompat;
import io.flutter.plugin.common.MethodChannel;

/** Issue 42 platform probe. No audio capture or Flutter renderer here. */
public class OverlayService extends Service {
    private static final String TAG = "TP_OVERLAY";
    private static final String CHANNEL = "overlay_test";
    private static final String STOP = "overlay.stop";
    private static MethodChannel flutterChannel;
    private WindowManager windows;
    private LinearLayout panel;
    private boolean attached;
    private boolean receiverRegistered;

    static void setChannel(MethodChannel channel) {
        flutterChannel = channel;
    }

    private final BroadcastReceiver screenReceiver = new BroadcastReceiver() {
        @Override public void onReceive(Context context, Intent intent) {
            if (Intent.ACTION_SCREEN_OFF.equals(intent.getAction())) stopSelf();
        }
    };

    @Override public IBinder onBind(Intent intent) { return null; }

    @Override public int onStartCommand(Intent intent, int flags, int startId) {
        if (intent != null && STOP.equals(intent.getAction())) {
            stopSelf();
            return START_NOT_STICKY;
        }
        if (attached) return START_NOT_STICKY;
        try {
            NotificationManager manager = getSystemService(NotificationManager.class);
            manager.createNotificationChannel(new NotificationChannel(CHANNEL,
                "Teleprompter overlay", NotificationManager.IMPORTANCE_LOW));
            PendingIntent stop = PendingIntent.getService(this, 1,
                new Intent(this, OverlayService.class).setAction(STOP),
                PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
            Notification notification = new Notification.Builder(this, CHANNEL)
                .setSmallIcon(android.R.drawable.ic_btn_speak_now)
                .setContentTitle("Teleprompter overlay test")
                .setContentText("Microphone active for speech following")
                .setOngoing(true)
                .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Stop", stop)
                .build();
            if (Build.VERSION.SDK_INT >= 30) {
                startForeground(42, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE);
            } else {
                startForeground(42, notification);
            }
            if (!Settings.canDrawOverlays(this)) {
                stopSelf();
                return START_NOT_STICKY;
            }
            ContextCompat.registerReceiver(this, screenReceiver,
                new IntentFilter(Intent.ACTION_SCREEN_OFF), ContextCompat.RECEIVER_NOT_EXPORTED);
            receiverRegistered = true;
            windows = getSystemService(WindowManager.class);
            panel = new LinearLayout(this);
            panel.setOrientation(LinearLayout.VERTICAL);
            panel.setPadding(dp(8), dp(4), dp(8), dp(4));
            panel.setBackgroundColor(0x80000000);
            TextView text = new TextView(this);
            text.setText("Teleprompter overlay test");
            text.setTextColor(Color.WHITE);
            text.setTextSize(18);
            panel.addView(text);
            Button close = new Button(this);
            close.setText("Close");
            close.setOnClickListener(v -> stopSelf());
            panel.addView(close);
            WindowManager.LayoutParams params = new WindowManager.LayoutParams(
                dp(240), WindowManager.LayoutParams.WRAP_CONTENT,
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE |
                    WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
                PixelFormat.TRANSLUCENT);
            params.gravity = Gravity.TOP | Gravity.CENTER_HORIZONTAL;
            params.y = dp(48);
            windows.addView(panel, params);
            attached = true;
            Log.i(TAG, "event=attached");
        } catch (RuntimeException error) {
            Log.e(TAG, "event=start_failed", error);
            stopSelf();
        }
        return START_NOT_STICKY;
    }

    private int dp(int value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }

    @Override public void onTaskRemoved(Intent rootIntent) {
        stopSelf();
        super.onTaskRemoved(rootIntent);
    }

    @Override public void onDestroy() {
        if (attached) {
            windows.removeViewImmediate(panel);
            attached = false;
        }
        if (receiverRegistered) unregisterReceiver(screenReceiver);
        if (flutterChannel != null) flutterChannel.invokeMethod("stopped", null);
        stopForeground(STOP_FOREGROUND_REMOVE);
        Log.i(TAG, "event=stopped");
        super.onDestroy();
    }
}
