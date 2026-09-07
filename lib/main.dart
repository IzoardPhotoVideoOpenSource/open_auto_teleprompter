import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const AutoTeleprompterApp());
}

class AutoTeleprompterApp extends StatelessWidget {
  const AutoTeleprompterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: PlatformChannelTest(),
    );
  }
}

class PlatformChannelTest extends StatefulWidget {
  const PlatformChannelTest({super.key});

  @override
  State<PlatformChannelTest> createState() => _PlatformChannelTestState();
}

class _PlatformChannelTestState extends State<PlatformChannelTest> {
  static const _channel = MethodChannel('auto_teleprompter/native');

  String _message = 'Not tested yet';

  Future<void> _pingKotlin() async {
    try {
      final reply = await _channel.invokeMethod<String>('ping');

      setState(() {
        _message = reply ?? 'No reply received';
      });
    } on PlatformException catch (e) {
      setState(() {
        _message = 'Platform error: ${e.message}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto Teleprompter'),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_message),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _pingKotlin,
              child: const Text('Test Kotlin'),
            ),
          ],
        ),
      ),
    );
  }
}
