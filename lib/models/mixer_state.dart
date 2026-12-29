import 'package:flutter/foundation.dart';

enum EditTab {
  mixer('MIXER'),
  input('INPUT'),
  fx('FX'),
  automix('AUTOMIX'),
  ducker('DUCKER'),
  fbkElim('FBK ELIM'),
  main('MAIN'),
  aux1('AUX1'),
  aux2('AUX2'),
  aux3('AUX3'),
  aux4('AUX4'),
  level('LEVEL'),
  dca('DCA'),
  ver('VER'),
  setup('SETUP');

  const EditTab(this.label);
  final String label;
}

enum MixerBus {
  main('MAIN'),
  aux1('AUX1'),
  aux2('AUX2'),
  aux3('AUX3'),
  aux4('AUX4'),
  fx1('FX1'),
  fx2('FX2'),
  fx3('FX3'),
  fx4('FX4');

  const MixerBus(this.label);
  final String label;
}

class EqBand {
  String type; // Peak, LowShelf, HighShelf
  double freqHz;
  double gainDb;
  double q;
  bool enabled;

  EqBand({
    this.type = 'Peak',
    required this.freqHz,
    this.gainDb = 0.0,
    this.q = 1.0,
    this.enabled = true,
  });
}

class CrossoverFilter {
  double freqHz;
  String slopeType; // Bypass, But 12, But 24, LR 12, LR 24, Bes 12, etc.

  CrossoverFilter({required this.freqHz, this.slopeType = 'Bypass'});
}

class ChannelState {
  final int index; // 1..16
  String name;
  String customName;
  String source; // LINE | MIC
  bool phantom;
  bool polarityInv;
  bool linked;
  double gainDb;
  double delayMs;
  double faderLevel; // 0.0..1.0 (-inf to +12 dB)
  double pan; // -1.0..1.0
  bool mute;
  bool solo;
  bool preSend; // false = PST, true = PRE
  bool pstMute;

  // Processing flags
  bool gateEnabled;
  double gateThreshold;
  double gateAttackMs;
  double gateReleaseMs;
  double gateHoldMs;

  bool cmpEnabled;
  double cmpThreshold;
  String cmpRatio;
  double cmpKnee;
  double cmpAttackMs;
  double cmpReleaseSec;

  bool eqEnabled;
  bool eqMorph;
  bool hpEnabled;
  double hpFreqHz;
  bool duckerEnabled;
  bool fbkElim1;
  bool fbkElim2;
  bool autoMixEnabled;

  List<EqBand> eqBands;
  List<bool> muteGroups; // 4
  List<bool> soloGroups; // 4
  List<bool> dcaGroups; // 4
  List<double> auxSends; // 4
  List<double> fxSends; // 4

  ChannelState({required this.index})
      : name = 'CH.$index',
        customName = '',
        source = 'LINE',
        phantom = false,
        polarityInv = false,
        linked = false,
        gainDb = 0.0,
        delayMs = 0.0,
        faderLevel = 5.0 / 9.0, // -20 dB default
        pan = 0.0,
        mute = false,
        solo = false,
        preSend = false,
        pstMute = false,
        gateEnabled = false,
        gateThreshold = -80,
        gateAttackMs = 200,
        gateReleaseMs = 200,
        gateHoldMs = 50,
        cmpEnabled = false,
        cmpThreshold = 0,
        cmpRatio = '32:1',
        cmpKnee = 0,
        cmpAttackMs = 50,
        cmpReleaseSec = 0.3,
        eqEnabled = false,
        eqMorph = false,
        hpEnabled = false,
        hpFreqHz = 50,
        duckerEnabled = false,
        fbkElim1 = false,
        fbkElim2 = false,
        autoMixEnabled = false,
        eqBands = [
          EqBand(freqHz: 400),
          EqBand(freqHz: 800),
          EqBand(freqHz: 1600),
          EqBand(freqHz: 3200),
        ],
        muteGroups = List.filled(4, false),
        soloGroups = List.filled(4, false),
        dcaGroups = List.filled(4, false),
        auxSends = List.filled(4, 0.0),
        fxSends = List.filled(4, 0.0);

