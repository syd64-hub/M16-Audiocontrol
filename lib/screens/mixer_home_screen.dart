import 'dart:async';
import 'package:flutter/material.dart';
import '../models/mixer_state.dart';
import '../theme/mixer_theme.dart';
import '../widgets/eq_graph.dart';
import '../widgets/fader_strip.dart';

class MixerHomeScreen extends StatefulWidget {
  const MixerHomeScreen({super.key});

  @override
  State<MixerHomeScreen> createState() => _MixerHomeScreenState();
}

class _MixerHomeScreenState extends State<MixerHomeScreen> {
  final MixerState state = MixerState();

  @override
  void initState() {
    super.initState();
    state.addListener(_onState);
  }

  @override
  void dispose() {
    state.removeListener(_onState);
    state.dispose();
    super.dispose();
  }

  void _onState() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MixerTheme.bgDarkest,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: Row(
                children: [
                  _buildLeftBusSidebar(),
                  Expanded(
                    child: Column(
                      children: [
                        // Upper processing / overview area
                        Expanded(
                          flex: 5,
                          child: _buildUpperPanel(),
                        ),
                        // Lower fader bank
                        Expanded(
                          flex: 6,
                          child: _buildFaderBank(),
                        ),
                      ],
                    ),
                  ),
                  _buildRightSidebar(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final verActive = state.activeTab == EditTab.ver;
    return Container(
      height: 44,
      color: MixerTheme.bgPanel,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          Tooltip(
            message: 'Mostrar / Ocultar canales y pestañas',
            child: InkWell(
              onTap: () => state.setTab(verActive ? EditTab.mixer : EditTab.ver),
              child: Container(
                width: 36,
                height: 32,
                decoration: BoxDecoration(
                  color: verActive ? MixerTheme.amber : MixerTheme.bgControlOff,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: verActive ? MixerTheme.amber : MixerTheme.borderLight,
                  ),
                ),
                child: Icon(
                  verActive ? Icons.visibility : Icons.visibility_outlined,
                  size: 20,
                  color: verActive ? Colors.black : MixerTheme.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: EditTab.values
                  .where((tab) => tab != EditTab.ver && state.isTabVisible(tab))
                  .map((tab) {
                final active = state.activeTab == tab;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                  child: InkWell(
                    onTap: () => state.setTab(tab),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? MixerTheme.amber : MixerTheme.bgControlOff,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: active ? MixerTheme.amber : MixerTheme.border,
                        ),
                      ),
                      child: Text(
                        tab.label,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: active ? Colors.black : MixerTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftBusSidebar() {
    return Container(
      width: 64,
      color: MixerTheme.bgPanel,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Column(
        children: [
          const Text(
            'BUS',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
              color: MixerTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView(
              children: MixerBus.values.where(state.isBusVisible).map((bus) {
                final active = state.activeBus == bus;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: InkWell(
                    onTap: () => state.setBus(bus),
                    child: Container(
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? MixerTheme.amber : MixerTheme.bgControlOff,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: active ? MixerTheme.amber : MixerTheme.border,
                        ),
                      ),
                      child: Text(
                        bus.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: active ? Colors.black : MixerTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpperPanel() {
    switch (state.activeTab) {
      case EditTab.mixer:
        return _buildMixerOverview();
      case EditTab.input:
        return _buildInputPanel();
      case EditTab.main:
        return _buildMainPanel();
      case EditTab.fx:
        return _buildFxPanel();
      case EditTab.aux1:
        return _buildAuxPanel(0);
      case EditTab.aux2:
        return _buildAuxPanel(1);
      case EditTab.aux3:
        return _buildAuxPanel(2);
      case EditTab.aux4:
        return _buildAuxPanel(3);
      case EditTab.setup:
        return _buildSetupPanel();
      case EditTab.level:
        return _buildLevelPanel();
      case EditTab.ver:
        return _buildVerPanel();
      default:
        return Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: MixerTheme.bgRecessed,
            border: Border.all(color: MixerTheme.borderLight),
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.center,
          child: Text(
            '${state.activeTab.label} — Módulo listo para conectar con protocolo M16',
            style: const TextStyle(color: MixerTheme.textSecondary, fontSize: 13),
          ),
        );
    }
  }

  Widget _buildMixerOverview() {
    final ch = state.selectedChannel;
    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: MixerTheme.bgRecessed,
        border: Border.all(color: MixerTheme.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resumen de Canal Seleccionado: ${ch.name} (${ch.source})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: MixerTheme.amber,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _statusChip('Gain', '${ch.gainDb.toStringAsFixed(0)} dB', true),
                    _statusChip('Delay', '${ch.delayMs.toStringAsFixed(0)} ms', ch.delayMs > 0),
                    _statusChip('Gate', ch.gateEnabled ? 'ON' : 'OFF', ch.gateEnabled),
                    _statusChip('CMP', ch.cmpEnabled ? 'ON' : 'OFF', ch.cmpEnabled),
                    _statusChip('EQ', ch.eqEnabled ? 'ON' : 'OFF', ch.eqEnabled),
                    _statusChip('HPF', ch.hpEnabled ? '${ch.hpFreqHz.toInt()} Hz' : 'OFF', ch.hpEnabled),
                    _statusChip('Ducker', ch.duckerEnabled ? 'ON' : 'OFF', ch.duckerEnabled),
                    if (ch.index <= 8) ...[
                      _statusChip('Fbk Elim', (ch.fbkElim1 || ch.fbkElim2) ? 'ON' : 'OFF', ch.fbkElim1 || ch.fbkElim2),
                      _statusChip('AutoMix', ch.autoMixEnabled ? 'ON' : 'OFF', ch.autoMixEnabled),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: EqGraph(bands: ch.eqBands),
          ),
        ],
      ),
    );
  }

  static const List<double> _gateTimeSteps = [
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
    15, 20,
    30, 40, 50, 60, 70, 80, 90, 100,
    200, 300, 400, 500, 600, 700, 800, 900, 1000,
  ];

  static const List<double> _cmpRelSteps = [
    0.1, 0.15, 0.2, 0.25, 0.3, 0.35, 0.4, 0.45, 0.5,
    0.6, 0.7, 0.8, 0.9, 1.0,
    1.2, 1.4, 1.6, 1.8, 2.0,
    2.5, 3.0, 3.5, 4.0, 4.5, 5.0,
    6.0, 7.5, 10.0, 12.5, 15.0,
  ];

  static const List<double> _cmpAtkSteps = [
    0.1, 0.3, 0.5, 1,
    2, 3, 4, 5, 6, 7, 8, 9, 10,
    11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
    22, 24, 26, 28, 30,
    35, 40, 45, 50,
    60, 70, 80, 90, 100,
    120, 140, 160, 180, 200,
    250, 300,
    400, 500, 600, 700, 800, 900, 1000,
  ];

  double _nearestIn(List<double> steps, double value) {
    double best = steps.first;
    double bestDiff = (value - best).abs();
    for (final s in steps) {
      final d = (value - s).abs();
      if (d < bestDiff) {
        best = s;
        bestDiff = d;
      }
    }
    return best;
  }

  double _nearestGateTime(double value) => _nearestIn(_gateTimeSteps, value);

  Future<void> _onLinkPressed(ChannelState ch) async {
    final oddIdx = ((ch.index - 1) ~/ 2) * 2; // 0, 2, 4, ..., 14
    final oddCh = state.channels[oddIdx];
    final evenCh = state.channels[oddIdx + 1];

    if (oddCh.linked || evenCh.linked) {
      state.update(() {
        oddCh.linked = false;
        evenCh.linked = false;
      });
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MixerTheme.bgPanel,
        title: const Text('LINK Channels', style: TextStyle(color: MixerTheme.amber)),
        content: Text(
          'The link function will copy the CH.${oddCh.index} to CH.${evenCh.index}. Do you want to continue?',
          style: const TextStyle(color: MixerTheme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: MixerTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: MixerTheme.amber,
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      state.update(() {
        evenCh.source = oddCh.source;
        evenCh.phantom = oddCh.phantom;
        evenCh.polarityInv = oddCh.polarityInv;
        evenCh.gainDb = oddCh.gainDb;
        evenCh.delayMs = oddCh.delayMs;
        evenCh.gateEnabled = oddCh.gateEnabled;
        evenCh.gateThreshold = oddCh.gateThreshold;
        evenCh.gateAttackMs = oddCh.gateAttackMs;
        evenCh.gateReleaseMs = oddCh.gateReleaseMs;
        evenCh.gateHoldMs = oddCh.gateHoldMs;
        evenCh.cmpEnabled = oddCh.cmpEnabled;
        evenCh.cmpThreshold = oddCh.cmpThreshold;
        evenCh.cmpRatio = oddCh.cmpRatio;
        evenCh.cmpKnee = oddCh.cmpKnee;
        evenCh.cmpAttackMs = oddCh.cmpAttackMs;
        evenCh.cmpReleaseSec = oddCh.cmpReleaseSec;
        evenCh.eqEnabled = oddCh.eqEnabled;
        evenCh.hpEnabled = oddCh.hpEnabled;
        evenCh.hpFreqHz = oddCh.hpFreqHz;
        for (int i = 0; i < oddCh.eqBands.length; i++) {
          evenCh.eqBands[i].type = oddCh.eqBands[i].type;
          evenCh.eqBands[i].freqHz = oddCh.eqBands[i].freqHz;
          evenCh.eqBands[i].gainDb = oddCh.eqBands[i].gainDb;
          evenCh.eqBands[i].q = oddCh.eqBands[i].q;
          evenCh.eqBands[i].enabled = oddCh.eqBands[i].enabled;
        }
        oddCh.linked = true;
        evenCh.linked = true;
        // Auto-pan linked stereo pair hard L / R (still editable afterwards)
        oddCh.pan = -1.0;
        evenCh.pan = 1.0;
      });
    }
  }

  Widget _buildInputPanel() {
    final ch = state.selectedChannel;
    final ratios = List.generate(32, (i) => '${i + 1}:1');
    const eqTypes = ['Peak', 'LowShelf', 'HighShelf'];

    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: MixerTheme.bgRecessed,
        border: Border.all(color: MixerTheme.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          // Col 1: Preamp / Phantom / Polarity / Link / Source / Gain / Delay
          SizedBox(
            width: 185,
            child: ListView(
              children: [
                Text(
                  'INPUT — ${ch.name}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: MixerTheme.amber,
                  ),
                ),
                const SizedBox(height: 6),
                // Ice-blue custom channel name field
                SizedBox(
                  height: 30,
                  child: TextFormField(
                    key: ValueKey('ch_name_${ch.index}'),
                    initialValue: ch.customName,
                    onChanged: (v) => state.update(() => ch.customName = v),
                    style: const TextStyle(
                      color: FaderStrip.iceBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Channel name',
                      hintStyle: TextStyle(
                        color: FaderStrip.iceBlue.withValues(alpha: 0.5),
                        fontSize: 11,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      filled: true,
                      fillColor: MixerTheme.bgDarkest,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(3),
                        borderSide: const BorderSide(color: FaderStrip.iceBlue, width: 1.2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(3),
                        borderSide: const BorderSide(color: FaderStrip.iceBlue, width: 1.8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _miniToggle(
                      '+48V',
                      ch.phantom,
                      () => state.update(() => ch.phantom = !ch.phantom),
                      activeColor: MixerTheme.meterRed,
                    ),
                    const SizedBox(width: 4),
                    _miniToggle('INV', ch.polarityInv, () => state.update(() => ch.polarityInv = !ch.polarityInv)),
                    const SizedBox(width: 4),
                    _miniToggle('LINK', ch.linked, () => _onLinkPressed(ch)),
                  ],
                ),
                const SizedBox(height: 10),
                _groupBox(
                  title: 'SOURCE',
                  child: Row(
                    children: [
                      _miniToggle('LINE', ch.source == 'LINE', () {
                        state.update(() {
                          if (ch.source != 'LINE') {
                            ch.source = 'LINE';
                            ch.gainDb = 6.0;
                          }
                        });
                      }),
                      const SizedBox(width: 4),
                      _miniToggle('MIC', ch.source == 'MIC', () {
                        state.update(() {
                          if (ch.source != 'MIC') {
                            ch.source = 'MIC';
                            ch.gainDb = 16.0;
                          }
                        });
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _numericGainStepper(
                  label: ch.source == 'MIC' ? 'Gain [dB] (+10..+46)' : 'Gain [dB] (-18..+18)',
                  value: ch.source == 'MIC'
                      ? ch.gainDb.clamp(10.0, 46.0)
                      : ch.gainDb.clamp(-18.0, 18.0),
                  min: ch.source == 'MIC' ? 10.0 : -18.0,
                  max: ch.source == 'MIC' ? 46.0 : 18.0,
                  step: 0.5,
                  defaultValue: ch.source == 'MIC' ? 16.0 : 6.0,
                  decimals: 1,
                  suffix: ' dB',
                  showPlus: true,
                  onChanged: (v) => state.update(() => ch.gainDb = v),
                ),
                _compactSlider(
                  'Delay [ms]',
                  ch.delayMs,
                  0,
                  15,
                  (v) => state.update(() => ch.delayMs = (v * 20).round() / 20.0),
                  defaultValue: 0,
                  divisions: 300,
                  decimals: 2,
                ),
              ],
            ),
          ),
          const VerticalDivider(color: MixerTheme.border, width: 10),
          // Col 2: GATE & CMP (exact M16 ranges, light group borders)
          SizedBox(
            width: 196,
            child: ListView(
              children: [
                _groupBox(
                  title: 'GATE',
                  trailing: _miniToggle(ch.gateEnabled ? 'ON' : 'OFF', ch.gateEnabled,
                      () => state.update(() => ch.gateEnabled = !ch.gateEnabled)),
                  child: Column(
                    children: [
                      _compactSlider(
                        'THR (dBfs)',
                        ch.gateThreshold.clamp(-80, -50),
                        -80,
                        -50,
                        (v) => state.update(() => ch.gateThreshold = (v / 5).round() * 5.0),
                        defaultValue: -80,
                        divisions: 6,
                      ),
                      _compactSlider(
                        'REL (ms)',
                        ch.gateReleaseMs.clamp(1, 1000),
                        1,
                        1000,
                        (v) => state.update(() => ch.gateReleaseMs = _nearestGateTime(v)),
                        defaultValue: 200,
                      ),
                      _compactSlider(
                        'ATK (ms)',
                        ch.gateAttackMs.clamp(1, 1000),
                        1,
                        1000,
                        (v) => state.update(() => ch.gateAttackMs = _nearestGateTime(v)),
                        defaultValue: 200,
                      ),
                      _compactSlider(
                        'HOLD (ms)',
                        ch.gateHoldMs.clamp(0, 10000),
                        0,
                        10000,
                        (v) => state.update(() => ch.gateHoldMs = (v / 50).round() * 50.0),
                        defaultValue: 50,
                        divisions: 200,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                _groupBox(
                  title: 'CMP',
                  trailing: _miniToggle(ch.cmpEnabled ? 'ON' : 'OFF', ch.cmpEnabled,
                      () => state.update(() => ch.cmpEnabled = !ch.cmpEnabled)),
                  child: Column(
                    children: [
                      _compactSlider(
                        'THR (dBfs)',
                        ch.cmpThreshold.clamp(-30, 0),
                        -30,
                        0,
                        (v) => state.update(() => ch.cmpThreshold = (v * 5).round() / 5.0),
                        defaultValue: 0,
                        divisions: 150,
                        decimals: 1,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('RTO (I:O)', style: TextStyle(fontSize: 11.5, color: MixerTheme.textSecondary)),
                          DropdownButton<String>(
                            value: ratios.contains(ch.cmpRatio) ? ch.cmpRatio : '32:1',
                            isDense: true,
                            dropdownColor: MixerTheme.bgPanel,
                            style: const TextStyle(fontSize: 11.5, color: MixerTheme.textPrimary),
                            items: ratios
                                .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) state.update(() => ch.cmpRatio = v);
                            },
                          ),
                        ],
                      ),
                      _compactSlider(
                        'KNEE (%)',
                        ch.cmpKnee.clamp(0, 100),
                        0,
                        100,
                        (v) => state.update(() => ch.cmpKnee = v.roundToDouble()),
                        defaultValue: 0,
                        divisions: 100,
                        decimals: 0,
                      ),
                      _compactSlider(
                        'REL (sec)',
                        ch.cmpReleaseSec.clamp(0.1, 15.0),
                        0.1,
                        15.0,
                        (v) => state.update(() => ch.cmpReleaseSec = _nearestIn(_cmpRelSteps, v)),
                        defaultValue: 0.3,
                        decimals: 2,
                      ),
                      _compactSlider(
                        'ATK (ms)',
                        ch.cmpAttackMs.clamp(0.1, 1000.0),
                        0.1,
                        1000.0,
                        (v) => state.update(() => ch.cmpAttackMs = _nearestIn(_cmpAtkSteps, v)),
                        defaultValue: 50,
                        decimals: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(color: MixerTheme.border, width: 10),
          // Col 3: 4-Band Parametric EQ controls
          SizedBox(
            width: 205,
            child: ListView(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('EQ 1–4', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    Row(
                      children: [
                        _miniToggle('FLAT', false, () {
                          state.update(() {
                            for (final b in ch.eqBands) {
                              b.gainDb = 0;
                            }
                          });
                        }),
                        const SizedBox(width: 4),
                        _miniToggle(ch.eqEnabled ? 'ON' : 'OFF', ch.eqEnabled,
                            () => state.update(() => ch.eqEnabled = !ch.eqEnabled)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ...List.generate(ch.eqBands.length, (i) {
                  final b = ch.eqBands[i];
                  final color = MixerTheme.eqBandColors[i % MixerTheme.eqBandColors.length];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 5),
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: MixerTheme.bgPanel,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: color, width: 1.2),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'EQ ${i + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11.5,
                                color: color,
                              ),
                            ),
                            DropdownButton<String>(
                              value: eqTypes.contains(b.type) ? b.type : 'Peak',
                              isDense: true,
                              dropdownColor: MixerTheme.bgPanel,
                              style: const TextStyle(fontSize: 11, color: MixerTheme.textPrimary),
                              items: eqTypes
                                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) state.update(() => b.type = v);
                              },
                            ),
                            _miniToggle(b.enabled ? 'ON' : 'OFF', b.enabled,
                                () => state.update(() => b.enabled = !b.enabled)),
                          ],
                        ),
                        _compactSlider(
                          'Freq [Hz]',
                          b.freqHz,
                          20,
                          20000,
                          (v) => state.update(() => b.freqHz = v),
                          defaultValue: [400.0, 800.0, 1600.0, 3200.0][i],
                        ),
                        _compactSlider(
                          'Gain [dB]',
                          b.gainDb,
                          -12,
                          12,
                          (v) => state.update(() => b.gainDb = (v * 2).round() / 2.0),
                          defaultValue: 0,
                          divisions: 48,
                          showCenterMark: true,
                        ),
                        _compactSlider(
                          'Q',
                          b.q,
                          0.3,
                          20.0,
                          (v) => state.update(() => b.q = (v * 10).round() / 10.0),
                          defaultValue: 1.0,
                          divisions: 197,
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const VerticalDivider(color: MixerTheme.border, width: 10),
          // Col 4: Interactive EQ Graph + HP Filter (20–20000 Hz) + EQ Morph + FBK Elim + PST Mute
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: EqGraph(
                    bands: ch.eqBands,
                    hpFilter: ch.hpEnabled
                        ? CrossoverFilter(freqHz: ch.hpFreqHz, slopeType: 'But 12')
                        : null,
                    onBandChanged: (idx, freq, gain) {
                      state.update(() {
                        ch.eqBands[idx].freqHz = freq;
                        ch.eqBands[idx].gainDb = gain;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _miniToggle('HPF', ch.hpEnabled,
                        () => state.update(() => ch.hpEnabled = !ch.hpEnabled)),
                    const SizedBox(width: 4),
                    SizedBox(
                      width: 130,
                      child: _numericGainStepper(
                        label: '',
                        value: ch.hpFreqHz.clamp(20, 20000),
                        min: 20,
                        max: 20000,
                        step: 1,
                        defaultValue: 50,
                        decimals: 0,
                        suffix: ' Hz',
                        onChanged: (v) => state.update(() => ch.hpFreqHz = v),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _miniToggle('EQ Morph', ch.eqMorph,
                        () => state.update(() => ch.eqMorph = !ch.eqMorph)),
                    const SizedBox(width: 4),
                    _miniToggle('FBK 1', ch.fbkElim1, () {
                      state.update(() {
                        final next = !ch.fbkElim1;
                        ch.fbkElim1 = next;
                        if (next) ch.fbkElim2 = false;
                      });
                    }),
                    const SizedBox(width: 4),
                    _miniToggle('FBK 2', ch.fbkElim2, () {
                      state.update(() {
                        final next = !ch.fbkElim2;
                        ch.fbkElim2 = next;
                        if (next) ch.fbkElim1 = false;
                      });
                    }),
                    const SizedBox(width: 4),
                    _miniToggle('PST MUTE', ch.pstMute,
                        () => state.update(() => ch.pstMute = !ch.pstMute)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupBox({required String title, Widget? trailing, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: MixerTheme.bgPanel.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFF9AA4B2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: MixerTheme.amber,
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }

  Widget _buildFirMenuButton() {
    const firActions = ['Wizard', 'Import FIR', 'View FIR', 'Save FIR'];
    return Tooltip(
      message: 'Left Name: Flat; Right Name: Flat',
      child: PopupMenuButton<String>(
        color: MixerTheme.bgPanel,
        tooltip: 'Left Name: Flat; Right Name: Flat',
        onSelected: (value) => _showPresetNotice('FIR: $value'),
        itemBuilder: (context) => firActions.expand((action) {
          return [
            PopupMenuItem<String>(
              value: '$action → Left',
              child: Text('$action — Left', style: const TextStyle(fontSize: 12)),
            ),
            PopupMenuItem<String>(
              value: '$action → Right',
              child: Text('$action — Right', style: const TextStyle(fontSize: 12)),
            ),
          ];
        }).toList(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: MixerTheme.bgControlOff,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: MixerTheme.borderLight),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('FIR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              Icon(Icons.arrow_drop_down, size: 14, color: MixerTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showGeqDialog() async {
    const labels = [
      '20', '25', '31', '40', '50', '63', '80', '100', '125', '160', '200', '250',
      '315', '400', '500', '630', '800', '1k', '1.25k', '1.6k', '2k', '2.5k', '3.15k',
      '4k', '5k', '6.3k', '8k', '10k', '12.5k', '16k', '20k',
    ];
    final m = state.mainBus;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return Dialog(
            backgroundColor: MixerTheme.bgRecessed,
            insetPadding: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        'MAIN — 31-Band Graphic EQ (GEQ)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: MixerTheme.amber),
                      ),
                      const Spacer(),
                      _miniToggle('GEQ ${m.geqEnabled ? 'ON' : 'OFF'}', m.geqEnabled, () {
                        state.update(() => m.geqEnabled = !m.geqEnabled);
                        setDialogState(() {});
                      }),
                      const SizedBox(width: 6),
                      _miniToggle('GEQ FLAT', false, () {
                        state.update(() => m.geqBands = List.filled(31, 0.0));
                        setDialogState(() {});
                      }),
                      const SizedBox(width: 6),
                      _miniToggle('Load GEQ', false, () => _showPresetNotice('Load GEQ')),
                      const SizedBox(width: 6),
                      _miniToggle('Save GEQ', false, () => _showPresetNotice('Save GEQ')),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(Icons.close, color: MixerTheme.textPrimary),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(31, (i) {
                          final val = m.geqBands[i];
                          return Container(
                            width: 38,
                            margin: const EdgeInsets.symmetric(horizontal: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: MixerTheme.bgPanel,
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(color: MixerTheme.border),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  val == 0 ? '0' : val.toStringAsFixed(1),
                                  style: const TextStyle(fontSize: 9.5, fontFamily: 'monospace'),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onDoubleTap: () {
                                      state.update(() => m.geqBands[i] = 0.0);
                                      setDialogState(() {});
                                    },
                                    child: RotatedBox(
                                      quarterTurns: 3,
                                      child: Slider(
                                        value: val.clamp(-12, 12),
                                        min: -12,
                                        max: 12,
                                        divisions: 48,
                                        activeColor: MixerTheme.amber,
                                        onChanged: (v) {
                                          state.update(() => m.geqBands[i] = (v * 2).round() / 2.0);
                                          setDialogState(() {});
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  labels[i],
                                  style: const TextStyle(fontSize: 9, color: MixerTheme.textSecondary),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainPanel() {
    final m = state.mainBus;
    final ratios = List.generate(32, (i) => '${i + 1}:1');
    const eqTypes = ['Peak', 'HighShelf', 'LowShelf'];
    const mainSlopes = [
      'Bypass',
      '-6dB/Oct BW',
      '-12dB/Oct BW',
      '-12dB/Oct LR',
      '-18dB/Oct BW',
      '-24dB/Oct BW',
      '-24dB/Oct LR',
    ];

    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: MixerTheme.bgRecessed,
        border: Border.all(color: MixerTheme.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          // Col 1: Polarity, Delay, DYN (boxed), CMP (boxed)
          SizedBox(
            width: 196,
            child: ListView(
              children: [
                Row(
                  children: [
                    const Text('POLARITY', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: MixerTheme.textSecondary)),
                    const SizedBox(width: 8),
                    _miniToggle('INV', m.polarityInv, () => state.update(() => m.polarityInv = !m.polarityInv)),
                  ],
                ),
                const SizedBox(height: 6),
                _compactSlider(
                  'Delay [ms]',
                  m.delayMs.clamp(0, 150),
                  0,
                  150,
                  (v) => state.update(() => m.delayMs = (v * 20).round() / 20.0),
                  defaultValue: 0,
                  decimals: 2,
                ),
                const SizedBox(height: 6),
                _groupBox(
                  title: 'DYN FILTER',
                  trailing: _miniToggle(m.dynFilterEnabled ? 'ON' : 'OFF', m.dynFilterEnabled,
                      () => state.update(() => m.dynFilterEnabled = !m.dynFilterEnabled)),
                  child: Column(
                    children: [
                      _compactSlider('Lo-Boost %', m.loBoostPct, 0, 100,
                          (v) => state.update(() => m.loBoostPct = v.roundToDouble()),
                          defaultValue: 0, divisions: 100, decimals: 0),
                      _compactSlider('Hi-Boost %', m.hiBoostPct, 0, 100,
                          (v) => state.update(() => m.hiBoostPct = v.roundToDouble()),
                          defaultValue: 0, divisions: 100, decimals: 0),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                _groupBox(
                  title: 'CMP',
                  trailing: _miniToggle(m.cmpEnabled ? 'ON' : 'OFF', m.cmpEnabled,
                      () => state.update(() => m.cmpEnabled = !m.cmpEnabled)),
                  child: Column(
                    children: [
                      _compactSlider('THR (dBfs)', m.cmpThreshold.clamp(-30, 0), -30, 0,
                          (v) => state.update(() => m.cmpThreshold = (v * 5).round() / 5.0),
                          defaultValue: 0, divisions: 150, decimals: 1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('RTO (I:O)', style: TextStyle(fontSize: 11.5, color: MixerTheme.textSecondary)),
                          DropdownButton<String>(
                            value: ratios.contains(m.cmpRatio) ? m.cmpRatio : '32:1',
                            isDense: true,
                            dropdownColor: MixerTheme.bgPanel,
                            style: const TextStyle(fontSize: 11.5, color: MixerTheme.textPrimary),
                            items: ratios.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                            onChanged: (v) {
                              if (v != null) state.update(() => m.cmpRatio = v);
                            },
                          ),
                        ],
                      ),
                      _compactSlider('KNEE (%)', m.cmpKnee.clamp(0, 100), 0, 100,
                          (v) => state.update(() => m.cmpKnee = v.roundToDouble()),
                          defaultValue: 0, divisions: 100, decimals: 0),
                      _compactSlider('REL (sec)', m.cmpReleaseSec.clamp(0.1, 15.0), 0.1, 15.0,
                          (v) => state.update(() => m.cmpReleaseSec = _nearestIn(_cmpRelSteps, v)),
                          defaultValue: 0.3, decimals: 2),
                      _compactSlider('ATK (ms)', m.cmpAttackMs.clamp(0.1, 1000.0), 0.1, 1000.0,
                          (v) => state.update(() => m.cmpAttackMs = _nearestIn(_cmpAtkSteps, v)),
                          defaultValue: 50, decimals: 1),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(color: MixerTheme.border, width: 10),
          // Col 2: 8-Band EQ Controls (exact 20-20000 step 1, gain -12..12 step 0.5, Q 0.3..20 step 0.1)
          SizedBox(
            width: 205,
            child: ListView(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('EQ 1–8', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    Row(
                      children: [
                        _miniToggle('FLAT', false, () {
                          state.update(() {
                            for (final b in m.eqBands) {
                              b.gainDb = 0;
                            }
                          });
                        }),
                        const SizedBox(width: 4),
                        _miniToggle(m.eqEnabled ? 'ON' : 'OFF', m.eqEnabled,
                            () => state.update(() => m.eqEnabled = !m.eqEnabled)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ...List.generate(m.eqBands.length, (i) {
                  final b = m.eqBands[i];
                  final color = MixerTheme.eqBandColors[i % MixerTheme.eqBandColors.length];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: MixerTheme.bgPanel,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: color, width: 1.1),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('EQ ${i + 1}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: color)),
                            DropdownButton<String>(
                              value: eqTypes.contains(b.type) ? b.type : 'Peak',
                              isDense: true,
                              dropdownColor: MixerTheme.bgPanel,
                              style: const TextStyle(fontSize: 10.5, color: MixerTheme.textPrimary),
                              items: eqTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                              onChanged: (v) {
                                if (v != null) state.update(() => b.type = v);
                              },
                            ),
                            _miniToggle(b.enabled ? 'ON' : 'OFF', b.enabled,
                                () => state.update(() => b.enabled = !b.enabled)),
                          ],
                        ),
                        _compactSlider('Freq [Hz]', b.freqHz, 20, 20000,
                            (v) => state.update(() => b.freqHz = v.roundToDouble()),
                            defaultValue: 1000, decimals: 0),
                        _compactSlider('Gain [dB]', b.gainDb, -12, 12,
                            (v) => state.update(() => b.gainDb = (v * 2).round() / 2.0),
                            defaultValue: 0, divisions: 48, showCenterMark: true),
                        _compactSlider('Q', b.q, 0.3, 20.0,
                            (v) => state.update(() => b.q = (v * 10).round() / 10.0),
                            defaultValue: 1.0, divisions: 197),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const VerticalDivider(color: MixerTheme.border, width: 10),
          // Col 3: Graph + GEQ / VIEW / EDIT / Ext IR / FIR / FBK + HPF/LPF with Slope/Type
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: EqGraph(
                    bands: m.eqBands,
                    geqBands: (m.geqEnabled && m.geqView) ? m.geqBands : null,
                    hpFilter: m.hpFilter,
                    lpFilter: m.lpFilter,
                    onBandChanged: (idx, freq, gain) {
                      state.update(() {
                        m.eqBands[idx].freqHz = freq.roundToDouble();
                        m.eqBands[idx].gainDb = gain;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _miniToggle('GEQ', m.geqEnabled, () => state.update(() => m.geqEnabled = !m.geqEnabled)),
                    _miniToggle('VIEW', m.geqView, () => state.update(() => m.geqView = !m.geqView)),
                    _miniToggle('EDIT', false, _showGeqDialog),
                    const SizedBox(width: 4),
                    const Tooltip(
                      message: 'FLAT',
                      child: Text('Ext IR', style: TextStyle(fontSize: 11, color: MixerTheme.textSecondary)),
                    ),
                    Tooltip(
                      message: 'Import IR',
                      child: InkWell(
                        onTap: () => _showPresetNotice('Import IR'),
                        child: const Icon(Icons.folder_open, size: 18, color: MixerTheme.textPrimary),
                      ),
                    ),
                    Tooltip(
                      message: 'Enable/disable external IR plot',
                      child: _miniToggle(m.extIrEnabled ? 'ON' : 'OFF', m.extIrEnabled,
                          () => state.update(() => m.extIrEnabled = !m.extIrEnabled)),
                    ),
                    const SizedBox(width: 4),
                    _buildFirMenuButton(),
                    _miniToggle(m.firEnabled ? 'ON' : 'OFF', m.firEnabled,
                        () => state.update(() => m.firEnabled = !m.firEnabled)),
                    const SizedBox(width: 4),
                    _miniToggle('FBK Eliminator', m.fbkElimEnabled,
                        () => state.update(() => m.fbkElimEnabled = !m.fbkElimEnabled)),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    _miniToggle('HPF', m.hpFilter.slopeType != 'Bypass', () {
                      state.update(() {
                        m.hpFilter.slopeType = m.hpFilter.slopeType == 'Bypass' ? '-12dB/Oct BW' : 'Bypass';
                      });
                    }),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _numericGainStepper(
                        label: '',
                        value: m.hpFilter.freqHz.clamp(20, 20000),
                        min: 20,
                        max: 20000,
                        step: 1,
                        defaultValue: 100,
                        decimals: 0,
                        suffix: ' Hz',
                        onChanged: (v) => state.update(() => m.hpFilter.freqHz = v),
                      ),
                    ),
                    const SizedBox(width: 4),
                    DropdownButton<String>(
                      value: mainSlopes.contains(m.hpFilter.slopeType) ? m.hpFilter.slopeType : 'Bypass',
                      isDense: true,
                      dropdownColor: MixerTheme.bgPanel,
                      style: const TextStyle(fontSize: 10.5, color: MixerTheme.textPrimary),
                      items: mainSlopes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) {
                        if (v != null) state.update(() => m.hpFilter.slopeType = v);
                      },
                    ),
                    const SizedBox(width: 8),
                    _miniToggle('LPF', m.lpFilter.slopeType != 'Bypass', () {
                      state.update(() {
                        m.lpFilter.slopeType = m.lpFilter.slopeType == 'Bypass' ? '-12dB/Oct BW' : 'Bypass';
                      });
                    }),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _numericGainStepper(
                        label: '',
                        value: m.lpFilter.freqHz.clamp(20, 20000),
                        min: 20,
                        max: 20000,
                        step: 1,
                        defaultValue: 10000,
                        decimals: 0,
                        suffix: ' Hz',
                        onChanged: (v) => state.update(() => m.lpFilter.freqHz = v),
                      ),
                    ),
                    const SizedBox(width: 4),
                    DropdownButton<String>(
                      value: mainSlopes.contains(m.lpFilter.slopeType) ? m.lpFilter.slopeType : 'Bypass',
                      isDense: true,
                      dropdownColor: MixerTheme.bgPanel,
                      style: const TextStyle(fontSize: 10.5, color: MixerTheme.textPrimary),
                      items: mainSlopes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) {
                        if (v != null) state.update(() => m.lpFilter.slopeType = v);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuxPanel(int auxIndex) {
    final aux = state.auxBuses[auxIndex];
    final ratios = List.generate(32, (i) => '${i + 1}:1');
    const eqTypes = ['Peak', 'HighShelf', 'LowShelf'];

    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: MixerTheme.bgRecessed,
        border: Border.all(color: MixerTheme.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          // Col 1: POLARITY, DELAY, CMP
          SizedBox(
            width: 190,
            child: ListView(
              children: [
                Row(
                  children: [
                    Text(
                      auxIndex == 3 ? 'SUBW / AUX4' : 'AUX ${auxIndex + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                        color: auxIndex == 3 ? const Color(0xFF9B59B6) : MixerTheme.amber,
                      ),
                    ),
                    const Spacer(),
                    _miniToggle('INV', aux.polarityInv,
                        () => state.update(() => aux.polarityInv = !aux.polarityInv)),
                  ],
                ),
                const SizedBox(height: 6),
                _compactSlider(
                  'Delay [ms]',
                  aux.delayMs.clamp(0, 150),
                  0,
                  150,
                  (v) => state.update(() => aux.delayMs = (v * 20).round() / 20.0),
                  defaultValue: 0,
                  decimals: 2,
                ),
                const Divider(color: MixerTheme.border, height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('CMP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    _miniToggle(aux.cmpEnabled ? 'ON' : 'OFF', aux.cmpEnabled,
                        () => state.update(() => aux.cmpEnabled = !aux.cmpEnabled)),
                  ],
                ),
                _compactSlider('THR (dBfs)', aux.cmpThreshold.clamp(-30, 0), -30, 0,
                    (v) => state.update(() => aux.cmpThreshold = (v * 5).round() / 5.0),
                    defaultValue: 0, divisions: 150, decimals: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('RTO (I:O)', style: TextStyle(fontSize: 11.5, color: MixerTheme.textSecondary)),
                    DropdownButton<String>(
                      value: ratios.contains(aux.cmpRatio) ? aux.cmpRatio : '32:1',
                      isDense: true,
                      dropdownColor: MixerTheme.bgPanel,
                      style: const TextStyle(fontSize: 11.5, color: MixerTheme.textPrimary),
                      items: ratios.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                      onChanged: (v) {
                        if (v != null) state.update(() => aux.cmpRatio = v);
                      },
                    ),
                  ],
                ),
                _compactSlider('KNEE (%)', aux.cmpKnee.clamp(0, 100), 0, 100,
                    (v) => state.update(() => aux.cmpKnee = v.roundToDouble()),
                    defaultValue: 0, divisions: 100, decimals: 0),
                _compactSlider('REL (sec)', aux.cmpReleaseSec.clamp(0.1, 15.0), 0.1, 15.0,
                    (v) => state.update(() => aux.cmpReleaseSec = _nearestIn(_cmpRelSteps, v)),
                    defaultValue: 0.3, decimals: 2),
                _compactSlider('ATK (ms)', aux.cmpAttackMs.clamp(0.1, 1000.0), 0.1, 1000.0,
                    (v) => state.update(() => aux.cmpAttackMs = _nearestIn(_cmpAtkSteps, v)),
                    defaultValue: 50, decimals: 1),
              ],
            ),
          ),
          const VerticalDivider(color: MixerTheme.border, width: 10),
          // Col 2: FEEDBACK ELIMINATOR + 3-Band EQ
          SizedBox(
            width: 210,
            child: ListView(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('FBK ELIM', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    _miniToggle(aux.fbkElimEnabled ? 'ON' : 'OFF', aux.fbkElimEnabled,
                        () => state.update(() => aux.fbkElimEnabled = !aux.fbkElimEnabled)),
                  ],
                ),
                const SizedBox(height: 4),
                _numericGainStepper(
                  label: 'Freq Disp [Hz]',
                  value: aux.fbkFreqDispHz.clamp(2, 8),
                  min: 2,
                  max: 8,
                  step: 0.5,
                  defaultValue: 5,
                  decimals: 1,
                  suffix: ' Hz',
                  onChanged: (v) => state.update(() => aux.fbkFreqDispHz = v),
                ),
                const Divider(color: MixerTheme.border, height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('EQ 1–3', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    Row(
                      children: [
                        _miniToggle('FLAT', false, () {
                          state.update(() {
                            for (final b in aux.eqBands) {
                              b.gainDb = 0;
                            }
                          });
                        }),
                        const SizedBox(width: 4),
                        _miniToggle(aux.eqEnabled ? 'ON' : 'OFF', aux.eqEnabled,
                            () => state.update(() => aux.eqEnabled = !aux.eqEnabled)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ...List.generate(aux.eqBands.length, (i) {
                  final b = aux.eqBands[i];
                  final color = MixerTheme.eqBandColors[i % MixerTheme.eqBandColors.length];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: MixerTheme.bgPanel,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: color, width: 1.1),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('EQ ${i + 1}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: color)),
                            DropdownButton<String>(
                              value: eqTypes.contains(b.type) ? b.type : 'Peak',
                              isDense: true,
                              dropdownColor: MixerTheme.bgPanel,
                              style: const TextStyle(fontSize: 10.5, color: MixerTheme.textPrimary),
                              items: eqTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                              onChanged: (v) {
                                if (v != null) state.update(() => b.type = v);
                              },
                            ),
                            _miniToggle(b.enabled ? 'ON' : 'OFF', b.enabled,
                                () => state.update(() => b.enabled = !b.enabled)),
                          ],
                        ),
                        _compactSlider('Freq [Hz]', b.freqHz, 20, 20000,
                            (v) => state.update(() => b.freqHz = v), defaultValue: [400.0, 800.0, 1600.0][i]),
                        _compactSlider('Gain [dB]', b.gainDb, -12, 12,
                            (v) => state.update(() => b.gainDb = (v * 2).round() / 2.0),
                            defaultValue: 0, divisions: 48, showCenterMark: true),
                        _compactSlider('Q', b.q, 0.3, 20.0,
                            (v) => state.update(() => b.q = (v * 10).round() / 10.0),
                            defaultValue: 1.0, divisions: 197),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const VerticalDivider(color: MixerTheme.border, width: 10),
          // Col 3: Graph + HPF / LPF / GRAPHIC EQ / Ext IR
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: EqGraph(
                    bands: aux.eqBands,
                    hpFilter: aux.hpFilter,
                    lpFilter: aux.lpFilter,
                    onBandChanged: (idx, freq, gain) {
                      state.update(() {
                        aux.eqBands[idx].freqHz = freq;
                        aux.eqBands[idx].gainDb = gain;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _miniToggle('HPF', aux.hpFilter.slopeType != 'Bypass', () {
                      state.update(() {
                        aux.hpFilter.slopeType = aux.hpFilter.slopeType == 'Bypass' ? 'But 12' : 'Bypass';
                      });
                    }),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _numericGainStepper(
                        label: '',
                        value: aux.hpFilter.freqHz.clamp(20, 20000),
                        min: 20,
                        max: 20000,
                        step: 1,
                        defaultValue: 100,
                        decimals: 0,
                        suffix: ' Hz',
                        onChanged: (v) => state.update(() => aux.hpFilter.freqHz = v),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _miniToggle('LPF', aux.lpFilter.slopeType != 'Bypass', () {
                      state.update(() {
                        aux.lpFilter.slopeType = aux.lpFilter.slopeType == 'Bypass' ? 'But 12' : 'Bypass';
                      });
                    }),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _numericGainStepper(
                        label: '',
                        value: aux.lpFilter.freqHz.clamp(20, 20000),
                        min: 20,
                        max: 20000,
                        step: 1,
                        defaultValue: 10000,
                        decimals: 0,
                        suffix: ' Hz',
                        onChanged: (v) => state.update(() => aux.lpFilter.freqHz = v),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _miniToggle('GEQ', aux.geqEnabled,
                        () => state.update(() => aux.geqEnabled = !aux.geqEnabled)),
                    const SizedBox(width: 4),
                    _miniToggle('Ext IR', aux.extIrEnabled,
                        () => state.update(() => aux.extIrEnabled = !aux.extIrEnabled)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupPanel() {
    const setupMenu = [
      'CONNECTION',
      'ACCESS POINT',
      'WLAN',
      'LAN',
      'FW UPDATE',
      'NAME EDIT',
    ];
    final devices = [
      ['192.168.0.100', 'LAN', 'M16A', 'M16', '6935390C342F', 'Off-line'],
      ['192.168.0.1', 'WLAN', 'M16A', 'M16', '6935390C342F', 'Off-line'],
    ];

    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: MixerTheme.bgRecessed,
        border: Border.all(color: MixerTheme.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          // Device table + Host Address + SEARCH
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: MixerTheme.bgDarkest,
                      border: Border.all(color: MixerTheme.borderLight),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      children: [
                        Container(
                          color: MixerTheme.bgPanel,
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                          child: const Row(
                            children: [
                              Expanded(flex: 2, child: Text('IP ADDRESS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              Expanded(child: Text('MODE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              Expanded(child: Text('MODEL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              Expanded(child: Text('NAME', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              Expanded(flex: 2, child: Text('UNIQUE ID', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              Expanded(child: Text('STATUS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            ],
                          ),
                        ),
                        ...devices.map((row) {
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                            decoration: const BoxDecoration(
                              border: Border(bottom: BorderSide(color: MixerTheme.border)),
                            ),
                            child: Row(
                              children: [
                                Expanded(flex: 2, child: Text(row[0], style: const TextStyle(fontSize: 11, fontFamily: 'monospace'))),
                                Expanded(child: Text(row[1], style: const TextStyle(fontSize: 11))),
                                Expanded(child: Text(row[2], style: const TextStyle(fontSize: 11))),
                                Expanded(child: Text(row[3], style: const TextStyle(fontSize: 11))),
                                Expanded(flex: 2, child: Text(row[4], style: const TextStyle(fontSize: 10.5, fontFamily: 'monospace'))),
                                Expanded(child: Text(row[5], style: const TextStyle(fontSize: 11, color: MixerTheme.textSecondary))),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: MixerTheme.bgPanel,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: MixerTheme.borderLight),
                      ),
                      child: const Text(
                        'Host Address: 192.168.10.3',
                        style: TextStyle(fontSize: 11.5, fontFamily: 'monospace'),
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MixerTheme.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      onPressed: () => _showPresetNotice('Searching for Marani M16...'),
                      icon: const Icon(Icons.search, size: 18),
                      label: const Text('SEARCH', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Right SETUP menu buttons
          SizedBox(
            width: 130,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: setupMenu.asMap().entries.map((entry) {
                final active = entry.key == 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _miniToggle(
                    entry.value,
                    active,
                    () => _showPresetNotice('SETUP: ${entry.value}'),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelPanel() {
    const outLabels = ['1', '2', '3', '4', '5', '6'];
    const outNames = ['Aux1', 'Aux2', 'Aux3', 'SUBW', 'MAIN L', 'MAIN R'];
    const routingRows = [
      ['MAIN L', 'MAIN R', 'Aux3', 'SUBW', 'Aux1', 'Aux2'],
      ['—', 'MAIN L+R', 'Aux3', 'SUBW', 'Aux1', 'Aux2'],
      ['Aux1', 'Aux2', 'MAIN L', 'MAIN R', 'Aux3', 'SUBW'],
      ['Aux1', 'Aux2', '—', 'MAIN L+R', 'Aux3', 'SUBW'],
    ];
    const violet = Color(0xFF9B59B6);

    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: MixerTheme.bgRecessed,
        border: Border.all(color: MixerTheme.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OUTPUT ROUTING',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: MixerTheme.amber,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: MixerTheme.bgPanel,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: MixerTheme.borderLight),
                  ),
                  child: Column(
                    children: [
                      // 6 larger properly drawn 3-pin XLR connectors
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(6, (i) {
                          final Color ringColor = i >= 4
                              ? MixerTheme.amber
                              : (i == 3 ? violet : MixerTheme.borderLight);
                          final Color labelColor = i >= 4
                              ? MixerTheme.amber
                              : (i == 3 ? violet : MixerTheme.textPrimary);
                          return Column(
                            children: [
                              CustomPaint(
                                size: const Size(54, 54),
                                painter: _XlrJackPainter(ringColor: ringColor),
                              ),
                              const SizedBox(height: 4),
                              Text(outLabels[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              Text(outNames[i],
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: labelColor)),
                            ],
                          );
                        }),
                      ),
                      const Divider(color: MixerTheme.border, height: 16),
                      // Routing matrix table
                      ...routingRows.map((row) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: row
                                .map((cell) => SizedBox(
                                      width: 60,
                                      child: Text(
                                        cell,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: cell == 'SUBW' ? violet : MixerTheme.textSecondary,
                                          fontWeight: cell == 'SUBW' ? FontWeight.bold : FontWeight.normal,
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Working AUX1-AUX4 output faders (-inf, -60 to +12 dB, default -20 dB)
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (i) {
                final lvl = state.auxOutLevels[i];
                final muted = state.auxOutMutes[i];
                return FaderStrip(
                  label: i == 3 ? 'SUBW' : 'AUX${i + 1}',
                  subLabel: 'OUT ${i + 1}',
                  dbText: _formatSendDb(lvl, isMainBus: true),
                  level: lvl,
                  mute: muted,
                  isMainScale: true,
                  resetValue: 5.0 / 6.0,
                  onLevelChanged: (v) => state.update(() => state.auxOutLevels[i] = v),
                  onMuteToggle: () => state.update(() => state.auxOutMutes[i] = !state.auxOutMutes[i]),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _crossoverBadge(String label, CrossoverFilter filter) {
    return InkWell(
      onTap: () {
        state.update(() {
          const slopes = ['Bypass', 'But 12', 'But 24', 'LR 12', 'LR 24'];
          final next = (slopes.indexOf(filter.slopeType) + 1) % slopes.length;
          filter.slopeType = slopes[next];
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: filter.slopeType != 'Bypass'
              ? MixerTheme.amberDim
              : MixerTheme.bgControlOff,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: filter.slopeType != 'Bypass'
                ? MixerTheme.amber
                : MixerTheme.borderLight,
          ),
        ),
        child: Text(
          '$label ${filter.freqHz.toInt()}Hz (${filter.slopeType})',
          style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  static const List<double> _reverbDecaySteps = [
    0.5, 0.55, 0.6, 0.65, 0.7, 0.75, 0.8, 0.85, 0.9, 0.95, 1.0,
    1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 2.0,
    2.2, 2.4, 2.6, 2.8, 3.0,
    3.5, 4.0,
    5.0, 6.0, 7.0, 8.0,
  ];

  static const List<double> _roomDecaySteps = [
    0.7, 0.75, 0.8, 0.85, 0.9, 0.95, 1.0,
    1.1, 1.2, 1.3, 1.4, 1.5,
  ];

  Widget _numericGainStepper({
    required String label,
    required double value,
    required double min,
    required double max,
    required double step,
    required double defaultValue,
    required ValueChanged<double> onChanged,
    int decimals = 1,
    String suffix = '',
    bool showPlus = false,
  }) {
    final text = '${showPlus && value >= 0 ? '+' : ''}${value.toStringAsFixed(decimals)}$suffix';
    return _NumericStepperField(
      label: label,
      displayText: text,
      value: value,
      min: min,
      max: max,
      step: step,
      defaultValue: defaultValue,
      onChanged: onChanged,
    );
  }

  Widget _buildFxPanel() {
    final fx = state.fx;
    const fxSlopes = ['Bypass', '-6 dB/Oct', '-12 dB/Oct'];
    const roomTypes = ['Small Room', 'Mid Room', 'Large Room'];

    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: MixerTheme.bgRecessed,
        border: Border.all(color: MixerTheme.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          // FX1: REVERB (expanded with HP/LP + 3-band EQ)
          Expanded(
            flex: 2,
            child: _fxCard('FX1: REVERB', [
              _compactSlider(
                'Density [%]',
                fx.reverbDensity,
                0,
                100,
                (v) => state.update(() => fx.reverbDensity = v.roundToDouble()),
                defaultValue: 50,
                divisions: 100,
                decimals: 0,
              ),
              _compactSlider(
                'Decay [sec]',
                fx.reverbDecaySec.clamp(0.5, 8.0),
                0.5,
                8.0,
                (v) => state.update(() => fx.reverbDecaySec = _nearestIn(_reverbDecaySteps, v)),
                defaultValue: 0.5,
                decimals: 2,
              ),
              _compactSlider(
                'PreDelay [ms]',
                fx.reverbPreDelayMs,
                0,
                125,
                (v) => state.update(() => fx.reverbPreDelayMs = (v * 20).round() / 20.0),
                defaultValue: 10,
                decimals: 2,
              ),
              const Divider(color: MixerTheme.border, height: 8),
              // HP & LP Filters
              Row(
                children: [
                  Expanded(
                    child: _compactSlider(
                      'HP Filter [Hz]',
                      fx.reverbHp.freqHz,
                      20,
                      20000,
                      (v) => state.update(() => fx.reverbHp.freqHz = v),
                      defaultValue: 250,
                      decimals: 0,
                    ),
                  ),
                  const SizedBox(width: 6),
                  DropdownButton<String>(
                    value: fxSlopes.contains(fx.reverbHp.slopeType) ? fx.reverbHp.slopeType : 'Bypass',
                    isDense: true,
                    dropdownColor: MixerTheme.bgPanel,
                    style: const TextStyle(fontSize: 10.5, color: MixerTheme.textPrimary),
                    items: fxSlopes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) {
                      if (v != null) state.update(() => fx.reverbHp.slopeType = v);
                    },
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _compactSlider(
                      'LP Filter [Hz]',
                      fx.reverbLp.freqHz,
                      20,
                      20000,
                      (v) => state.update(() => fx.reverbLp.freqHz = v),
                      defaultValue: 6000,
                      decimals: 0,
                    ),
                  ),
                  const SizedBox(width: 6),
                  DropdownButton<String>(
                    value: fxSlopes.contains(fx.reverbLp.slopeType) ? fx.reverbLp.slopeType : 'Bypass',
                    isDense: true,
                    dropdownColor: MixerTheme.bgPanel,
                    style: const TextStyle(fontSize: 10.5, color: MixerTheme.textPrimary),
                    items: fxSlopes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) {
                      if (v != null) state.update(() => fx.reverbLp.slopeType = v);
                    },
                  ),
                ],
              ),
              const Divider(color: MixerTheme.border, height: 8),
              // 3-band EQ
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('EQ 3-BAND', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  _miniToggle(fx.reverbEqEnabled ? 'ON' : 'OFF', fx.reverbEqEnabled,
                      () => state.update(() => fx.reverbEqEnabled = !fx.reverbEqEnabled)),
                ],
              ),
              const SizedBox(height: 4),
              ...List.generate(fx.reverbEqBands.length, (i) {
                final b = fx.reverbEqBands[i];
                final color = MixerTheme.eqBandColors[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: MixerTheme.bgRecessed,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: color, width: 1),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('EQ ${i + 1}', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: color)),
                          _miniToggle(b.enabled ? 'ON' : 'OFF', b.enabled,
                              () => state.update(() => b.enabled = !b.enabled)),
                        ],
                      ),
                      _compactSlider('Freq [Hz]', b.freqHz, 20, 20000,
                          (v) => state.update(() => b.freqHz = v), defaultValue: [500.0, 1000.0, 2000.0][i]),
                      _compactSlider('Gain [dB]', b.gainDb, -12, 12,
                          (v) => state.update(() => b.gainDb = (v * 2).round() / 2.0),
                          defaultValue: 0, divisions: 48, showCenterMark: true),
                      _compactSlider('Q', b.q, 0.3, 20,
                          (v) => state.update(() => b.q = (v * 10).round() / 10.0),
                          defaultValue: 1.0, divisions: 197),
                    ],
                  ),
                );
              }),
            ]),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 2,
            child: _fxCard('FX2: DELAY', [
              Row(
                children: [
                  _miniToggle('BPM', false, () => _showPresetNotice('BPM Calculator')),
                  const SizedBox(width: 4),
                  _miniToggle('TAP', true, () => _showPresetNotice('TAP Tempo')),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _numericGainStepper(
                      label: 'Delay [ms]',
                      value: fx.delayMs.clamp(0, 680),
                      min: 0,
                      max: 680,
                      step: 0.05,
                      defaultValue: 100,
                      decimals: 2,
                      onChanged: (v) => state.update(() => fx.delayMs = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _numericGainStepper(
                label: 'Feedback [%]',
                value: fx.delayFeedback.clamp(0, 100),
                min: 0,
                max: 100,
                step: 1,
                defaultValue: 50,
                decimals: 0,
                suffix: ' %',
                onChanged: (v) => state.update(() => fx.delayFeedback = v),
              ),
              const Divider(color: MixerTheme.border, height: 8),
              Row(
                children: [
                  Expanded(
                    child: _numericGainStepper(
                      label: 'HPF [Hz]',
                      value: fx.delayHp.freqHz.clamp(20, 20000),
                      min: 20,
                      max: 20000,
                      step: 1,
                      defaultValue: 250,
                      decimals: 0,
                      onChanged: (v) => state.update(() => fx.delayHp.freqHz = v),
                    ),
                  ),
                  const SizedBox(width: 4),
                  DropdownButton<String>(
                    value: fxSlopes.contains(fx.delayHp.slopeType) ? fx.delayHp.slopeType : 'Bypass',
                    isDense: true,
                    dropdownColor: MixerTheme.bgPanel,
                    style: const TextStyle(fontSize: 10, color: MixerTheme.textPrimary),
                    items: fxSlopes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) {
                      if (v != null) state.update(() => fx.delayHp.slopeType = v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: _numericGainStepper(
                      label: 'LPF [Hz]',
                      value: fx.delayLp.freqHz.clamp(20, 20000),
                      min: 20,
                      max: 20000,
                      step: 1,
                      defaultValue: 4000,
                      decimals: 0,
                      onChanged: (v) => state.update(() => fx.delayLp.freqHz = v),
                    ),
                  ),
                  const SizedBox(width: 4),
                  DropdownButton<String>(
                    value: fxSlopes.contains(fx.delayLp.slopeType) ? fx.delayLp.slopeType : 'Bypass',
                    isDense: true,
                    dropdownColor: MixerTheme.bgPanel,
                    style: const TextStyle(fontSize: 10, color: MixerTheme.textPrimary),
                    items: fxSlopes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) {
                      if (v != null) state.update(() => fx.delayLp.slopeType = v);
                    },
                  ),
                ],
              ),
              const Divider(color: MixerTheme.border, height: 8),
              _miniToggle('EQ Peak', fx.delayEqEnabled,
                  () => state.update(() => fx.delayEqEnabled = !fx.delayEqEnabled)),
              const SizedBox(height: 4),
              _numericGainStepper(
                label: 'Freq [Hz]',
                value: fx.delayEqBand.freqHz.clamp(20, 20000),
                min: 20,
                max: 20000,
                step: 1,
                defaultValue: 1000,
                decimals: 0,
                onChanged: (v) => state.update(() => fx.delayEqBand.freqHz = v),
              ),
              const SizedBox(height: 4),
              _numericGainStepper(
                label: 'Gain [dB]',
                value: fx.delayEqBand.gainDb.clamp(-12, 12),
                min: -12,
                max: 12,
                step: 0.5,
                defaultValue: 0,
                decimals: 1,
                showPlus: true,
                onChanged: (v) => state.update(() => fx.delayEqBand.gainDb = v),
              ),
              const SizedBox(height: 4),
              _numericGainStepper(
                label: 'Q',
                value: fx.delayEqBand.q.clamp(0.3, 20),
                min: 0.3,
                max: 20,
                step: 0.1,
                defaultValue: 1.0,
                decimals: 1,
                onChanged: (v) => state.update(() => fx.delayEqBand.q = v),
              ),
            ]),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _fxCard('FX3: ${fx.fx3Mode}', [
              _miniToggle('MOD: ${fx.modulationOn ? 'ON' : 'OFF'}', fx.modulationOn,
                  () => state.update(() => fx.modulationOn = !fx.modulationOn)),
              _compactSlider('Rate [Hz]', fx.modRateHz, 0.1, 10, (v) => state.update(() => fx.modRateHz = v), defaultValue: 2),
              _miniToggle('TREM: ${fx.tremoloOn ? 'ON' : 'OFF'}', fx.tremoloOn,
                  () => state.update(() => fx.tremoloOn = !fx.tremoloOn)),
            ]),
          ),
          const SizedBox(width: 6),
          // FX4: ROOM (Small Room, Mid Room, Large Room + exact decay 0.7..1.5)
          Expanded(
            child: _fxCard('FX4: ROOM', [
              const Text('Room Type', style: TextStyle(fontSize: 11, color: MixerTheme.textSecondary)),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                initialValue: roomTypes.contains(fx.roomType) ? fx.roomType : 'Small Room',
                isDense: true,
                dropdownColor: MixerTheme.bgPanel,
                style: const TextStyle(fontSize: 11.5, color: MixerTheme.textPrimary),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: MixerTheme.bgDarkest,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(3)),
                ),
                items: roomTypes.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                onChanged: (v) {
                  if (v != null) state.update(() => fx.roomType = v);
                },
              ),
              const SizedBox(height: 10),
              _compactSlider(
                'Decay [sec]',
                fx.roomDecaySec.clamp(0.7, 1.5),
                0.7,
                1.5,
                (v) => state.update(() => fx.roomDecaySec = _nearestIn(_roomDecaySteps, v)),
                defaultValue: 0.7,
                decimals: 2,
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _fxCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: MixerTheme.bgPanel,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: MixerTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 10.5,
              color: MixerTheme.amber,
            ),
          ),
          const SizedBox(height: 4),
          Expanded(child: ListView(children: children)),
        ],
      ),
    );
  }

  Widget _buildVerPanel() {
    const fxNames = ['FX1: REVERB', 'FX2: DELAY', 'FX3: CHORUS', 'FX4: S-ROOM'];
    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: MixerTheme.bgRecessed,
        border: Border.all(color: MixerTheme.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'VER — Mostrar / Ocultar canales, AUX, FX y pestañas',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: MixerTheme.amber,
                  ),
                ),
                const Spacer(),
                _miniToggle('Todos', false, state.applyShowAllPreset),
                const SizedBox(width: 6),
                _miniToggle('Mi Set (1–8, 15–16 + FX1–2)', true, state.applyCompactStereoPreset),
                const SizedBox(width: 6),
                _miniToggle('Solo 1–8 + FX1', false, state.applyReverbOnlyPreset),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'CANALES DE ENTRADA',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: MixerTheme.textSecondary),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: List.generate(16, (i) {
                return _miniToggle(
                  'CH.${i + 1}',
                  state.visibleChannels[i],
                  () => state.toggleChannelVisibility(i),
                );
              }),
            ),
            const SizedBox(height: 8),
            const Text(
              'EFECTOS, AUX Y SALIDA',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: MixerTheme.textSecondary),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                ...List.generate(4, (i) {
                  return _miniToggle(
                    fxNames[i],
                    state.visibleFx[i],
                    () => state.toggleFxVisibility(i),
                  );
                }),
                ...List.generate(4, (i) {
                  return _miniToggle(
                    'AUX ${i + 1}',
                    state.visibleAux[i],
                    () => state.toggleAuxVisibility(i),
                  );
                }),
                _miniToggle(
                  'MAIN L/R',
                  state.showMainFader,
                  () => state.update(() => state.showMainFader = !state.showMainFader),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'PESTAÑAS SUPERIORES',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: MixerTheme.textSecondary),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _miniToggle('AUTOMIX', state.showAutomixTab, () => state.update(() => state.showAutomixTab = !state.showAutomixTab)),
                _miniToggle('DUCKER', state.showDuckerTab, () => state.update(() => state.showDuckerTab = !state.showDuckerTab)),
                _miniToggle('FBK ELIM', state.showFbkElimTab, () => state.update(() => state.showFbkElimTab = !state.showFbkElimTab)),
                _miniToggle('DCA', state.showDcaTab, () => state.update(() => state.showDcaTab = !state.showDcaTab)),
                _miniToggle('SETUP', state.showSetupTab, () => state.update(() => state.showSetupTab = !state.showSetupTab)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatSendDb(double val, {required bool isMainBus}) {
    if (val <= 0.005) return '-∞';
    if (isMainBus) {
      final rawDb = (val * 72.0) - 60.0;
      final snapped = (rawDb * 5.0).round() / 5.0; // 0.2 dB step
      return '${snapped >= 0 ? '+' : ''}${snapped.toStringAsFixed(1)}';
    }
    // AUX & FX max out at 0 dB, 0.2 dB step
    final rawDb = (val * 60.0) - 60.0;
    final snapped = (rawDb * 5.0).round() / 5.0;
    return snapped >= -0.1 ? '0.0' : snapped.toStringAsFixed(1);
  }

  Widget _buildFaderBank() {
    final isMainBus = state.activeBus == MixerBus.main;
    return Container(
      color: const Color(0xFF282B30),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...List.generate(16, (i) {
            if (!state.visibleChannels[i]) return const SizedBox.shrink();
            final ch = state.channels[i];
            final val = state.getChannelFaderForActiveBus(i);
            return FaderStrip(
              label: ch.name,
              subLabel: ch.source,
              customName: ch.customName,
              dbText: _formatSendDb(val, isMainBus: isMainBus),
              level: val,
              pan: ch.pan,
              mute: ch.mute,
              solo: ch.solo,
              selected: state.selectedChannelIndex == i,
              showPrePost: true,
              isPre: ch.preSend,
              isMainScale: isMainBus,
              resetValue: isMainBus ? 5.0 / 6.0 : 1.0,
              muteGroups: ch.muteGroups,
              soloGroups: ch.soloGroups,
              dcaGroups: ch.dcaGroups,
              onSelect: () => state.selectChannel(i),
              onLevelChanged: (v) => state.setChannelFader(i, v),
              onPanChanged: (p) => state.setChannelPan(i, p),
              onMuteToggle: () => state.toggleChannelMute(i),
              onSoloToggle: () => state.toggleChannelSolo(i),
              onPreToggle: () => state.toggleChannelPre(i),
            );
          }),
          const SizedBox(width: 6),
          // FX Returns (0 dB max)
          if (state.visibleFx[0])
            FaderStrip(
              label: 'FX1',
              subLabel: 'REVERB',
              dbText: _formatSendDb(state.fx.reverbReturn, isMainBus: false),
              level: state.fx.reverbReturn,
              mute: state.fx.reverbMute,
              isMainScale: false,
              resetValue: 1.0,
              onLevelChanged: (v) => state.update(() => state.fx.reverbReturn = v),
              onMuteToggle: () => state.update(() => state.fx.reverbMute = !state.fx.reverbMute),
            ),
          if (state.visibleFx[1])
            FaderStrip(
              label: 'FX2',
              subLabel: 'DELAY',
              dbText: _formatSendDb(state.fx.delayReturn, isMainBus: false),
              level: state.fx.delayReturn,
              mute: state.fx.delayMute,
              isMainScale: false,
              resetValue: 1.0,
              onLevelChanged: (v) => state.update(() => state.fx.delayReturn = v),
              onMuteToggle: () => state.update(() => state.fx.delayMute = !state.fx.delayMute),
            ),
          if (state.visibleFx[2])
            FaderStrip(
              label: 'FX3',
              subLabel: 'CHORUS',
              dbText: _formatSendDb(state.fx.fx3Return, isMainBus: false),
              level: state.fx.fx3Return,
              mute: state.fx.fx3Mute,
              isMainScale: false,
              resetValue: 1.0,
              onLevelChanged: (v) => state.update(() => state.fx.fx3Return = v),
              onMuteToggle: () => state.update(() => state.fx.fx3Mute = !state.fx.fx3Mute),
            ),
          if (state.visibleFx[3])
            FaderStrip(
              label: 'FX4',
              subLabel: 'S-ROOM',
              dbText: _formatSendDb(state.fx.fx4Return, isMainBus: false),
              level: state.fx.fx4Return,
              mute: state.fx.fx4Mute,
              isMainScale: false,
              resetValue: 1.0,
              onLevelChanged: (v) => state.update(() => state.fx.fx4Return = v),
              onMuteToggle: () => state.update(() => state.fx.fx4Mute = !state.fx.fx4Mute),
            ),
          if (state.showMainFader) ...[
            const SizedBox(width: 6),
            // MAIN L & R Master Faders (+12 dB max) with M and LINK
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: MixerTheme.bgPanel.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: MixerTheme.amber.withValues(alpha: 0.55), width: 1.2),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        FaderStrip(
                          label: 'MAIN L',
                          subLabel: 'OUT',
                          dbText: _formatSendDb(state.mainBus.faderLevel, isMainBus: true),
                          level: state.mainBus.faderLevel,
                          mute: state.mainBus.mute,
                          isMaster: false,
                          resetValue: 5.0 / 6.0,
                          onLevelChanged: state.setMainFader,
                          onMuteToggle: state.toggleMainMute,
                        ),
                        FaderStrip(
                          label: 'MAIN R',
                          subLabel: 'OUT',
                          dbText: _formatSendDb(state.mainBus.faderRightLevel, isMainBus: true),
                          level: state.mainBus.faderRightLevel,
                          mute: state.mainBus.mute,
                          isMaster: false,
                          resetValue: 5.0 / 6.0,
                          onLevelChanged: state.setMainRightFader,
                          onMuteToggle: state.toggleMainMute,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _miniToggle(
                          'M',
                          state.mainBus.mute,
                          state.toggleMainMute,
                          activeColor: MixerTheme.meterRed,
                        ),
                        const SizedBox(width: 6),
                        _miniToggle(
                          'LINK',
                          state.mainBus.link,
                          () => state.update(() => state.mainBus.link = !state.mainBus.link),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showPresetNotice(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$action — listo para enlazar con el protocolo de la Marani M16'),
        duration: const Duration(seconds: 2),
        backgroundColor: MixerTheme.bgPanel,
      ),
    );
  }

  Widget _presetIconButton(IconData icon, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 28,
          width: 44,
          margin: const EdgeInsets.symmetric(vertical: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: MixerTheme.bgControlOff,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: MixerTheme.borderLight),
          ),
          child: Icon(icon, size: 17, color: MixerTheme.textPrimary),
        ),
      ),
    );
  }

  Widget _buildRightSidebar() {
    return Container(
      width: 68,
      color: MixerTheme.bgPanel,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Column(
        children: [
          _presetIconButton(Icons.save, 'Save preset', () => _showPresetNotice('Save preset')),
          _presetIconButton(Icons.folder_open, 'Load preset', () => _showPresetNotice('Load preset')),
          _presetIconButton(Icons.memory, 'Store preset', () => _showPresetNotice('Store preset')),
          _presetIconButton(Icons.refresh, 'Recall preset', () => _showPresetNotice('Recall preset')),
          _presetIconButton(Icons.settings_backup_restore, 'Recall factory preset',
              () => _showPresetNotice('Recall factory preset')),
          const SizedBox(height: 6),
          const Text(
            'MUTE\nGRP',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: MixerTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          ...List.generate(4, (i) {
            final on = state.activeMuteGroups[i];
            final color = MixerTheme.groupColors[i];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: InkWell(
                onTap: () => state.toggleMuteGroup(i),
                child: Container(
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? color : MixerTheme.bgControlOff,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: color, width: 1.2),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: on ? Colors.black : color,
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 10),
          const Text(
            'SOLO\nGRP',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: MixerTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          ...List.generate(4, (i) {
            final on = state.activeSoloGroups[i];
            final color = MixerTheme.groupColors[i];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: InkWell(
                onTap: () => state.toggleSoloGroup(i),
                child: Container(
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? color : MixerTheme.bgControlOff,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color, width: 1.2),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: on ? Colors.black : color,
                    ),
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.asset(
              'assets/marani_logo.jpg',
              width: 56,
              height: 56,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'M16',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 10,
              color: MixerTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, String value, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: active ? MixerTheme.amberDim.withValues(alpha: 0.35) : MixerTheme.bgControlOff,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: active ? MixerTheme.amber : MixerTheme.border),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: active ? MixerTheme.textPrimary : MixerTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _miniToggle(String text, bool active, VoidCallback onTap, {Color? activeColor}) {
    final bg = activeColor ?? MixerTheme.amber;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: active ? bg : MixerTheme.bgControlOff,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: active ? bg : MixerTheme.borderLight),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: active
                ? (activeColor == MixerTheme.meterRed ? Colors.white : Colors.black)
                : MixerTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _compactSlider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged, {
    double defaultValue = 0.0,
    int? divisions,
    int? decimals,
    bool showCenterMark = false,
  }) {
    final textVal = decimals != null
        ? value.toStringAsFixed(decimals)
        : value.toStringAsFixed(value.abs() < 10 ? 1 : 0);
    return GestureDetector(
      onDoubleTap: () => onChanged(defaultValue.clamp(min, max)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 11.5, color: MixerTheme.textSecondary)),
              Text(textVal, style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace')),
            ],
          ),
          SizedBox(
            height: 24,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (showCenterMark)
                  Container(
                    width: 2,
                    height: 12,
                    color: MixerTheme.textSecondary.withValues(alpha: 0.65),
                  ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                    activeTrackColor: MixerTheme.amber,
                    inactiveTrackColor: MixerTheme.bgDarkest,
                    thumbColor: const Color(0xFFD5D9DE),
                  ),
                  child: Slider(
                    value: value.clamp(min, max),
                    min: min,
                    max: max,
                    divisions: divisions,
                    onChanged: onChanged,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _XlrJackPainter extends CustomPainter {
  final Color ringColor;

  _XlrJackPainter({required this.ringColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Outer metallic ring
    canvas.drawCircle(center, r, Paint()..color = const Color(0xFF1A1D22));
    canvas.drawCircle(
      center,
      r - 1.5,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    // Inner recessed socket
    canvas.drawCircle(center, r * 0.72, Paint()..color = const Color(0xFF0A0C0F));
    canvas.drawCircle(
      center,
      r * 0.72,
      Paint()
        ..color = const Color(0xFF4F5660)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 3 XLR pins (triangle layout: top-left, top-right, bottom-center)
    final pinPositions = [
      Offset(center.dx - r * 0.30, center.dy - r * 0.14),
      Offset(center.dx + r * 0.30, center.dy - r * 0.14),
      Offset(center.dx, center.dy + r * 0.30),
    ];
    for (final p in pinPositions) {
      canvas.drawCircle(p, r * 0.13, Paint()..color = const Color(0xFFD0D5DC));
      canvas.drawCircle(p, r * 0.06, Paint()..color = const Color(0xFF4A4F57));
    }
  }

  @override
  bool shouldRepaint(covariant _XlrJackPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor;
}

class _NumericStepperField extends StatefulWidget {
  final String label;
  final String displayText;
  final double value;
  final double min;
  final double max;
  final double step;
  final double defaultValue;
  final ValueChanged<double> onChanged;

  const _NumericStepperField({
    required this.label,
    required this.displayText,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.defaultValue,
    required this.onChanged,
  });

  @override
  State<_NumericStepperField> createState() => _NumericStepperFieldState();
}

class _NumericStepperFieldState extends State<_NumericStepperField> {
  bool _editing = false;
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  Timer? _repeatTimer;
  Timer? _holdDelayTimer;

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
    _stopRepeat();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _stopRepeat() {
    _holdDelayTimer?.cancel();
    _repeatTimer?.cancel();
    _holdDelayTimer = null;
    _repeatTimer = null;
  }

  void _stepBy(double delta) {
    final next = (widget.value + delta).clamp(widget.min, widget.max);
    widget.onChanged(next);
  }

  void _startHold(int dir) {
    // Immediate single step with zero double-tap delay
    _stepBy(dir * widget.step);
    _stopRepeat();
    _holdDelayTimer = Timer(const Duration(milliseconds: 240), () {
      int ticks = 0;
      _repeatTimer = Timer.periodic(const Duration(milliseconds: 45), (_) {
        ticks++;
        // Accelerate when holding on wide ranges like 20..20000 Hz
        double mult = 1.0;
        if (widget.max - widget.min > 500) {
          mult = ticks > 30 ? 50.0 : (ticks > 15 ? 10.0 : 2.0);
        } else if (ticks > 20) {
          mult = 2.0;
        }
        _stepBy(dir * widget.step * mult);
      });
    });
  }

  void _startEdit() {
    _controller.text = widget.value.toString();
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _commit() {
    final parsed = double.tryParse(_controller.text.trim().replaceAll(',', '.'));
    if (parsed != null) {
      widget.onChanged(parsed.clamp(widget.min, widget.max));
    }
    if (mounted) setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(widget.label, style: const TextStyle(fontSize: 11, color: MixerTheme.textSecondary)),
          const SizedBox(height: 3),
        ],
        Container(
          height: 32,
          decoration: BoxDecoration(
            color: MixerTheme.bgDarkest,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: _editing ? MixerTheme.amber : MixerTheme.borderLight,
            ),
          ),
          child: Row(
            children: [
              // Instant Left Decrease Arrow (supports click & hold-to-repeat)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => _startHold(-1),
                onTapUp: (_) => _stopRepeat(),
                onTapCancel: _stopRepeat,
                child: Container(
                  width: 30,
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    color: MixerTheme.bgPanel,
                    borderRadius: BorderRadius.horizontal(left: Radius.circular(2)),
                  ),
                  child: const Icon(Icons.chevron_left, size: 22, color: MixerTheme.textPrimary),
                ),
              ),
              // Editable center number (double-tap resets ONLY here, not on arrows!)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _editing ? null : _startEdit,
                  onDoubleTap: () => widget.onChanged(widget.defaultValue),
                  child: Center(
                    child: _editing
                        ? TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            textAlign: TextAlign.center,
                            keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                            style: const TextStyle(
                              fontSize: 12.5,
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
                            widget.displayText,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                              color: MixerTheme.amber,
                            ),
                          ),
                  ),
                ),
              ),
              // Instant Right Increase Arrow (supports click & hold-to-repeat)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => _startHold(1),
                onTapUp: (_) => _stopRepeat(),
                onTapCancel: _stopRepeat,
                child: Container(
                  width: 30,
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    color: MixerTheme.bgPanel,
                    borderRadius: BorderRadius.horizontal(right: Radius.circular(2)),
                  ),
                  child: const Icon(Icons.chevron_right, size: 22, color: MixerTheme.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
