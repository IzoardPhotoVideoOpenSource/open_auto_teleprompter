package com.izoardphoto.auto_teleprompter;

import android.app.PendingIntent;
import android.app.PictureInPictureParams;
import android.app.RemoteAction;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.pm.PackageManager;
import android.content.res.Configuration;
import android.graphics.drawable.Icon;
import android.os.Build;
import android.util.Rational;
import androidx.annotation.NonNull;
import androidx.core.content.ContextCompat;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;
import java.util.Arrays;

public class MainActivity extends FlutterActivity {
    private static final String PIP_ACTION = "com.izoardphoto.auto_teleprompter.PIP_ACTION";
    private static final String PIP_PREFERENCES = "pip_preferences";
    private static final String RATIO_KEY = "aspect_ratio_index";
    private MethodChannel pipChannel;
    private boolean pipReceiverRegistered = false;
    private int ratioIndex = 0;

    private final BroadcastReceiver pipReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            if (!PIP_ACTION.equals(intent.getAction()) || !supportsPip()
                    || !isInPictureInPictureMode()) return;
            String action = intent.getStringExtra("action");
            if ("ratio".equals(action)) {
                int previous = ratioIndex;
                ratioIndex = (ratioIndex + 1) % 3;
                try {
                    setPictureInPictureParams(pipParams());
                    getSharedPreferences(PIP_PREFERENCES, MODE_PRIVATE)
                        .edit().putInt(RATIO_KEY, ratioIndex).apply();
                    if (pipChannel != null) {
                        pipChannel.invokeMethod("ratioChanged", ratioIndex);
                    }
                } catch (IllegalStateException | IllegalArgumentException error) {
                    ratioIndex = previous;
                    android.util.Log.w("TP_PIP", "Aspect ratio change failed", error);
                }
            } else if (pipChannel != null && ("back".equals(action) || "forward".equals(action))) {
                pipChannel.invokeMethod("seek", "back".equals(action) ? -1 : 1);
            }
        }
    };

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        ratioIndex = getSharedPreferences(PIP_PREFERENCES, MODE_PRIVATE)
            .getInt(RATIO_KEY, 0);
        if (ratioIndex < 0 || ratioIndex > 2) ratioIndex = 0;
        if (supportsPip()) {
            ContextCompat.registerReceiver(this, pipReceiver,
                new IntentFilter(PIP_ACTION), ContextCompat.RECEIVER_NOT_EXPORTED);
            pipReceiverRegistered = true;
        }
        pipChannel = new MethodChannel(
            flutterEngine.getDartExecutor().getBinaryMessenger(),
            "auto_teleprompter/pip"
        );
        pipChannel.setMethodCallHandler((call, result) -> {
            switch (call.method) {
                case "isSupported":
                    result.success(supportsPip());
                    break;
                case "enter":
                    if (!supportsPip()) {
                        result.success(false);
                        break;
                    }
                    try {
                        result.success(enterPictureInPictureMode(pipParams()));
                    } catch (IllegalStateException | IllegalArgumentException error) {
                        result.error("PIP_ENTRY_FAILED", error.getMessage(), null);
                    }
                    break;
                default:
                    result.notImplemented();
            }
        });
    }

    private RemoteAction pipAction(int requestCode, int icon, String label, String action) {
        Intent intent = new Intent(PIP_ACTION).setPackage(getPackageName())
            .putExtra("action", action);
        PendingIntent pending = PendingIntent.getBroadcast(this, requestCode, intent,
            PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        return new RemoteAction(Icon.createWithResource(this, icon), label, label, pending);
    }

    private PictureInPictureParams pipParams() {
        Rational ratio = ratioIndex == 1 ? new Rational(1, 1)
            : ratioIndex == 2 ? new Rational(9, 16) : new Rational(16, 9);
        return new PictureInPictureParams.Builder()
            .setAspectRatio(ratio)
            .setActions(Arrays.asList(
                pipAction(1, android.R.drawable.ic_media_rew, "Back one line", "back"),
                pipAction(2, android.R.drawable.ic_menu_crop, "Change aspect ratio", "ratio"),
                pipAction(3, android.R.drawable.ic_media_ff, "Forward one line", "forward")
            ))
            .build();
    }

    private boolean supportsPip() {
        return Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
            && getPackageManager().hasSystemFeature(
                PackageManager.FEATURE_PICTURE_IN_PICTURE);
    }

    @Override
    public void onPictureInPictureModeChanged(
        boolean isInPictureInPictureMode, @NonNull Configuration newConfig
    ) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig);
        if (pipChannel != null) {
            pipChannel.invokeMethod("modeChanged", isInPictureInPictureMode);
        }
    }

    @Override
    public void cleanUpFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        if (pipReceiverRegistered) {
            unregisterReceiver(pipReceiver);
            pipReceiverRegistered = false;
        }
        if (pipChannel != null) {
            pipChannel.setMethodCallHandler(null);
            pipChannel = null;
        }
        super.cleanUpFlutterEngine(flutterEngine);
    }
}
