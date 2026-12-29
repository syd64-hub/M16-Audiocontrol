import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/mixer_state.dart';
import '../theme/mixer_theme.dart';

class EqGraph extends StatefulWidget {
  final List<EqBand> bands;
  final List<double>? geqBands; // 31-band GEQ overlay when VIEW is active
  final CrossoverFilter? hpFilter;
  final CrossoverFilter? lpFilter;
  final void Function(int bandIndex, double freqHz, double gainDb)? onBandChanged;

  const EqGraph({
    super.key,
    required this.bands,
    this.geqBands,
    this.hpFilter,
    this.lpFilter,
    this.onBandChanged,
  });

  @override
  State<EqGraph> createState() => _EqGraphState();
}

class _EqGraphState extends State<EqGraph> {
  int? _activeBandIndex;

  static const double minFreq = 20.0;
  static const double maxFreq = 20000.0;
  static const double minDb = -20.0;
  static const double maxDb = 20.0;

  double _freqToX(double freq, double width) {
    final logMin = math.log(minFreq) / math.ln10;
    final logMax = math.log(maxFreq) / math.ln10;
    final logF = math.log(freq.clamp(minFreq, maxFreq)) / math.ln10;
    return ((logF - logMin) / (logMax - logMin)) * width;
  }

  double _xToFreq(double x, double width) {
    final logMin = math.log(minFreq) / math.ln10;
    final logMax = math.log(maxFreq) / math.ln10;
    final t = (x / width).clamp(0.0, 1.0);
    return math.pow(10, logMin + t * (logMax - logMin)).toDouble();
  }

  double _dbToY(double db, double height) {
    final clamped = db.clamp(minDb, maxDb);
    return height * (1.0 - (clamped - minDb) / (maxDb - minDb));
  }

  double _yToDb(double y, double height) {
    final t = 1.0 - (y / height).clamp(0.0, 1.0);
    final raw = minDb + t * (maxDb - minDb);
    // Snap to 0.5 dB step and clamp to Marani M16 range [-12, +12]
    final snapped = (raw * 2.0).round() / 2.0;
    return snapped.clamp(-12.0, 12.0);
  }

  void _handlePanStart(DragStartDetails details, Size size) {
    if (widget.onBandChanged == null) return;
    final pos = details.localPosition;
    int? bestIdx;
    double bestDist = 26.0;
    for (int i = 0; i < widget.bands.length; i++) {
      final b = widget.bands[i];
      if (!b.enabled) continue;
      final dx = _freqToX(b.freqHz, size.width) - pos.dx;
      final dy = _dbToY(b.gainDb, size.height) - pos.dy;
      final dist = math.sqrt(dx * dx + dy * dy);
      if (dist < bestDist) {
        bestDist = dist;
        bestIdx = i;
      }
    }
    _activeBandIndex = bestIdx;
  }

  void _handlePanUpdate(DragUpdateDetails details, Size size) {
    if (_activeBandIndex == null || widget.onBandChanged == null) return;
    final pos = details.localPosition;
    final freq = _xToFreq(pos.dx, size.width).clamp(20.0, 20000.0);
    final gain = _yToDb(pos.dy, size.height);
    widget.onBandChanged!(_activeBandIndex!, freq, gain);
  }

  void _handlePanEnd(DragEndDetails details) {
    _activeBandIndex = null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MixerTheme.bgDarkest,
        border: Border.all(color: MixerTheme.borderLight, width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (d) => _handlePanStart(d, size),
            onPanUpdate: (d) => _handlePanUpdate(d, size),
            onPanEnd: _handlePanEnd,
            child: CustomPaint(
              painter: _EqGraphPainter(
                bands: widget.bands,
                geqBands: widget.geqBands,
                hpFilter: widget.hpFilter,
                lpFilter: widget.lpFilter,
                freqToX: _freqToX,
                dbToY: _dbToY,
              ),
              child: const SizedBox.expand(),
            ),
          );
        },
      ),
    );
  }
}

class _EqGraphPainter extends CustomPainter {
  final List<EqBand> bands;
  final List<double>? geqBands;
  final CrossoverFilter? hpFilter;
  final CrossoverFilter? lpFilter;
  final double Function(double freq, double width) freqToX;
  final double Function(double db, double height) dbToY;

  _EqGraphPainter({
    required this.bands,
    this.geqBands,
    this.hpFilter,
    this.lpFilter,
    required this.freqToX,
    required this.dbToY,
  });

