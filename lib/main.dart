import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'about_screen.dart';
import 'app_info.dart';
import 'audio_service.dart';
import 'letters.dart';
import 'trace_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _registerLicences();
  runApp(const GlagoljicaApp());
}

/// Licenca koda, obavijesti i licenca fonta prikazuju se i na standardnom
/// Flutterovom ekranu s licencama („Licence korištenih paketa”).
void _registerLicences() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['Glagoljska pisanka'],
      await rootBundle.loadString('LICENSE'),
    );
    yield LicenseEntryWithLineBreaks(
      ['Glagoljska pisanka — obavijesti'],
      await rootBundle.loadString('NOTICE'),
    );
  });
  LicenseRegistry.addLicense(() async* {
    final attribution =
        await rootBundle.loadString('assets/fonts/LICENSE-GlagolicaMissalDB.txt');
    final legal =
        await rootBundle.loadString('assets/fonts/CC-BY-SA-4.0-pravni-tekst.txt');
    yield LicenseEntryWithLineBreaks(
      ['Glagolica Missal DB (font)'],
      '$attribution\n\n$legal',
    );
  });
}

const Color _seedColor = Color(0xFF2E7D6B);
const Color _background = Color(0xFFFFF9F0);

class GlagoljicaApp extends StatelessWidget {
  const GlagoljicaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glagoljska pisanka',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          surface: _background,
        ),
        scaffoldBackgroundColor: _background,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

/// Kratki učitavajući ekran: prikazuje naziv aplikacije i autoricu dok se
/// priprema glas (TTS), pa nakon toga prelazi na početni ekran s mrežom slova.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // Glas se priprema u pozadini dok je vidljiv učitavajući ekran.
    AudioService.instance.init();
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Ⰳ',
                    style: TextStyle(
                      fontFamily: 'Glagolica',
                      fontSize: 110,
                      color: _seedColor,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Glagoljska pisanka',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _seedColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Uči glagoljicu prstom',
                    style: theme.textTheme.titleMedium?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Autorica: $kAppAuthor',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: muted,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '© 2026 · Verzija $kAppVersion',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: muted.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(theme),
              const SizedBox(height: 10),
              const Expanded(child: _LetterGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final titleSize = (w * 0.026).clamp(18.0, 32.0);
        final subSize = (w * 0.0135).clamp(11.0, 18.0);
        final title = Text(
          'Glagoljska pisanka',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: titleSize,
            fontWeight: FontWeight.bold,
            color: _seedColor,
            height: 1.1,
          ),
        );
        final subtitle = Text(
          'Dodirni slovo i prijeđi prstom preko njega',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: subSize,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
        final infoButton = IconButton(
          iconSize: 22,
          tooltip: 'O aplikaciji',
          color: theme.colorScheme.onSurfaceVariant,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AboutScreen()),
          ),
          icon: const Icon(Icons.info_outline_rounded),
        );
        if (w >= 620) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(child: title),
              const SizedBox(width: 16),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: subtitle,
                ),
              ),
              infoButton,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: title),
                infoButton,
              ],
            ),
            subtitle,
          ],
        );
      },
    );
  }
}

/// Stavlja svih 26 slova na jedan ekran (tablet FHD i 1280×720): bira broj
/// stupaca koji najviše poveća karticu, a glagoljsko slovo se preko FittedBoxa
/// uveća da popuni cijelu karticu.
class _LetterGrid extends StatelessWidget {
  const _LetterGrid();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final count = kLetters.length;

        var bestCols = 1;
        var bestScore = -1.0;
        for (var cols = 3; cols <= 13; cols++) {
          final rows = (count / cols).ceil();
          if (rows > 8) continue;
          final cw = w / cols;
          final ch = h / rows;
          final fill = count / (cols * rows);
          final score = math.min(cw, ch) * (0.9 + 0.1 * fill);
          if (score > bestScore) {
            bestScore = score;
            bestCols = cols;
          }
        }
        final cols = bestCols;
        final rows = (count / cols).ceil();
        final spacing = (math.min(w / cols, h / rows) * 0.07).clamp(4.0, 12.0);
        final cellW = (w - spacing * (cols - 1)) / cols;
        final cellH = (h - spacing * (rows - 1)) / rows;

        final rowWidgets = <Widget>[];
        for (var r = 0; r < rows; r++) {
          final cells = <Widget>[];
          for (var c = 0; c < cols; c++) {
            final i = r * cols + c;
            if (i >= count) break;
            if (cells.isNotEmpty) cells.add(SizedBox(width: spacing));
            cells.add(SizedBox(
              width: cellW,
              height: cellH,
              child: _LetterCard(letter: kLetters[i], index: i, cellH: cellH),
            ));
          }
          if (r > 0) rowWidgets.add(SizedBox(height: spacing));
          rowWidgets.add(SizedBox(
            height: cellH,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: cells,
            ),
          ));
        }
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: rowWidgets,
          ),
        );
      },
    );
  }
}

class _LetterCard extends StatelessWidget {
  final GlagoliticLetter letter;
  final int index;
  final double cellH;

  const _LetterCard({
    required this.letter,
    required this.index,
    required this.cellH,
  });

  @override
  Widget build(BuildContext context) {
    final latinSize = (cellH * 0.2).clamp(11.0, 46.0);
    final emojiSize = (cellH * 0.21).clamp(11.0, 46.0);
    final radius = (cellH * 0.14).clamp(8.0, 22.0);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      elevation: 1,
      shadowColor: _seedColor.withValues(alpha: 0.25),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => TraceScreen(index: index)),
          );
        },
        child: Padding(
          padding: EdgeInsets.all(cellH * 0.05),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Text(
                      letter.glagolitic,
                      style: const TextStyle(
                        fontFamily: 'Glagolica',
                        fontSize: 120,
                        color: _seedColor,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: cellH * 0.03),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      letter.latin,
                      style: TextStyle(
                        fontSize: latinSize,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(width: cellH * 0.05),
                    Text(
                      letter.emoji,
                      style: TextStyle(fontSize: emojiSize, height: 1.0),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
