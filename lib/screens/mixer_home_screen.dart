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
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: MixerTheme.bgRecessed,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: MixerTheme.borderLight),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 8,
                  color: state.connected
                      ? MixerTheme.meterGreen
                      : MixerTheme.amber,
                ),
                const SizedBox(width: 5),
                Text(
                  state.connected ? 'M16 ONLINE' : 'MOCK',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: MixerTheme.textPrimary,
                  ),
                ),
              ],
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
                const SizedBox(height: 14),
                const Text(
                  'SOURCE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: MixerTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _miniToggle('LINE', ch.source == 'LINE', () => state.update(() => ch.source = 'LINE')),
                    const SizedBox(width: 4),
                    _miniToggle('MIC', ch.source == 'MIC', () => state.update(() => ch.source = 'MIC')),
                  ],
                ),
                const SizedBox(height: 10),
                _compactSlider(
                  'Gain [dB]',
                  ch.gainDb,
                  -12,
                  12,
                  (v) => state.update(() => ch.gainDb = (v * 2).round() / 2.0),
                  defaultValue: 0,
                  divisions: 48,
                  showCenterMark: true,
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
          // Col 2: GATE & CMP (exact M16 ranges)
          SizedBox(
            width: 190,
            child: ListView(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('GATE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    _miniToggle(ch.gateEnabled ? 'ON' : 'OFF', ch.gateEnabled,
                        () => state.update(() => ch.gateEnabled = !ch.gateEnabled)),
                  ],
                ),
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
                const Divider(color: MixerTheme.border, height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('CMP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    _miniToggle(ch.cmpEnabled ? 'ON' : 'OFF', ch.cmpEnabled,
                        () => state.update(() => ch.cmpEnabled = !ch.cmpEnabled)),
                  ],
                ),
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
                    _miniToggle('HPF ${ch.hpFreqHz.toInt()} Hz', ch.hpEnabled,
                        () => state.update(() => ch.hpEnabled = !ch.hpEnabled)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                          activeTrackColor: MixerTheme.amber,
                          inactiveTrackColor: MixerTheme.bgDarkest,
                          thumbColor: const Color(0xFFD5D9DE),
                        ),
                        child: Slider(
                          value: ch.hpFreqHz.clamp(20, 20000),
                          min: 20,
                          max: 20000,
                          onChanged: (v) => state.update(() => ch.hpFreqHz = v),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    _miniToggle('EQ Morph', ch.eqMorph,
                        () => state.update(() => ch.eqMorph = !ch.eqMorph)),
                    const SizedBox(width: 4),
                    _miniToggle('FBK 1', ch.fbkElim1,
                        () => state.update(() => ch.fbkElim1 = !ch.fbkElim1)),
                    const SizedBox(width: 4),
                    _miniToggle('FBK 2', ch.fbkElim2,
                        () => state.update(() => ch.fbkElim2 = !ch.fbkElim2)),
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

  Widget _buildMainPanel() {
    final m = state.mainBus;
    final ratios = List.generate(32, (i) => '${i + 1}:1');
    const eqTypes = ['Peak', 'LowShelf', 'HighShelf'];
    const slopes = ['Bypass', 'But 12', 'But 24', 'LR 12', 'LR 24', 'Bes 12', 'Bes 24'];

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
          // Col 1: Polarity, Delay, DYN FILTER, CMP
          SizedBox(
            width: 185,
            child: ListView(
              children: [
                const Text(
                  'MAIN BUS & DSP',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: MixerTheme.amber),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _miniToggle('INV', m.polarityInv, () => state.update(() => m.polarityInv = !m.polarityInv)),
                    const SizedBox(width: 4),
                    _miniToggle('DYN', m.dynFilterEnabled, () => state.update(() => m.dynFilterEnabled = !m.dynFilterEnabled)),
                    const SizedBox(width: 4),
                    _miniToggle('CMP', m.cmpEnabled, () => state.update(() => m.cmpEnabled = !m.cmpEnabled)),
                  ],
                ),
                const SizedBox(height: 6),
                _compactSlider('Delay [ms]', m.delayMs, 0, 100, (v) => state.update(() => m.delayMs = v), defaultValue: 0),
                _compactSlider('Lo-Boost %', m.loBoostPct, 0, 100, (v) => state.update(() => m.loBoostPct = v), defaultValue: 0),
                _compactSlider('Hi-Boost %', m.hiBoostPct, 0, 100, (v) => state.update(() => m.hiBoostPct = v), defaultValue: 0),
                const Divider(color: MixerTheme.border, height: 10),
                _compactSlider('CMP THR', m.cmpThreshold.clamp(-30, 0), -30, 0,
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
          const VerticalDivider(color: MixerTheme.border, width: 10),
          // Col 2: 8-Band EQ Controls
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
                            (v) => state.update(() => b.freqHz = v), defaultValue: 1000),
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
          // Col 3: Upgraded EQ Graph + GEQ / Ext IR / FIR / FBK ELIM + HP/LP Crossovers
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: EqGraph(
                    bands: m.eqBands,
                    hpFilter: m.hpFilter,
                    lpFilter: m.lpFilter,
                    onBandChanged: (idx, freq, gain) {
                      state.update(() {
                        m.eqBands[idx].freqHz = freq;
                        m.eqBands[idx].gainDb = gain;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _miniToggle('GEQ', m.geqEnabled, () => state.update(() => m.geqEnabled = !m.geqEnabled)),
                    _miniToggle('Ext IR', m.extIrEnabled, () => state.update(() => m.extIrEnabled = !m.extIrEnabled)),
                    _miniToggle('FIR', m.firEnabled, () => state.update(() => m.firEnabled = !m.firEnabled)),
                    _miniToggle('FBK ELIM', m.fbkElimEnabled, () => state.update(() => m.fbkElimEnabled = !m.fbkElimEnabled)),
                    SizedBox(
                      width: 110,
                      child: _compactSlider('Freq Disp', m.fbkFreqDispHz, 1, 20,
                          (v) => state.update(() => m.fbkFreqDispHz = v.roundToDouble()),
                          defaultValue: 5, decimals: 0),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _crossoverBadge('HPF', m.hpFilter),
                          const SizedBox(width: 4),
                          DropdownButton<String>(
                            value: slopes.contains(m.hpFilter.slopeType) ? m.hpFilter.slopeType : 'Bypass',
                            isDense: true,
                            dropdownColor: MixerTheme.bgPanel,
                            style: const TextStyle(fontSize: 10.5, color: MixerTheme.textPrimary),
                            items: slopes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                            onChanged: (v) {
                              if (v != null) state.update(() => m.hpFilter.slopeType = v);
                            },
                          ),
                          Expanded(
                            child: Slider(
                              value: m.hpFilter.freqHz.clamp(20, 20000),
                              min: 20,
                              max: 20000,
                              activeColor: MixerTheme.amber,
                              onChanged: (v) => state.update(() => m.hpFilter.freqHz = v),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: [
                          _crossoverBadge('LPF', m.lpFilter),
                          const SizedBox(width: 4),
                          DropdownButton<String>(
                            value: slopes.contains(m.lpFilter.slopeType) ? m.lpFilter.slopeType : 'Bypass',
                            isDense: true,
                            dropdownColor: MixerTheme.bgPanel,
                            style: const TextStyle(fontSize: 10.5, color: MixerTheme.textPrimary),
                            items: slopes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                            onChanged: (v) {
                              if (v != null) state.update(() => m.lpFilter.slopeType = v);
                            },
                          ),
                          Expanded(
                            child: Slider(
                              value: m.lpFilter.freqHz.clamp(20, 20000),
                              min: 20,
                              max: 20000,
                              activeColor: MixerTheme.amber,
                              onChanged: (v) => state.update(() => m.lpFilter.freqHz = v),
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildFxPanel() {
    final fx = state.fx;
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
          Expanded(
            child: _fxCard('FX1: REVERB', [
              _compactSlider('Density %', fx.reverbDensity, 0, 100, (v) => state.update(() => fx.reverbDensity = v)),
              _compactSlider('Decay [s]', fx.reverbDecaySec, 0.1, 10, (v) => state.update(() => fx.reverbDecaySec = v)),
              _compactSlider('PreDelay [ms]', fx.reverbPreDelayMs, 0, 100, (v) => state.update(() => fx.reverbPreDelayMs = v)),
            ]),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _fxCard('FX2: DELAY', [
              _compactSlider('Delay [ms]', fx.delayMs, 1, 1000, (v) => state.update(() => fx.delayMs = v)),
              _compactSlider('Feedback %', fx.delayFeedback, 0, 100, (v) => state.update(() => fx.delayFeedback = v)),
            ]),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _fxCard('FX3: ${fx.fx3Mode}', [
              _miniToggle('MOD: ${fx.modulationOn ? 'ON' : 'OFF'}', fx.modulationOn,
                  () => state.update(() => fx.modulationOn = !fx.modulationOn)),
              _compactSlider('Rate [Hz]', fx.modRateHz, 0.1, 10, (v) => state.update(() => fx.modRateHz = v)),
              _miniToggle('TREM: ${fx.tremoloOn ? 'ON' : 'OFF'}', fx.tremoloOn,
                  () => state.update(() => fx.tremoloOn = !fx.tremoloOn)),
            ]),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _fxCard('FX4: ROOM', [
              _statusChip('Type', fx.roomType, true),
              const SizedBox(height: 6),
              _compactSlider('Decay [s]', fx.roomDecaySec, 0.1, 5, (v) => state.update(() => fx.roomDecaySec = v)),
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
            // MAIN Master (+12 dB max)
            FaderStrip(
              label: 'MAIN',
              subLabel: 'L/R',
              dbText: state.mainBus.faderDbText,
              level: state.mainBus.faderLevel,
              mute: state.mainBus.mute,
              isMaster: true,
              resetValue: 5.0 / 6.0,
              onLevelChanged: state.setMainFader,
              onMuteToggle: state.toggleMainMute,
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
