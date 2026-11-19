import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'sherpa_model_manager.dart';
import 'teleprompter_model_sources.dart';

/// Installs the fixed Silero VAD v4 model expected by the sherpa-onnx runtime.
///
/// A source override changes the download location, never the accepted bytes.
/// An existing verified file survives failed downloads and interrupted swaps.
class TeleprompterVadModelManager {
  static const String expectedSha256 =
      '9e2449e1087496d8d4caba907f23e0bd3f78d91fa552479bb9c23ac09cbb1fd6';
  static const int expectedSize = 643854;

  final Future<Directory> Function() _supportDirectory;
  final http.Client Function() _clientFactory;
  final TeleprompterModelSourceSettings _sourceSettings;

  TeleprompterVadModelManager({
    Future<Directory> Function()? supportDirectory,
    http.Client Function()? clientFactory,
    TeleprompterModelSourceSettings? sourceSettings,
  }) : _supportDirectory =
           supportDirectory ?? getApplicationSupportDirectory,
       _clientFactory = clientFactory ?? http.Client.new,
       _sourceSettings = sourceSettings ?? TeleprompterModelSourceSettings();

  Future<File> _file() async => File(
    path.join((await _supportDirectory()).path, 'silero_vad.onnx'),
  );

  Future<bool> _verified(File file) async {
    if (!await file.exists() || await file.length() != expectedSize) {
      return false;
    }
    return (await sha256.bind(file.openRead()).first).toString() ==
        expectedSha256;
  }

  Future<void> _recover() async {
    final current = await _file();
    final backup = File('${current.path}.backup');
    final staged = File('${current.path}.download');
    if (await _verified(current)) {
      if (await backup.exists()) await backup.delete();
    } else if (await _verified(backup)) {
      if (await current.exists()) await current.delete();
      await backup.rename(current.path);
    }
    // Never treat a leftover partial staging file as installed.
    if (await staged.exists()) await staged.delete();
  }

  Future<bool> isInstalled() async {
    await _recover();
    return _verified(await _file());
  }

  Future<String> getInstalledPath() async {
    if (!await isInstalled()) {
      throw StateError('Required Silero VAD model is not installed.');
    }
    return (await _file()).path;
  }

  Future<void> download({
    void Function(int downloaded, int total)? onProgress,
  }) async {
    await _recover();
    final sources = await _sourceSettings.load();
    final current = await _file();
    final staging = File('${current.path}.download');
    final backup = File('${current.path}.backup');
    await current.parent.create(recursive: true);

    final client = _clientFactory();
    try {
      final request = http.Request('GET', sources.vadUri);
      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw SherpaModelException(
          failure: SherpaModelFailure.server,
          message:
              'Silero VAD download returned HTTP ${response.statusCode}.',
          fileName: 'silero_vad.onnx',
          statusCode: response.statusCode,
        );
      }
      var received = 0;
      onProgress?.call(0, expectedSize);
      final sink = staging.openWrite();
      try {
        await for (final data in response.stream) {
          received += data.length;
          if (received > expectedSize) {
            throw const SherpaModelException(
              failure: SherpaModelFailure.integrity,
              message: 'Silero VAD download exceeded expected size.',
              fileName: 'silero_vad.onnx',
            );
          }
          sink.add(data);
          onProgress?.call(received, expectedSize);
        }
      } finally {
        await sink.close();
      }
      if (!await _verified(staging)) {
        throw const SherpaModelException(
          failure: SherpaModelFailure.integrity,
          message: 'Silero VAD failed fixed SHA-256 or size verification.',
          fileName: 'silero_vad.onnx',
        );
      }

      final hadPrevious = await current.exists();
      if (hadPrevious) {
        if (await backup.exists()) await backup.delete();
        await current.rename(backup.path);
      }
      try {
        await staging.rename(current.path);
      } catch (_) {
        if (hadPrevious && await backup.exists()) {
          await backup.rename(current.path);
        }
        rethrow;
      }
      if (await backup.exists()) await backup.delete();
    } on SocketException catch (error) {
      throw SherpaModelException(
        failure: SherpaModelFailure.network,
        message: 'Silero VAD network error: ${error.message}',
        fileName: 'silero_vad.onnx',
      );
    } on http.ClientException catch (error) {
      throw SherpaModelException(
        failure: SherpaModelFailure.network,
        message: 'Silero VAD network error: ${error.message}',
        fileName: 'silero_vad.onnx',
      );
    } finally {
      client.close();
      if (await staging.exists()) await staging.delete();
    }
  }
}
