import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';

/// Project copyright and access to Flutter licences and supplementary notices.
class AboutTeleprompterScreen extends StatelessWidget {
  const AboutTeleprompterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.aboutTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.appTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const SelectableText('Copyright (C) 2026 Rhys Lewis'),
                const SizedBox(height: 8),
                Text(localizations.projectLicenceDescription),
              ],
            ),
          ),
          ListTile(
            key: const Key('about-open-source-licences'),
            leading: const Icon(Icons.article_outlined),
            title: Text(localizations.openSourceLicences),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => LicensePage(
                    applicationName: localizations.appTitle,
                    applicationLegalese: 'Copyright (C) 2026 Rhys Lewis',
                  ),
                ),
              );
            },
          ),
          ListTile(
            key: const Key('about-third-party-acknowledgements'),
            leading: const Icon(Icons.info_outline),
            title: Text(localizations.thirdPartyAcknowledgements),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const SupplementaryNoticesScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Offline, bundled supplementary notices for native and speech components.
///
/// The root THIRD_PARTY_NOTICES.md is the single source of truth shared by
/// GitHub and the application. Its unmodified text preserves legal language.
class SupplementaryNoticesScreen extends StatefulWidget {
  const SupplementaryNoticesScreen({super.key});

  @override
  State<SupplementaryNoticesScreen> createState() =>
      _SupplementaryNoticesScreenState();
}

class _SupplementaryNoticesScreenState
    extends State<SupplementaryNoticesScreen> {
  late final Future<String> _notices = rootBundle.loadString(
    'THIRD_PARTY_NOTICES.md',
  );

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.thirdPartyAcknowledgements)),
      body: FutureBuilder<String>(
        future: _notices,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(localizations.unableToLoadAcknowledgements),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return SelectionArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                ListTile(
                  key: const Key('about-onnx-runtime-notices'),
                  leading: const Icon(Icons.article_outlined),
                  title: const Text('ONNX Runtime — ThirdPartyNotices.txt'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const OnnxRuntimeNoticesScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  snapshot.requireData,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}


/// Full ONNX Runtime third-party notices, bundled for offline access.
///
/// The upstream text is large, so render it in modest, lazily built sections
/// rather than layout a single widget containing thousands of lines.
class OnnxRuntimeNoticesScreen extends StatefulWidget {
  const OnnxRuntimeNoticesScreen({super.key});

  @override
  State<OnnxRuntimeNoticesScreen> createState() =>
      _OnnxRuntimeNoticesScreenState();
}

class _OnnxRuntimeNoticesScreenState extends State<OnnxRuntimeNoticesScreen> {
  late final Future<List<String>> _sections = rootBundle
      .loadString('third_party/onnxruntime/ThirdPartyNotices.txt')
      .then((source) {
        final lines = source.split('\n');
        return [
          for (var start = 0; start < lines.length; start += 60)
            lines.skip(start).take(60).join('\n'),
        ];
      });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('ONNX Runtime — ThirdPartyNotices.txt')),
      body: FutureBuilder<List<String>>(
        future: _sections,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(localizations.unableToLoadAcknowledgements),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final sections = snapshot.requireData;
          return SelectionArea(
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: sections.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  sections[index],
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
