import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'audio_service.dart';
import 'letters.dart';

/// Otprilike 10 cm u Androidovim neovisnim pikselima (dp)
/// (1 dp = 1/160 inča, pa je 10 cm = 10 / 2.54 * 160 ≈ 630 dp).
const double kPreferredLetterSize = 10.0 / 2.54 * 160.0;

const int _gridN = 48; // gruba mreža za popunjenost
const int _maskPx = 240; // razlučivost maske izvan ekrana
const double _completeThreshold = 0.85;

const Color _inkColor = Color(0xFF2E7D6B);
const Color _guideFill = Color(0xFFE6EDEA);
const Color _guideOutline = Color(0xFFBFCFC8);

double glyphFontSize(String glyph, double box) {
  const ref = 200.0;
  final tp = TextPainter(
    text: TextSpan(
      text: glyph,
      style: const TextStyle(fontFamily: 'Glagolica', fontSize: ref),
    ),
    textDirection: TextDirection.ltr,
  );
  tp.layout();
  final maxDim = math.max(tp.width, tp.height);
  if (maxDim <= 0) return ref;
  return ref * (box * 0.86 / maxDim);
}

TextPainter _glyphPainter(
  String glyph,
  double box, {
  required Color color,
  Paint? foreground,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: glyph,
      style: TextStyle(
        fontFamily: 'Glagolica',
        fontSize: glyphFontSize(glyph, box),
        color: foreground == null ? color : null,
        foreground: foreground,
      ),
    ),
    textDirection: TextDirection.ltr,
  );
  tp.layout();
  return tp;
}

class TraceScreen extends StatefulWidget {
  final int index;

  const TraceScreen({super.key, required this.index});

  @override
  State<TraceScreen> createState() => _TraceScreenState();
}

class _TraceScreenState extends State<TraceScreen> {
  GlagoliticLetter get _letter => kLetters[widget.index];

