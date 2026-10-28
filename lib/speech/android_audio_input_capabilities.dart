import 'dart:io';

import 'package:flutter/services.dart';

// ============================================================================
// AndroidAudioInputCapabilities
// ============================================================================
//
// Purpose:
//   Retrieves Android AudioDeviceInfo capabilities for one recording input.
//
//   The device ID is the same platform ID exposed by package:record through
//   InputDevice.id. Android-specific discovery is kept out of the speech engine
//   so the recognizer remains platform-neutral apart from choosing whether to
//   request these capabilities.
//
// ============================================================================
class AndroidAudioInputCapabilities {
  static const MethodChannel _channel = MethodChannel(
    'com.izoardphoto.auto_teleprompter/audio_input_capabilities',
  );

  // ==========================================================================
  // getDevice
  // ==========================================================================
  //
  // Purpose:
  //   Returns capabilities for the Android input device with the supplied
  //   platform ID, or null when the device cannot be found.
  //
  // ==========================================================================
  Future<AndroidAudioInputDeviceCapabilities?> getDevice(
    String deviceId,
  ) async {
    if (!Platform.isAndroid) {
      return null;
    }

    final result = await _channel.invokeMapMethod<String, dynamic>(
      'getInputDeviceCapabilities',
      <String, dynamic>{'deviceId': deviceId},
    );

    if (result == null) {
      return null;
    }

    return AndroidAudioInputDeviceCapabilities.fromMap(result);
  }
}

// ============================================================================
// AndroidAudioInputDeviceCapabilities
// ============================================================================
//
// Purpose:
//   Immutable subset of Android AudioDeviceInfo data needed by microphone
//   capture configuration.
//
// ============================================================================
class AndroidAudioInputDeviceCapabilities {
  const AndroidAudioInputDeviceCapabilities({
    required this.id,
    required this.productName,
    required this.deviceType,
    required this.channelCounts,
    required this.sampleRates,
  });

  final int id;
  final String productName;
  final int deviceType;
  final List<int> channelCounts;
  final List<int> sampleRates;

  factory AndroidAudioInputDeviceCapabilities.fromMap(
    Map<String, dynamic> map,
  ) {
    return AndroidAudioInputDeviceCapabilities(
      id: (map['id'] as num?)?.toInt() ?? -1,
      productName: map['productName'] as String? ?? '',
      deviceType: (map['deviceType'] as num?)?.toInt() ?? 0,
      channelCounts: _readIntList(map['channelCounts']),
      sampleRates: _readIntList(map['sampleRates']),
    );
  }

  static List<int> _readIntList(Object? value) {
    if (value is! List) {
      return const <int>[];
    }

    final values =
        value
            .whereType<num>()
            .map((number) => number.toInt())
            .where((number) => number > 0)
            .toSet()
            .toList()
          ..sort();

    return values;
  }
}