  String get faderDbText {
    if (faderLevel <= 0.005) return '-∞';
    final rawDb = (faderLevel * 72.0) - 60.0;
    final snapped = (rawDb * 5.0).round() / 5.0; // 0.2 dB step
    return '${snapped >= 0 ? '+' : ''}${snapped.toStringAsFixed(1)}';
  }
}

class MainBusState {
  double faderLevel = 0.83; // 0 dB approx
  double faderRightLevel = 0.83;
  bool mute = false;
  bool link = true;
  bool polarityInv = false;
  double delayMs = 0;

  bool dynFilterEnabled = false;
  double loBoostPct = 0;
  double hiBoostPct = 0;

  bool cmpEnabled = false;
  double cmpThreshold = 0;
  String cmpRatio = '32:1';
  double cmpKnee = 0;
  double cmpReleaseSec = 0.3;
  double cmpAttackMs = 50;

  bool eqEnabled = false;
  bool geqEnabled = false;
  bool geqView = false;
  List<double> geqBands = List.filled(31, 0.0);
  bool extIrEnabled = false;
  bool firEnabled = false;
  bool fbkElimEnabled = false;
  double fbkFreqDispHz = 5;

  CrossoverFilter hpFilter = CrossoverFilter(freqHz: 100);
  CrossoverFilter lpFilter = CrossoverFilter(freqHz: 10000);

  List<EqBand> eqBands = [
    EqBand(freqHz: 25),
    EqBand(freqHz: 50),
    EqBand(freqHz: 100),
    EqBand(freqHz: 200),
    EqBand(freqHz: 400),
    EqBand(freqHz: 800),
    EqBand(freqHz: 1600),
    EqBand(freqHz: 3200),
  ];

  String get faderDbText {
    if (faderLevel <= 0.005) return '-∞';
    final rawDb = (faderLevel * 72.0) - 60.0;
    final snapped = (rawDb * 5.0).round() / 5.0; // 0.2 dB step
    return '${snapped >= 0 ? '+' : ''}${snapped.toStringAsFixed(1)}';
  }
}

class AuxBusState {
  final int index; // 1..4
  bool polarityInv = false;
  double delayMs = 0;

  bool cmpEnabled = false;
  double cmpThreshold = 0;
  String cmpRatio = '32:1';
  double cmpKnee = 0;
  double cmpReleaseSec = 0.3;
  double cmpAttackMs = 50;

  bool fbkElimEnabled = false;
  double fbkFreqDispHz = 5;

  bool eqEnabled = false;
  bool geqEnabled = false;
  bool extIrEnabled = false;

  CrossoverFilter hpFilter = CrossoverFilter(freqHz: 100);
  CrossoverFilter lpFilter = CrossoverFilter(freqHz: 10000);

  List<EqBand> eqBands = [
    EqBand(freqHz: 400),
    EqBand(freqHz: 800),
    EqBand(freqHz: 1600),
  ];

  AuxBusState({required this.index});
}

class FxState {
  // FX1: Reverb
  double reverbDensity = 50;
  double reverbDecaySec = 0.5;
  double reverbPreDelayMs = 10;
  bool reverbEqEnabled = true;
  List<EqBand> reverbEqBands = [
    EqBand(freqHz: 500),
    EqBand(freqHz: 1000),
    EqBand(freqHz: 2000),
  ];
  CrossoverFilter reverbHp = CrossoverFilter(freqHz: 250);
  CrossoverFilter reverbLp = CrossoverFilter(freqHz: 6000);
  double reverbReturn = 0.0;
  bool reverbMute = false;

  // FX2: Delay
  double delayMs = 100;
  double delayFeedback = 50;
  CrossoverFilter delayHp = CrossoverFilter(freqHz: 250);
  CrossoverFilter delayLp = CrossoverFilter(freqHz: 4000);
  bool delayEqEnabled = true;
  EqBand delayEqBand = EqBand(freqHz: 1000);
  double delayReturn = 0.0;
  bool delayMute = false;