  List<bool>? _inside;
  int _insideCount = 0;
  final Set<int> _painted = {};
  final List<List<Offset>> _strokes = [];
  int? _activePointer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _loadMask();
  }

  Future<void> _loadMask() async {
    const double px = 240.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, px, px));
    final tp = _glyphPainter(_letter.glagolitic, px,
        color: const Color(0xFFFFFFFF));
    tp.paint(canvas, Offset((px - tp.width) / 2, (px - tp.height) / 2));
    final image = await recorder.endRecording().toImage(_maskPx, _maskPx);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    if (data == null || !mounted) return;

    final bytes = data.buffer.asUint8List();
    final inside = List<bool>.filled(_gridN * _gridN, false);
    var count = 0;
    const cell = _maskPx / _gridN;
    for (var gy = 0; gy < _gridN; gy++) {
      for (var gx = 0; gx < _gridN; gx++) {
        final cx = ((gx + 0.5) * cell).round().clamp(0, _maskPx - 1);
        final cy = ((gy + 0.5) * cell).round().clamp(0, _maskPx - 1);
        var hit = false;
        for (var dy = -1; dy <= 1 && !hit; dy++) {
          for (var dx = -1; dx <= 1 && !hit; dx++) {
            final x = (cx + dx).clamp(0, _maskPx - 1);
            final y = (cy + dy).clamp(0, _maskPx - 1);
            if (bytes[(y * _maskPx + x) * 4 + 3] > 60) hit = true;
          }
        }
        if (hit) {
          inside[gy * _gridN + gx] = true;
          count++;
        }
      }
    }
    setState(() {
      _inside = inside;
      _insideCount = count;
    });
  }

  void _paintAt(Offset pos, Size size) {
    final inside = _inside;
    if (inside == null || _insideCount == 0) return;

    final nx = pos.dx / size.width * _gridN;
    final ny = pos.dy / size.height * _gridN;
    // Polumjer kista ≈ 0,55 cm na slovu od 10 cm (promjer ≈ 1,1 cm).
    final r = 0.055 * _gridN;
    final r2 = r * r;
    final x0 = (nx - r).floor().clamp(0, _gridN - 1);
    final x1 = (nx + r).ceil().clamp(0, _gridN - 1);
    final y0 = (ny - r).floor().clamp(0, _gridN - 1);
    final y1 = (ny + r).ceil().clamp(0, _gridN - 1);
    for (var gy = y0; gy <= y1; gy++) {
      for (var gx = x0; gx <= x1; gx++) {
        final dx = gx + 0.5 - nx;
        final dy = gy + 0.5 - ny;
        if (dx * dx + dy * dy > r2) continue;
        final idx = gy * _gridN + gx;
        if (!inside[idx]) continue;
        _painted.add(idx);
      }
    }
  }

  /// Završetak se provjerava tek kad dijete digne prst, da može nastaviti
  /// popunjavati cijelo slovo jednim potezom bez prekidanja.
  void _checkCompletion() {
    if (_done || _insideCount == 0) return;
    if (_painted.length / _insideCount >= _completeThreshold) {
      setState(_complete);
    }
  }

  void _complete() {
    if (_done) return;
    _done = true;
    HapticFeedback.mediumImpact();
    AudioService.instance.speak(
      index: widget.index,
      latin: _letter.latin,
      word: _letter.word,
    );
  }

  void _onDown(PointerDownEvent e, Size size) {
    if (_done || _inside == null) return;
    _activePointer = e.pointer;
    _strokes.add([e.localPosition]);
    _paintAt(e.localPosition, size);
    setState(() {});
  }

  void _onMove(PointerMoveEvent e, Size size) {
    if (_done || e.pointer != _activePointer || _strokes.isEmpty) return;
    final stroke = _strokes.last;
    final last = stroke.last;
    final cur = e.localPosition;
    final dist = (cur - last).distance;
    final steps = (dist / 4).ceil().clamp(1, 200);
    for (var i = 1; i <= steps; i++) {
      _paintAt(Offset.lerp(last, cur, i / steps)!, size);
    }
    stroke.add(cur);
    setState(() {});
  }

  void _onUp(int pointer) {
    if (pointer != _activePointer) return;
    _activePointer = null;
    _checkCompletion();
  }

  void _next() {
    if (widget.index + 1 < kLetters.length) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => TraceScreen(index: widget.index + 1),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    iconSize: 36,
                    tooltip: 'Natrag',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            Expanded(
              child: _done ? _buildDoneView() : _buildTraceArea(),
            ),
            if (!_done)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: _buildHint(theme),
              )
            else
              const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTraceArea() {
    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = math.max(
            120.0,
            math.min(
              kPreferredLetterSize,
              math.min(constraints.maxWidth - 24, constraints.maxHeight - 16),
            ),
          );
          final box = Size.square(size);
          return Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) => _onDown(e, box),
            onPointerMove: (e) => _onMove(e, box),
            onPointerUp: (e) => _onUp(e.pointer),
            onPointerCancel: (e) => _onUp(e.pointer),
            child: CustomPaint(
              size: box,
              painter: _TracePainter(
                glyph: _letter.glagolitic,
                strokes: _strokes,
                done: _done,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHint(ThemeData theme) {
    return SizedBox(
      height: 112,
      child: Center(
        child: Text(
          'Prijeđi prstom preko slova',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  /// Nakon što dijete popuni slovo, popunjeno glagoljsko slovo ostaje na ekranu,
  /// a hrvatsko slovo i značenje pojave se pokraj njega (3× veće).
  Widget _buildDoneView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final landscape = constraints.maxWidth >= constraints.maxHeight;
        final glyphSize = landscape
            ? math.max(
                140.0,
                math.min(
                  kPreferredLetterSize,
                  math.min(
                    constraints.maxHeight - 24,
                    constraints.maxWidth * 0.45,
                  ),
                ),
              )
            : math.max(
                140.0,
                math.min(
                  kPreferredLetterSize,
                  math.min(
                    constraints.maxWidth - 48,
                    constraints.maxHeight * 0.5,
                  ),
                ),
              );
        final glyph = CustomPaint(
          size: Size.square(glyphSize),
          painter: _TracePainter(
            glyph: _letter.glagolitic,
            strokes: _strokes,
            done: true,
          ),
        );
        final meaning = _buildMeaning();
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: landscape
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        glyph,
                        const SizedBox(width: 40),
                        meaning,
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        glyph,
                        const SizedBox(height: 16),
                        meaning,
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMeaning() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_letter.emoji, style: const TextStyle(fontSize: 168)),
        const SizedBox(height: 8),
        Text(
          _letter.latin,
          style: const TextStyle(
            fontSize: 108,
            fontWeight: FontWeight.bold,
            color: _inkColor,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _letter.word,
          style: const TextStyle(
            fontSize: 72,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _SpeakerBubble(
              onTap: () => AudioService.instance.speak(
                index: widget.index,
                latin: _letter.latin,
                word: _letter.word,
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: _next,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Dalje'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 64),
                textStyle: const TextStyle(fontSize: 24),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Ikona zvučnika u mekom okruglom mjehuriću; dok zvuk traje, iz njega se prema
/// van šire koncentrični prstenovi kao vizualni znak djetetu.
class _SpeakerBubble extends StatefulWidget {
  final VoidCallback onTap;

  const _SpeakerBubble({required this.onTap});

  @override
  State<_SpeakerBubble> createState() => _SpeakerBubbleState();
}

class _SpeakerBubbleState extends State<_SpeakerBubble>
    with SingleTickerProviderStateMixin {
  static const double _size = 136;
  static const double _bubble = 76;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    AudioService.instance.isPlaying.addListener(_onPlayingChanged);
    _onPlayingChanged();
  }

  void _onPlayingChanged() {
    final playing = AudioService.instance.isPlaying.value;
    if (playing == _playing) return;
    _playing = playing;
    if (playing) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AudioService.instance.isPlaying.removeListener(_onPlayingChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              size: const Size.square(_size),
              painter: _WavePainter(
                progress: _controller.value,
                playing: _playing,
                innerRadius: _bubble / 2,
                outerRadius: _size / 2 - 2,
              ),
            ),
          ),
          Tooltip(
            message: 'Poslušaj izgovor',
            child: Material(
              color: _inkColor.withValues(alpha: 0.12),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: widget.onTap,
                child: SizedBox(
                  width: _bubble,
                  height: _bubble,
                  child: Icon(
                    Icons.volume_up_rounded,
                    size: 42,
                    color: _inkColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double progress;
  final bool playing;
  final double innerRadius;
  final double outerRadius;

  _WavePainter({
    required this.progress,
    required this.playing,
    required this.innerRadius,
    required this.outerRadius,
  });

  static const int _rings = 3;

  @override
  void paint(Canvas canvas, Size size) {
    if (!playing) return;
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final span = outerRadius - innerRadius;
    for (var i = 0; i < _rings; i++) {
      final t = (progress + i / _rings) % 1.0;
      final eased = Curves.easeOut.transform(t);
      final radius = innerRadius + span * eased;
      final alpha = (1.0 - t) * 0.65;
      paint
        ..color = _inkColor.withValues(alpha: alpha)
        ..strokeWidth = 4.0 - 1.5 * t;
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.playing != playing ||
        oldDelegate.innerRadius != innerRadius ||
        oldDelegate.outerRadius != outerRadius;
  }
}

class _TracePainter extends CustomPainter {
  final String glyph;
  final List<List<Offset>> strokes;
  final bool done;

  _TracePainter({
    required this.glyph,
    required this.strokes,
    required this.done,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Vodič: ispunjeno slovo + obrub.
    final fill = _glyphPainter(
      glyph,
      size.width,
      color: done ? _inkColor : _guideFill,
    );
    fill.paint(canvas, Offset((size.width - fill.width) / 2, (size.height - fill.height) / 2));

    if (!done) {
      final outlinePainter = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _guideOutline;
      final outline = _glyphPainter(
        glyph,
        size.width,
        color: const Color(0x00000000),
        foreground: outlinePainter,
      );
      outline.paint(
          canvas, Offset((size.width - outline.width) / 2, (size.height - outline.height) / 2));
    }

    if (strokes.isEmpty) return;
    final brushWidth = 0.11 * size.width;
    final paint = Paint()
      ..color = done ? Colors.white.withValues(alpha: 0.55) : _inkColor.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = brushWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, brushWidth / 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TracePainter oldDelegate) {
    return oldDelegate.glyph != glyph ||
        oldDelegate.done != done ||
        oldDelegate.strokes.length != strokes.length ||
        (strokes.isNotEmpty && oldDelegate.strokes.last.length != strokes.last.length);
  }
}
