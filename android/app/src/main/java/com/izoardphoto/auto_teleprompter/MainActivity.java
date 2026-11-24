package com.izoardphoto.auto_teleprompter;

import android.app.PictureInPictureParams;
import android.content.pm.PackageManager;
import android.content.res.Configuration;
import android.os.Build;
import android.util.Rational;
import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private MethodChannel pipChannel;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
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
                        result.success(enterPictureInPictureMode(
                            new PictureInPictureParams.Builder()
                                .setAspectRatio(new Rational(16, 9))
                                .build()
                        ));
                    } catch (IllegalStateException | IllegalArgumentException error) {
                        result.error("PIP_ENTRY_FAILED", error.getMessage(), null);
                    }
                    break;
                default:
                    result.notImplemented();
            }
        });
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
        if (pipChannel != null) {
            pipChannel.setMethodCallHandler(null);
            pipChannel = null;
        }
        super.cleanUpFlutterEngine(flutterEngine);
    }
}