  // FX3: Chorus / Modulation / Tremolo
  String fx3Mode = 'CHORUS';
  bool modulationOn = true;
  String modType = 'Sine';
  double modRateHz = 2;
  bool tremoloOn = false;
  double tremoloAmp = 20;
  double tremoloRateHz = 2;
  double fx3Return = 0.0;
  bool fx3Mute = false;

  // FX4: Room
  String roomType = 'Small Room';
  double roomDecaySec = 0.7;
  double fx4Return = 0.0;
  bool fx4Mute = false;
}

class MixerState extends ChangeNotifier {
  EditTab activeTab = EditTab.mixer;
  MixerBus activeBus = MixerBus.main;
  int selectedChannelIndex = 0; // 0..15

  final List<ChannelState> channels =
      List.generate(16, (i) => ChannelState(index: i + 1));
  final MainBusState mainBus = MainBusState();
  final List<AuxBusState> auxBuses =
      List.generate(4, (i) => AuxBusState(index: i + 1));
  final FxState fx = FxState();

  bool connected = false;
  String deviceIp = '192.168.1.100';
  int devicePort = 5000;
  String connectionMode = 'Simulado (Mock)';

  double monitorLevel = 0.65;
  bool monitorMute = false;
  bool monitorLink = true;
  String monitorSource = 'Main LR Out';

  List<bool> activeMuteGroups = List.filled(4, false);
  List<bool> activeSoloGroups = List.filled(4, false);

  // LEVEL tab AUX1-4 output faders (-60 to +12 dB, default -20 dB)
  List<double> auxOutLevels = List.filled(4, 5.0 / 9.0);
  List<bool> auxOutMutes = List.filled(4, false);

  // Visibility state for the "VER" tab
  List<bool> visibleChannels = List.filled(16, true);
  List<bool> visibleFx = List.filled(4, true);
  List<bool> visibleAux = List.filled(4, true);
  bool showMainFader = true;

  // Optional top tabs visibility
  bool showAutomixTab = true;
  bool showDuckerTab = true;
  bool showFbkElimTab = true;
  bool showDcaTab = true;
  bool showSetupTab = true;

  bool get isAuxOrFxBus => activeBus != MixerBus.main;

  bool isTabVisible(EditTab tab) {
    switch (tab) {
      case EditTab.automix:
        return showAutomixTab;
      case EditTab.ducker:
        return showDuckerTab;
      case EditTab.fbkElim:
        return showFbkElimTab;
      case EditTab.dca:
        return showDcaTab;
      case EditTab.setup:
        return showSetupTab;
      case EditTab.aux1:
        return visibleAux[0];
      case EditTab.aux2:
        return visibleAux[1];
      case EditTab.aux3:
        return visibleAux[2];
      case EditTab.aux4:
        return visibleAux[3];
      default:
        return true;
    }
  }

  bool isBusVisible(MixerBus bus) {
    switch (bus) {
      case MixerBus.aux1:
        return visibleAux[0];
      case MixerBus.aux2:
        return visibleAux[1];
      case MixerBus.aux3:
        return visibleAux[2];
      case MixerBus.aux4:
        return visibleAux[3];
      case MixerBus.fx1:
        return visibleFx[0];
      case MixerBus.fx2:
        return visibleFx[1];
      case MixerBus.fx3:
        return visibleFx[2];
      case MixerBus.fx4:
        return visibleFx[3];
      case MixerBus.main:
        return true;
    }
  }

  void toggleAuxVisibility(int index) {
    visibleAux[index] = !visibleAux[index];
    notifyListeners();
  }

  void toggleChannelVisibility(int index) {
    visibleChannels[index] = !visibleChannels[index];
    notifyListeners();
  }

  void toggleFxVisibility(int index) {
    visibleFx[index] = !visibleFx[index];
    notifyListeners();
  }

