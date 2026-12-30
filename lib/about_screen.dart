import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_info.dart';

const Color _ink = Color(0xFF2E7D6B);
const Color _bg = Color(0xFFFFF9F0);

/// Ekran „O aplikaciji”: README (o aplikaciji, zahvale, licenca) i popis
/// licenci (uključujući licence svih Flutter/Dart paketa).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          foregroundColor: _ink,
          title: const Text('O aplikaciji'),
          bottom: const TabBar(
            labelColor: _ink,
            indicatorColor: _ink,
            unselectedLabelColor: Colors.black54,
            tabs: [
              Tab(text: 'O aplikaciji'),
              Tab(text: 'Licence'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _AssetMarkdownTab(asset: 'README.md'),
            _LicencesTab(),
          ],
        ),
      ),
    );
  }
}

class _AssetMarkdownTab extends StatelessWidget {
  final String asset;

  const _AssetMarkdownTab({required this.asset});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: rootBundle.loadString(asset),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Tekst nije dostupan.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return _MarkdownView(snapshot.data!);
      },
    );
  }
}

class _LicencesTab extends StatelessWidget {
  const _LicencesTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        ListTile(
          leading: const Icon(Icons.inventory_2_outlined, color: _ink),
          title: const Text('Licence korištenih paketa'),
          subtitle: const Text('Flutter, Dart i dodaci'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'Glagoljska pisanka',
            applicationVersion: kAppVersion,
            applicationLegalese: '© 2026 $kAppAuthor · Apache License 2.0',
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.article_outlined, color: _ink),
          title: const Text('Obavijesti (NOTICE)'),
          subtitle: const Text('Autorska prava, zahvale i vanjski sadržaj'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _openDocument(
            context,
            'Obavijesti (NOTICE)',
            const ['NOTICE'],
          ),
        ),
        ListTile(
          leading: const Icon(Icons.description_outlined, color: _ink),
          title: const Text('Apache License 2.0'),
          subtitle: const Text('Licenca koda aplikacije'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _openDocument(
            context,
            'Apache License 2.0',
            const ['LICENSE'],
          ),
        ),
        ListTile(
          leading: const Icon(Icons.font_download_outlined, color: _ink),
          title: const Text('Font Glagolica Missal DB — CC BY-SA 4.0'),
          subtitle: const Text('Zahvala autorima i pravni tekst licence'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _openDocument(
            context,
            'Font Glagolica Missal DB — CC BY-SA 4.0',
            const [
              'assets/fonts/LICENSE-GlagolicaMissalDB.txt',
              'assets/fonts/CC-BY-SA-4.0-pravni-tekst.txt',
            ],
          ),
        ),
      ],
    );
  }

  void _openDocument(BuildContext context, String title, List<String> assets) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _DocumentScreen(title: title, assets: assets),
      ),
    );
  }
}

class _DocumentScreen extends StatelessWidget {
  final String title;
  final List<String> assets;

  const _DocumentScreen({required this.title, required this.assets});

  Future<String> _load() async {
    final parts = await Future.wait(assets.map(rootBundle.loadString));
    return parts.join('\n\n');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: _ink,
        title: Text(title),
      ),
      body: FutureBuilder<String>(
        future: _load(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Tekst nije dostupan.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              snapshot.data!,
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),
          );
        },
      ),
    );
  }
}

/// Jednostavan prikaz Markdowna (naslovi, odlomci, popisi, kod, poveznice)
/// bez dodatnih paketa.
class _MarkdownView extends StatelessWidget {
  final String source;

  const _MarkdownView(this.source);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bodyStyle = theme.textTheme.bodyMedium?.copyWith(height: 1.4);
    final blocks = <Widget>[];
    final lines = source.split('\n');
    var i = 0;
    while (i < lines.length) {
      final line = lines[i];
      if (line.trimLeft().startsWith('```')) {
        final code = <String>[];
        i++;
        while (i < lines.length && !lines[i].trimLeft().startsWith('```')) {
          code.add(lines[i]);
          i++;
        }
        if (i < lines.length) i++;
        blocks.add(Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(
            code.join('\n'),
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          ),
        ));
        continue;
      }
      if (line.startsWith('# ')) {
        blocks.add(_heading(line.substring(2), 24));
        i++;
        continue;
      }
      if (line.startsWith('## ')) {
        blocks.add(_heading(line.substring(3), 19));
        i++;
        continue;
      }
      if (line.startsWith('### ')) {
        blocks.add(_heading(line.substring(4), 16));
        i++;
        continue;
      }
      if (line.trimLeft().startsWith('- ')) {
        final item = <String>[line.trimLeft().substring(2)];
        i++;
        while (i < lines.length &&
            lines[i].startsWith('  ') &&
            lines[i].trim().isNotEmpty) {
          item.add(lines[i].trim());
          i++;
        }
        blocks.add(Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('•  ', style: TextStyle(fontSize: 16, color: _ink)),
              Expanded(
                child: SelectableText.rich(
                  TextSpan(style: bodyStyle, children: _inline(item.join(' '))),
                ),
              ),
            ],
          ),
        ));
        continue;
      }
      if (line.trim().isEmpty) {
        i++;
        continue;
      }
      final para = <String>[];
      while (i < lines.length &&
          lines[i].trim().isNotEmpty &&
          !lines[i].startsWith('#') &&
          !lines[i].trimLeft().startsWith('```') &&
          !lines[i].trimLeft().startsWith('- ')) {
        para.add(lines[i].trim());
        i++;
      }
      if (para.isNotEmpty) {
        blocks.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SelectableText.rich(
            TextSpan(style: bodyStyle, children: _inline(para.join(' '))),
          ),
        ));
      }
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: blocks,
    );
  }

  Widget _heading(String text, double size) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        text.replaceAll('**', ''),
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.bold,
          color: _ink,
          height: 1.2,
        ),
      ),
    );
  }

  List<InlineSpan> _inline(String text) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(
      r'\*\*(.+?)\*\*|`([^`]+)`|\[([^\]]+)\]\(([^)]+)\)|<(https?://[^>]+)>',
    );
    var index = 0;
    for (final m in pattern.allMatches(text)) {
      if (m.start > index) {
        spans.add(TextSpan(text: text.substring(index, m.start)));
      }
      if (m.group(1) != null) {
        spans.add(TextSpan(
          text: m.group(1),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ));
      } else if (m.group(2) != null) {
        spans.add(TextSpan(
          text: m.group(2),
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
            backgroundColor: Colors.black.withValues(alpha: 0.06),
          ),
        ));
      } else if (m.group(3) != null) {
        spans.add(TextSpan(
          text: m.group(3),
          style: const TextStyle(
            color: Color(0xFF1F5D50),
            decoration: TextDecoration.underline,
          ),
        ));
        final url = m.group(4)!;
        if (url != m.group(3)) {
          spans.add(TextSpan(
            text: ' ($url)',
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ));
        }
      } else if (m.group(5) != null) {
        spans.add(TextSpan(
          text: m.group(5),
          style: const TextStyle(
            color: Color(0xFF1F5D50),
            decoration: TextDecoration.underline,
          ),
        ));
      }
      index = m.end;
    }
    if (index < text.length) {
      spans.add(TextSpan(text: text.substring(index)));
    }
    return spans;
  }
}
