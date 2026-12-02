import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:logging/logging.dart';
import 'package:record/record.dart';

import '../logging/logging_config.dart';
import 'audio_input.dart';

/// Captures PCM16 using the cross-platform record package.
///
/// The current Android input preference is intentionally preserved. Other
/// platforms retain record's default selection until a user-facing selector
/// is introduced.
class RecordAudioInput implements AudioInput {
  static final Logger _logger = LoggingConfig.createLogger('RecordAudioInput');
  static const int _preferredInputSampleRate = 16000;

  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription<Uint8List>? _subscription;
  StreamSubscription<RecordState>? _stateSubscription;
  StreamSubscription<RecordStop>? _stopSubscription;
  int _configChangeSequence = 0;
  AudioCaptureFormat _effectiveFormat = const AudioCaptureFormat(
    sampleRate: _preferredInputSampleRate,
    channelCount: 1,
  );
  bool _active = false;
  bool _disposed = false;

  @override
  Future<void> start({
    required void Function(Uint8List bytes, AudioCaptureFormat format) onAudio,
    required void Function(Object error, StackTrace stackTrace) onError,
  }) async {
    if (_disposed) {
      throw const AudioInputException(
        AudioInputFailure.captureError,
        'Audio input has already been disposed.',
      );
    }
    if (_active) return;

    try {
      final permitted = await _recorder.hasPermission();
      if (!permitted) {
        throw const AudioInputException(
          AudioInputFailure.permissionDenied,
          'Microphone permission was not granted.',
        );
      }
      if (!await _recorder.isEncoderSupported(AudioEncoder.pcm16bits)) {
        throw const AudioInputException(
          AudioInputFailure.unsupportedPcm16,
          'PCM16 microphone streaming is not supported on this platform.',
        );
      }

      final inputDevice = await _selectPreferredInputDevice();
      final requestedSampleRate = _selectInputSampleRate(inputDevice);
      const requestedChannelCount = 1;
      _effectiveFormat = AudioCaptureFormat(
        sampleRate: requestedSampleRate,
        channelCount: requestedChannelCount,
      );
      var recordAdjustedConfig = false;

      _observeRecorderDiagnostics();

      await _recorder.setOnConfigChanged((effectiveConfig) {
        if (!_active) return;
        recordAdjustedConfig = true;
        final change = ++_configChangeSequence;
        final device = effectiveConfig.device;
        _effectiveFormat = AudioCaptureFormat(
          sampleRate: effectiveConfig.sampleRate > 0
              ? effectiveConfig.sampleRate
              : requestedSampleRate,
          channelCount: effectiveConfig.numChannels > 0
              ? effectiveConfig.numChannels
              : requestedChannelCount,
        );
        _logger.fine(
          'TP_AUDIO|event=capture_config_adjusted|source=record'
          '|requested_sample_rate=$requestedSampleRate'
          '|requested_channel_count=$requestedChannelCount'
          '|sample_rate=${_effectiveFormat.sampleRate}'
          '|channel_count=${_effectiveFormat.channelCount}'
          '|config_change=$change'
          '|device_mode=${device == null ? "platform_default" : "explicit"}'
          '|device_type=${device?.type.name ?? "unknown"}'
          '|device_id=${_audioLogValue(device?.id ?? "<none>")}'
          '|device_label=${_audioLogValue(device?.label ?? "<none>")}',
        );
        // Do not await the device enumeration or change capture in response.
        unawaited(_logDevicesAfterConfigChange(change));
      });

      _logger.fine(
        'TP_AUDIO|event=capture_config_requested'
        '|sample_rate=$requestedSampleRate'
        '|preferred_sample_rate=$_preferredInputSampleRate'
        '|channel_count=$requestedChannelCount',
      );
      // Set the active flag before invoking record so synchronous platform
      // configuration notifications are not discarded.
      _active = true;
      final audioStream = await _recorder.startStream(
        RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: requestedSampleRate,
          numChannels: requestedChannelCount,
          device: inputDevice,
          audioRouteChange: AudioRouteChangeMode.follow,
        ),
      );
      _logger.fine(
        'TP_AUDIO|event=capture_config'
        '|source=${recordAdjustedConfig ? "record_adjusted" : "record_requested"}'
        '|sample_rate=${_effectiveFormat.sampleRate}'
        '|preferred_sample_rate=$_preferredInputSampleRate'
        '|channel_count=${_effectiveFormat.channelCount}',
      );
      _subscription = audioStream.listen(
        (bytes) {
          if (_active) onAudio(bytes, _effectiveFormat);
        },
        onError: (Object error, StackTrace stackTrace) {
          if (_active) onError(error, stackTrace);
        },
        onDone: () {
          _logger.fine('TP_AUDIO|event=pcm_stream_done|active=$_active');
        },
      );
    } on AudioInputException {
      await _cleanupFailedStart();
      rethrow;
    } catch (error) {
      await _cleanupFailedStart();
      throw AudioInputException(
        AudioInputFailure.captureError,
        'Unable to start microphone capture: $error',
      );
    }
  }

  Future<void> _cleanupFailedStart() async {
    try {
      await stop();
    } catch (error) {
      _logger.warning('TP_AUDIO|event=start_cleanup_failed|error=$error');
    }
  }

  @override
  Future<void> stop() async {
    _active = false;
    final subscription = _subscription;
    _subscription = null;
    Object? stopError;
    try {
      await _recorder.stop();
    } catch (error) {
      stopError = error;
    } finally {
      await subscription?.cancel();
    }
    if (stopError != null) {
      throw AudioInputException(
        AudioInputFailure.captureError,
        'Microphone input could not be stopped cleanly: $stopError',
      );
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    try {
      await stop();
    } finally {
      _disposed = true;
      try {
        await _cancelDiagnosticSubscription(_stateSubscription);
        await _cancelDiagnosticSubscription(_stopSubscription);
      } finally {
        await _recorder.dispose();
      }
    }
  }

  // Observe once per recorder lifetime, including intentional stop events.
  // Diagnostic failures must not become capture failures.
  void _observeRecorderDiagnostics() {
    try {
      _stateSubscription ??= _recorder.onStateChanged().listen(
        (state) {
          _logger.fine(
            'TP_AUDIO|event=recorder_state|state=${state.name}|active=$_active',
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          _logDiagnosticError('recorder_state', error);
        },
      );
    } catch (error) {
      _logDiagnosticError('recorder_state', error);
    }

    try {
      _stopSubscription ??= _recorder.onStopped().listen(
        (stop) {
          _logger.fine(
            'TP_AUDIO|event=recorder_stopped|reason=${stop.reason.name}'
            '|active=$_active'
            '|error=${_audioLogValue(stop.error ?? "<none>")}',
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          _logDiagnosticError('recorder_stopped', error);
        },
      );
    } catch (error) {
      _logDiagnosticError('recorder_stopped', error);
    }
  }

  Future<void> _cancelDiagnosticSubscription<T>(
    StreamSubscription<T>? subscription,
  ) async {
    try {
      await subscription?.cancel();
    } catch (error) {
      _logDiagnosticError('cancel_subscription', error);
    }
  }

  void _logDiagnosticError(String source, Object error) {
    _logger.fine(
      'TP_AUDIO|event=recorder_diagnostic_failed|source=$source'
      '|error=${_audioLogValue(error.toString())}',
    );
  }

  Future<void> _logDevicesAfterConfigChange(int change) async {
    try {
      final devices = await _recorder.listInputDevices();
      _logInputDevices(
        devices,
        context: '|source=config_changed|config_change=$change|active=$_active',
      );
    } catch (error) {
      _logger.fine(
        'TP_AUDIO|event=input_device_list_failed|source=config_changed'
        '|config_change=$change|error=${_audioLogValue(error.toString())}',
      );
    }
  }

  void _logInputDevices(List<InputDevice> inputDevices, {String context = ''}) {
    _logger.fine(
      'TP_AUDIO'
      '|event=input_devices'
      '|count=${inputDevices.length}$context',
    );

    for (var index = 0; index < inputDevices.length; index++) {
      final device = inputDevices[index];

      _logger.fine(
        'TP_AUDIO'
        '|event=input_device'
        '|index=$index'
        '|type=${device.type.name}'
        '|id=${_audioLogValue(device.id)}'
        '|label=${_audioLogValue(device.label)}'
        '|sample_rates=${device.sampleRates.join(",")}$context',
      );
    }
  }

  // ==========================================================================
  // _selectPreferredInputDevice
  // ==========================================================================
  //
  // Purpose:
  //   Enumerates recording inputs immediately before each recognition session
  //   and, on Android, prefers an explicitly connected external microphone.
  //
  //   Device transport type is authoritative when available. USB is preferred
  //   first, followed by wired-headset and line-in devices. A label/id fallback
  //   is retained for Android implementations that expose an external device
  //   with an unknown transport type.
  //
  //   If no suitable external input is found, null is returned so the record
  //   package retains its normal platform-default input.
  //
  // ==========================================================================
  Future<InputDevice?> _selectPreferredInputDevice() async {
    List<InputDevice> inputDevices;

    try {
      inputDevices = await _recorder.listInputDevices();
    } catch (error) {
      _logger.fine(
        'TP_AUDIO'
        '|event=input_device_list_failed'
        '|error=${_audioLogValue(error.toString())}',
      );

      return null;
    }

    _logInputDevices(inputDevices);

    if (!Platform.isAndroid) {
      _logger.fine(
        'TP_AUDIO'
        '|event=input_selected'
        '|mode=platform_default'
        '|reason=non_android',
      );

      return null;
    }

    final preferredDevice =
        _firstInputDeviceOfType(inputDevices, InputDeviceType.usb) ??
        _firstInputDeviceOfType(inputDevices, InputDeviceType.wiredHeadset) ??
        _firstInputDeviceOfType(inputDevices, InputDeviceType.lineIn) ??
        _firstMatchingInputDevice(inputDevices, const <String>[
          'dji',
          'usb',
          'external',
          'wired',
        ]);

    if (preferredDevice == null) {
      _logger.fine(
        'TP_AUDIO'
        '|event=input_selected'
        '|mode=platform_default'
        '|reason=no_external_input',
      );

      return null;
    }

    _logger.fine(
      'TP_AUDIO'
      '|event=input_selected'
      '|mode=explicit_external'
      '|type=${preferredDevice.type.name}'
      '|id=${_audioLogValue(preferredDevice.id)}'
      '|label=${_audioLogValue(preferredDevice.label)}'
      '|sample_rates=${preferredDevice.sampleRates.join(",")}',
    );

    return preferredDevice;
  }

  // ==========================================================================
  // _selectInputSampleRate
  // ==========================================================================
  //
  // Purpose:
  //   Chooses the PCM capture sample rate for the selected input device.
  //
  //   16 kHz remains the preferred rate because it matches the Sherpa speech
  //   model. If the selected device does not advertise 16 kHz, use the lowest
  //   supported rate above it. If only lower rates are available, use the
  //   highest supported rate.
  //
  //   A null device means Android will choose the platform-default input, for
  //   which the preferred 16 kHz rate continues to be requested.
  //
  // ==========================================================================
  int _selectInputSampleRate(InputDevice? inputDevice) {
    if (inputDevice == null || inputDevice.sampleRates.isEmpty) {
      return _preferredInputSampleRate;
    }

    if (inputDevice.sampleRates.contains(_preferredInputSampleRate)) {
      return _preferredInputSampleRate;
    }

    final rates = inputDevice.sampleRates.toList()..sort();

    for (final rate in rates) {
      if (rate > _preferredInputSampleRate) {
        return rate;
      }
    }

    return rates.last;
  }

  // ==========================================================================
  // _firstInputDeviceOfType
  // ==========================================================================
  //
  // Purpose:
  //   Returns the first available recording input with the requested transport
  //   type.
  //
  // ==========================================================================
  InputDevice? _firstInputDeviceOfType(
    List<InputDevice> inputDevices,
    InputDeviceType type,
  ) {
    for (final device in inputDevices) {
      if (device.type == type) {
        return device;
      }
    }

    return null;
  }

  // ==========================================================================
  // _firstMatchingInputDevice
  // ==========================================================================
  //
  // Purpose:
  //   Provides a defensive fallback for devices whose platform transport type
  //   is reported as unknown but whose label or identifier still clearly
  //   identifies an external recording input.
  //
  // ==========================================================================
  InputDevice? _firstMatchingInputDevice(
    List<InputDevice> inputDevices,
    List<String> searchTerms,
  ) {
    for (final device in inputDevices) {
      final searchableText = '${device.label} ${device.id}'.toLowerCase();

      for (final searchTerm in searchTerms) {
        if (searchableText.contains(searchTerm)) {
          return device;
        }
      }
    }

    return null;
  }

  // ==========================================================================
  // _audioLogValue
  // ==========================================================================
  //
  // Purpose:
  //   Sanitizes free-form audio-device text so one diagnostic value cannot
  //   accidentally break the pipe-delimited TP_AUDIO log format.
  //
  // ==========================================================================
  String _audioLogValue(String value) {
    return value
        .replaceAll('|', '/')
        .replaceAll('\n', ' ')
        .replaceAll('\r', ' ');
  }
}