  void applyShowAllPreset() {
    visibleChannels = List.filled(16, true);
    visibleFx = List.filled(4, true);
    visibleAux = List.filled(4, true);
    showMainFader = true;
    showAutomixTab = true;
    showDuckerTab = true;
    showFbkElimTab = true;
    showDcaTab = true;
    showSetupTab = true;
    notifyListeners();
  }

  void applyCompactStereoPreset() {
    // CH 1-8 + CH 15-16 (stereo pair) + FX1 (Reverb) & FX2 (Delay)
    visibleChannels = List.generate(16, (i) => i < 8 || i == 14 || i == 15);
    visibleFx = [true, true, false, false];
    visibleAux = [true, true, false, false];
    showMainFader = true;
    notifyListeners();
  }

  void applyReverbOnlyPreset() {
    // CH 1-8 + FX1 (Reverb)
    visibleChannels = List.generate(16, (i) => i < 8);
    visibleFx = [true, false, false, false];
    visibleAux = List.filled(4, false);
    showMainFader = true;
    notifyListeners();
  }

  ChannelState get selectedChannel => channels[selectedChannelIndex];

  void setTab(EditTab tab) {
    activeTab = tab;
    notifyListeners();
  }

  void setBus(MixerBus bus) {
    activeBus = bus;
    notifyListeners();
  }

  void selectChannel(int index) {
    selectedChannelIndex = index.clamp(0, 15);
    notifyListeners();
  }

  void setChannelFader(int index, double value) {
    final ch = channels[index];
    if (activeBus == MixerBus.main) {
      ch.faderLevel = value.clamp(0.0, 1.0);
    } else if (activeBus.index >= MixerBus.aux1.index &&
        activeBus.index <= MixerBus.aux4.index) {
      ch.auxSends[activeBus.index - MixerBus.aux1.index] = value.clamp(0.0, 1.0);
    } else {
      ch.fxSends[activeBus.index - MixerBus.fx1.index] = value.clamp(0.0, 1.0);
    }
    notifyListeners();
  }

  double getChannelFaderForActiveBus(int index) {
    final ch = channels[index];
    if (activeBus == MixerBus.main) return ch.faderLevel;
    if (activeBus.index >= MixerBus.aux1.index &&
        activeBus.index <= MixerBus.aux4.index) {
      return ch.auxSends[activeBus.index - MixerBus.aux1.index];
    }
    return ch.fxSends[activeBus.index - MixerBus.fx1.index];
  }

  void toggleChannelMute(int index) {
    channels[index].mute = !channels[index].mute;
    notifyListeners();
  }

  void toggleChannelSolo(int index) {
    channels[index].solo = !channels[index].solo;
    notifyListeners();
  }

  void toggleChannelPre(int index) {
    channels[index].preSend = !channels[index].preSend;
    notifyListeners();
  }

  void setChannelPan(int index, double pan) {
    channels[index].pan = pan.clamp(-1.0, 1.0);
    notifyListeners();
  }

  void toggleMuteGroup(int group) {
    activeMuteGroups[group] = !activeMuteGroups[group];
    notifyListeners();
  }

  void toggleSoloGroup(int group) {
    activeSoloGroups[group] = !activeSoloGroups[group];
    notifyListeners();
  }

  void setMainFader(double value) {
    final v = value.clamp(0.0, 1.0);
    mainBus.faderLevel = v;
    if (mainBus.link) {
      mainBus.faderRightLevel = v;
    }
    notifyListeners();
  }

  void setMainRightFader(double value) {
    final v = value.clamp(0.0, 1.0);
    mainBus.faderRightLevel = v;
    if (mainBus.link) {
      mainBus.faderLevel = v;
    }
    notifyListeners();
  }

  void toggleMainMute() {
    mainBus.mute = !mainBus.mute;
    notifyListeners();
  }

  void update(VoidCallback fn) {
    fn();
    notifyListeners();
  }
}
