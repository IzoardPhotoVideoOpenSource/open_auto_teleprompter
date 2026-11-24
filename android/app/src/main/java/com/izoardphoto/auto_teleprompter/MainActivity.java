package com.izoardphoto.auto_teleprompter;

import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        MethodChannel channel = new MethodChannel(
            engine.getDartExecutor().getBinaryMessenger(), "auto_teleprompter/overlay");
        OverlayService.setChannel(channel);
        channel.setMethodCallHandler((call, result) -> {
            Intent service = new Intent(this, OverlayService.class);
            if ("stop".equals(call.method)) {
                stopService(service);
                result.success(null);
            } else if ("start".equals(call.method)) {
                if (Build.VERSION.SDK_INT < 26) {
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
        stopService(new Intent(this, OverlayService.class));
        OverlayService.setChannel(null);
        super.cleanUpFlutterEngine(engine);
    }
}
