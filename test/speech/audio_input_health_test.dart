import 'dart:typed_data';

import 'package:open_auto_teleprompter/speech/audio_input_health.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('missing packets, exact silence, quiet signal, and recovery', () {
    final monitor = AudioInputHealthMonitor();
    monitor.start(0);
    monitor.tick(1999);
    expect(monitor.health, AudioInputHealth.waiting);
    monitor.tick(2000);
    expect(monitor.health, AudioInputHealth.missing);
    final quiet = Uint8List(3200)..[0] = 1;
    monitor.observe(quiet, sampleRate: 16000, channelCount: 1, nowMs: 2100);
    expect(monitor.health, AudioInputHealth.receiving);
    for (var i = 1; i <= 20; i++) {
      monitor.observe(
        Uint8List(3200),
        sampleRate: 16000,
        channelCount: 1,
        nowMs: 2100 + i * 100,
      );
    }
    expect(monitor.health, AudioInputHealth.digitalSilence);
    monitor.observe(quiet, sampleRate: 16000, channelCount: 1, nowMs: 4200);
    expect(monitor.health, AudioInputHealth.receiving);
    monitor.stop();
    monitor.tick(10000);
    expect(monitor.health, AudioInputHealth.inactive);
  });
}
