import 'package:flutter/material.dart';
import '../theme/mixer_theme.dart';

class FaderStrip extends StatelessWidget {
  static const Color iceBlue = Color(0xFF7FDBFF);

  final String label;
  final String? subLabel;
  final String? customName; // vertical ice-blue label on left side of fader
  final String dbText;
  final double level; // 0.0..1.0
  final double? pan; // null hides pan
  final bool mute;
  final bool solo;
  final bool selected;
  final bool showPrePost;
  final bool isPre;
  final List<bool>? muteGroups;
  final List<bool>? soloGroups;
  final List<bool>? dcaGroups;
  final bool isMaster;
  final bool isMainScale; // true: -60..+12 dB, false: -60..0 dB
  final double resetValue; // 5/6 for 0 dB on +12 dB faders, 1.0 for 0 dB on AUX/FX faders
  final VoidCallback? onSelect;
  final ValueChanged<double> onLevelChanged;
  final ValueChanged<double>? onPanChanged;
  final VoidCallback onMuteToggle;
  final VoidCallback? onSoloToggle;
  final VoidCallback? onPreToggle;

  const FaderStrip({
    super.key,
    required this.label,
    this.subLabel,
    this.customName,
    required this.dbText,
    required this.level,
    this.pan,
    required this.mute,
    this.solo = false,
    this.selected = false,
    this.showPrePost = false,
    this.isPre = false,
    this.muteGroups,
    this.soloGroups,
    this.dcaGroups,
    this.isMaster = false,
    this.isMainScale = true,
    this.resetValue = 5.0 / 6.0,
    this.onSelect,
    required this.onLevelChanged,
    this.onPanChanged,
    required this.onMuteToggle,
    this.onSoloToggle,
    this.onPreToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isMaster ? 96 : 86,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF535860) : MixerTheme.bgStrip,
        border: Border.all(
          color: selected ? MixerTheme.amber : MixerTheme.border,
          width: selected ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Column(
        children: [
          // Header
          GestureDetector(
            onTap: onSelect,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: BoxDecoration(
                color: selected ? MixerTheme.amber : const Color(0xFF2D3035),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(2)),
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.black : MixerTheme.textPrimary,
                ),
              ),
            ),
          ),
          if (subLabel != null)
            Container(
              width: double.infinity,
              color: MixerTheme.bgDarkest,
              padding: const EdgeInsets.symmetric(vertical: 1.5),
              child: Text(
                subLabel!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: MixerTheme.textSecondary,
                ),
              ),
            ),
          // Pan (double-tap resets to center 0, with center tick mark)
          if (pan != null && onPanChanged != null)
            GestureDetector(
              onDoubleTap: () => onPanChanged!(0.0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Row(
                  children: [
                    const Text('L',
                        style:
                            TextStyle(fontSize: 9, color: MixerTheme.textMuted)),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 1.8,
                            height: 11,
                            color: MixerTheme.amber.withValues(alpha: 0.75),
                          ),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 2.5,
                              thumbShape:
                                  const RoundSliderThumbShape(enabledThumbRadius: 5),
                              overlayShape:
                                  const RoundSliderOverlayShape(overlayRadius: 7),
                              activeTrackColor: MixerTheme.amber,
                              inactiveTrackColor: MixerTheme.bgDarkest,
                              thumbColor: Colors.white70,
                            ),
                            child: Slider(
                              value: pan!,
                              min: -1.0,
                              max: 1.0,
                              onChanged: onPanChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text('R',
                        style:
                            TextStyle(fontSize: 9, color: MixerTheme.textMuted)),
                  ],
                ),
              ),
            ),
          // dB Readout (click to type exact dB value)
          _EditableDbBox(
            dbText: dbText,
            isMainScale: isMainScale,
            onLevelChanged: onLevelChanged,
          ),
          // Fader + VU Meter (+ vertical custom channel name in ice blue)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              child: Row(
                children: [
                  if (customName != null && customName!.trim().isNotEmpty)
                    SizedBox(
                      width: 17,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              customName!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: iceBlue,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: _MetallicVerticalFader(
                      value: level,
                      resetValue: resetValue,
                      isMainScale: isMainScale,
                      onChanged: onLevelChanged,
                    ),
                  ),
                  const SizedBox(width: 3),
                  _VuBar(level: mute ? 0.0 : level * 0.85),
                ],
              ),
            ),
          ),
          // Mute + 4 groups
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            child: Row(
              children: [
                Expanded(
                  child: _StripToggle(
                    text: 'M',
                    active: mute,
                    activeColor: MixerTheme.meterRed,
                    onTap: onMuteToggle,
                  ),
                ),
                if (muteGroups != null) ...[
                  const SizedBox(width: 3),
                  _GroupDots(
                    values: muteGroups!,
                    square: true,
                  ),
                ],
              ],
            ),
          ),
          // Solo + 4 groups
          if (onSoloToggle != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              child: Row(
                children: [
                  Expanded(
                    child: _StripToggle(
                      text: 'S',
                      active: solo,
                      activeColor: MixerTheme.amber,
                      onTap: onSoloToggle!,
                    ),
                  ),
                  if (soloGroups != null) ...[
                    const SizedBox(width: 3),
                    _GroupDots(
                      values: soloGroups!,
                      square: false,
                    ),
                  ],
                ],
              ),
            ),
          // PRE / PST
          if (showPrePost && onPreToggle != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: _StripToggle(
                      text: 'PRE',
                      active: isPre,
                      activeColor: const Color(0xFF3498DB),
                      fontSize: 7.5,
                      onTap: onPreToggle!,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: _StripToggle(
                      text: 'PST',
                      active: !isPre,
                      activeColor: MixerTheme.amber,
                      fontSize: 7.5,
                      onTap: onPreToggle!,
                    ),
                  ),
                ],
              ),
            ),
          // DCA dots
          if (dcaGroups != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 1, 2, 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(4, (i) {
                  final on = dcaGroups![i];
                  return Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on ? MixerTheme.groupColors[i] : Colors.transparent,
                      border: Border.all(
                        color: MixerTheme.groupColors[i],
                        width: 1,
                      ),
                    ),
                  );
                }),
              ),
            )
          else
            const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _StripToggle extends StatelessWidget {
  final String text;
  final bool active;
  final Color activeColor;
  final double fontSize;
  final VoidCallback onTap;

  const _StripToggle({
    required this.text,
    required this.active,
    required this.activeColor,
    this.fontSize = 9.5,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? activeColor : MixerTheme.bgControlOff,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: active ? activeColor : MixerTheme.border,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: active ? Colors.black : MixerTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _GroupDots extends StatelessWidget {
  final List<bool> values;
  final bool square;

  const _GroupDots({required this.values, required this.square});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      height: 16,
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        children: List.generate(4, (i) {
          final color = MixerTheme.groupColors[i];
          return Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: square ? BoxShape.rectangle : BoxShape.circle,
              color: values[i] ? color : Colors.transparent,
              border: Border.all(color: color, width: 1),
            ),
          );
        }),
      ),
    );
  }
}

