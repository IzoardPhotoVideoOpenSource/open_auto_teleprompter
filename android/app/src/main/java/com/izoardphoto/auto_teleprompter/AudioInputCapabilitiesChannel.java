package com.izoardphoto.auto_teleprompter;

import android.content.Context;
import android.media.AudioDeviceInfo;
import android.media.AudioManager;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

// ============================================================================
// AudioInputCapabilitiesChannel
// ============================================================================
//
// Purpose:
//   Exposes Android AudioDeviceInfo recording-input capabilities to Dart.
//
//   package:record exposes the Android AudioDeviceInfo ID through InputDevice.id
//   but does not currently expose channel-count capabilities. This channel lets
//   Dart query the exact Android device selected by record.
//
// ============================================================================
final class AudioInputCapabilitiesChannel {
    private static final String CHANNEL_NAME =
            "com.izoardphoto.auto_teleprompter/audio_input_capabilities";

    private AudioInputCapabilitiesChannel() {
    }

    static void register(Context context, FlutterEngine flutterEngine) {
        new MethodChannel(
                flutterEngine.getDartExecutor().getBinaryMessenger(),
                CHANNEL_NAME
        ).setMethodCallHandler((call, result) -> {
            if (!"getInputDeviceCapabilities".equals(call.method)) {
                result.notImplemented();
                return;
            }

            final String deviceId = call.argument("deviceId");

            if (deviceId == null) {
                result.error(
                        "missing_device_id",
                        "A recording input device ID is required.",
                        null
                );
                return;
            }

            final Integer parsedDeviceId = parseDeviceId(deviceId);

            if (parsedDeviceId == null) {
                result.error(
                        "invalid_device_id",
                        "The recording input device ID is not an integer: " + deviceId,
                        null
                );
                return;
            }

            final Map<String, Object> capabilities =
                    getInputDeviceCapabilities(context, parsedDeviceId);

            result.success(capabilities);
        });
    }

    private static Integer parseDeviceId(String deviceId) {
        try {
            return Integer.valueOf(deviceId);
        } catch (NumberFormatException error) {
            return null;
        }
    }

    private static Map<String, Object> getInputDeviceCapabilities(
            Context context,
            int deviceId
    ) {
        final AudioManager audioManager =
                (AudioManager) context.getSystemService(Context.AUDIO_SERVICE);

        if (audioManager == null) {
            return null;
        }

        final AudioDeviceInfo[] inputDevices =
                audioManager.getDevices(AudioManager.GET_DEVICES_INPUTS);

        for (AudioDeviceInfo device : inputDevices) {
            if (device.getId() != deviceId) {
                continue;
            }

            final Map<String, Object> values = new HashMap<>();

            values.put("id", device.getId());
            values.put("productName", device.getProductName().toString());
            values.put("deviceType", device.getType());
            values.put("channelCounts", collectChannelCounts(device));
            values.put("sampleRates", toIntegerList(device.getSampleRates()));

            return values;
        }

        return null;
    }

    private static List<Integer> collectChannelCounts(AudioDeviceInfo device) {
        final Set<Integer> counts = new LinkedHashSet<>();

        addPositiveValues(counts, device.getChannelCounts());
        addMaskChannelCounts(counts, device.getChannelMasks());
        addMaskChannelCounts(counts, device.getChannelIndexMasks());

        final List<Integer> sortedCounts = new ArrayList<>(counts);
        Collections.sort(sortedCounts);

        return sortedCounts;
    }

    private static void addPositiveValues(Set<Integer> values, int[] candidates) {
        for (int candidate : candidates) {
            if (candidate > 0) {
                values.add(candidate);
            }
        }
    }

    private static void addMaskChannelCounts(Set<Integer> values, int[] masks) {
        for (int mask : masks) {
            final int channelCount = Integer.bitCount(mask);

            if (channelCount > 0) {
                values.add(channelCount);
            }
        }
    }

    private static List<Integer> toIntegerList(int[] values) {
        final List<Integer> result = new ArrayList<>(values.length);

        for (int value : values) {
            if (value > 0) {
                result.add(value);
            }
        }

        Collections.sort(result);

        return result;
    }
}