  static const double minFreq = 20.0;
  static const double maxFreq = 20000.0;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle dark gradient backdrop
    final bgRect = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF14181F),
            Color(0xFF0C0E12),
            Color(0xFF14181F),
          ],
        ).createShader(bgRect),
    );

    final minorGridPaint = Paint()
      ..color = const Color(0xFF7FDBFF).withValues(alpha: 0.16)
      ..strokeWidth = 0.7;
    final majorGridPaint = Paint()
      ..color = const Color(0xFF7FDBFF).withValues(alpha: 0.34)
      ..strokeWidth = 1.0;

    // Horizontal dB lines + right-side labels (-20 to +20 step 5)
    const dbLabels = [20.0, 15.0, 10.0, 5.0, 0.0, -5.0, -10.0, -15.0, -20.0];
    for (final db in dbLabels) {
      final y = dbToY(db, h);
      canvas.drawLine(
        Offset(0, y),
        Offset(w, y),
        db == 0
            ? (Paint()
              ..color = const Color(0xFF7FDBFF).withValues(alpha: 0.7)
              ..strokeWidth = 1.4)
            : majorGridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: db > 0 ? '+${db.toInt()}' : db.toInt().toString(),
          style: TextStyle(
            color: db == 0 ? MixerTheme.amber : const Color(0xFF7FDBFF),
            fontSize: 9.5,
            fontWeight: db == 0 ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(w - tp.width - 4, (y - tp.height / 2).clamp(1.0, h - tp.height - 1)));
    }

    // Vertical log frequency lines (minor & major)
    const majorFreqs = [50.0, 100.0, 200.0, 500.0, 1000.0, 2000.0, 5000.0, 10000.0];
    const minorFreqs = [30.0, 40.0, 60.0, 70.0, 80.0, 90.0, 300.0, 400.0, 600.0, 700.0, 800.0, 900.0, 3000.0, 4000.0, 6000.0, 7000.0, 8000.0, 9000.0];
    for (final f in minorFreqs) {
      final x = freqToX(f, w);
      canvas.drawLine(Offset(x, 0), Offset(x, h), minorGridPaint);
    }
    for (final f in majorFreqs) {
      final x = freqToX(f, w);
      canvas.drawLine(Offset(x, 0), Offset(x, h), majorGridPaint);
    }

    // Frequency Labels
    const labelStyle = TextStyle(color: MixerTheme.textSecondary, fontSize: 10);
    for (final entry in {
      20.0: '20Hz',
      100.0: '100Hz',
      1000.0: '1k',
      10000.0: '10k',
      20000.0: '20k',
    }.entries) {
      final tp = TextPainter(
        text: TextSpan(text: entry.value, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (freqToX(entry.key, w) - tp.width / 2).clamp(2.0, w - tp.width - 2);
      tp.paint(canvas, Offset(x, h - tp.height - 2));
    }

    // Composite response curve + translucent fill
    final zeroY = dbToY(0, h);
    final path = Path();
    final fillPath = Path();
    const samples = 140;
    final logMin = math.log(minFreq) / math.ln10;
    final logMax = math.log(maxFreq) / math.ln10;
    for (int i = 0; i <= samples; i++) {
      final t = i / samples;
      final freq = math.pow(10, logMin + t * (logMax - logMin)).toDouble();

      double db = 0.0;
      for (final b in bands) {
        if (!b.enabled || b.gainDb == 0) continue;
        final octDist = (math.log(freq / b.freqHz) / math.ln2).abs();
        final width = (1.5 / b.q.clamp(0.3, 20.0));
        db += b.gainDb * math.exp(-(octDist * octDist) / (width * width));
      }

      if (hpFilter != null && hpFilter!.slopeType != 'Bypass' && freq < hpFilter!.freqHz) {
        final octBelow = math.log(hpFilter!.freqHz / freq) / math.ln2;
        db -= octBelow * 12.0;
      }
      if (lpFilter != null && lpFilter!.slopeType != 'Bypass' && freq > lpFilter!.freqHz) {
        final octAbove = math.log(freq / lpFilter!.freqHz) / math.ln2;
        db -= octAbove * 12.0;
      }

      if (geqBands != null && geqBands!.length == 31) {
        const geqFreqs = [
          20.0, 25.0, 31.5, 40.0, 50.0, 63.0, 80.0, 100.0, 125.0, 160.0,
          200.0, 250.0, 315.0, 400.0, 500.0, 630.0, 800.0, 1000.0, 1250.0, 1600.0,
          2000.0, 2500.0, 3150.0, 4000.0, 5000.0, 6300.0, 8000.0, 10000.0, 12500.0,
          16000.0, 20000.0,
        ];
        for (int g = 0; g < 31; g++) {
          final gdb = geqBands![g];
          if (gdb == 0) continue;
          final octDist = (math.log(freq / geqFreqs[g]) / math.ln2).abs();
          db += gdb * math.exp(-(octDist * octDist) / (0.28 * 0.28));
        }
      }

      final x = t * w;
      final y = dbToY(db, h);
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, zeroY);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(w, zeroY);
    fillPath.close();

    // Soft translucent amber fill
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = MixerTheme.amber.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );
    // Soft glow stroke
    canvas.drawPath(
      path,
      Paint()
        ..color = MixerTheme.amber.withValues(alpha: 0.35)
        ..strokeWidth = 5.0
        ..style = PaintingStyle.stroke,
    );
    // Crisp foreground curve
    canvas.drawPath(
      path,
      Paint()
        ..color = MixerTheme.amber
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );

    // Larger draggable band dots with subtle halo
    for (int i = 0; i < bands.length; i++) {
      final b = bands[i];
      if (!b.enabled) continue;
      final x = freqToX(b.freqHz, w);
      final y = dbToY(b.gainDb, h);
      final color = MixerTheme.eqBandColors[i % MixerTheme.eqBandColors.length];
      canvas.drawCircle(Offset(x, y), 9.5, Paint()..color = color.withValues(alpha: 0.24));
      canvas.drawCircle(Offset(x, y), 6.5, Paint()..color = color);
      canvas.drawCircle(
        Offset(x, y),
        6.5,
        Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EqGraphPainter oldDelegate) => true;
}