class _VuBar extends StatelessWidget {
  final double level;

  const _VuBar({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      decoration: BoxDecoration(
        color: MixerTheme.bgDarkest,
        borderRadius: BorderRadius.circular(2),
      ),
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        heightFactor: level.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: const LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                MixerTheme.meterGreen,
                MixerTheme.meterGreen,
                MixerTheme.meterYellow,
                MixerTheme.meterRed,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Brushed metallic silver vertical fader cap inspired by Peavey DR Series.
class _MetallicVerticalFader extends StatelessWidget {
  final double value;
  final double resetValue;
  final bool isMainScale;
  final ValueChanged<double> onChanged;

  const _MetallicVerticalFader({
    required this.value,
    required this.resetValue,
    required this.isMainScale,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final marks = isMainScale
        ? const [10.0, 5.0, 0.0, -5.0, -10.0, -20.0, -30.0]
        : const [0.0, -5.0, -10.0, -20.0, -30.0];
    final maxDb = isMainScale ? 12.0 : 0.0;
    final range = maxDb + 60.0; // 72 on MAIN, 60 on AUX/FX

    return LayoutBuilder(
      builder: (context, constraints) {
        final trackHeight = constraints.maxHeight;
        const capHeight = 32.0;
        final usable = (trackHeight - capHeight).clamp(1.0, trackHeight);

        void updateFromLocalY(double localY) {
          final norm = 1.0 - ((localY - capHeight / 2) / usable).clamp(0.0, 1.0);
          onChanged(norm);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragUpdate: (d) => updateFromLocalY(d.localPosition.dy),
          onTapDown: (d) => updateFromLocalY(d.localPosition.dy),
          onDoubleTap: () => onChanged(resetValue),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // dB scale tick marks (-30, -20, -10, -5, 0, 5, 10)
              ...marks.map((db) {
                final norm = ((db + 60.0) / range).clamp(0.0, 1.0);
                final y = (1.0 - norm) * usable + capHeight / 2;
                return Positioned(
                  top: y - 6,
                  left: 0,
                  right: 0,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 18,
                        child: Text(
                          db.toInt().toString(),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 7.5,
                            color: db == 0 ? MixerTheme.amber : MixerTheme.textMuted,
                            fontWeight: db == 0 ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Container(
                          height: db == 0 ? 1.5 : 0.8,
                          color: db == 0
                              ? MixerTheme.amber.withValues(alpha: 0.7)
                              : MixerTheme.textMuted.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              // Track slot
              Container(
                width: 4,
                height: trackHeight - 8,
                decoration: BoxDecoration(
                  color: MixerTheme.bgDarkest,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Metallic Cap
              Positioned(
                top: (1.0 - value) * usable,
                child: Container(
                  width: 38,
                  height: capHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFD5D9DE),
                        Color(0xFF9EA4AC),
                        Color(0xFF7B8188),
                        Color(0xFF9EA4AC),
                        Color(0xFFD5D9DE),
                      ],
                    ),
                    border: Border.all(color: Colors.black87, width: 1),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black54,
                        blurRadius: 3,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      height: 2,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EditableDbBox extends StatefulWidget {
  final String dbText;
  final bool isMainScale;
  final ValueChanged<double> onLevelChanged;

  const _EditableDbBox({
    required this.dbText,
    required this.isMainScale,
    required this.onLevelChanged,
  });

  @override
  State<_EditableDbBox> createState() => _EditableDbBoxState();
}

class _EditableDbBoxState extends State<_EditableDbBox> {
  bool _editing = false;
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode()
      ..addListener(() {
        if (!_focusNode.hasFocus && _editing) {
          _commit();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startEdit() {
    _controller.text = widget.dbText == '-∞' ? '' : widget.dbText.replaceAll('+', '');
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _commit() {
    final raw = _controller.text.trim().toLowerCase();
    if (raw == '-inf' || raw == '-∞' || raw == 'inf') {
      widget.onLevelChanged(0.0);
    } else {
      final parsed = double.tryParse(raw.replaceAll(',', '.'));
      if (parsed != null) {
        final maxDb = widget.isMainScale ? 12.0 : 0.0;
        final range = maxDb + 60.0;
        final clampedDb = parsed.clamp(-60.0, maxDb);
        final norm = ((clampedDb + 60.0) / range).clamp(0.0, 1.0);
        widget.onLevelChanged(norm);
      }
    }
    if (mounted) setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _editing ? null : _startEdit,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        padding: const EdgeInsets.symmetric(vertical: 1.5, horizontal: 2),
        width: double.infinity,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: MixerTheme.bgDarkest,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: _editing ? MixerTheme.amber : MixerTheme.border,
          ),
        ),
        child: _editing
            ? TextField(
                controller: _controller,
                focusNode: _focusNode,
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                  color: MixerTheme.amber,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _commit(),
              )
            : Text(
                widget.dbText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                  color: MixerTheme.textPrimary,
                ),
              ),
      ),
    );
  }
}
