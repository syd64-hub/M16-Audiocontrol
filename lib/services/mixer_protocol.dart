/// Contract for communicating with the Marani M16 hardware.
/// Once we capture the real TCP/UDP frames from M-Series v1.0.9 using Wireshark,
/// we implement `MaraniM16TcpProtocol` here without touching the UI layer.
abstract class MixerProtocol {
  bool get isConnected;
  Future<bool> connect({required String host, required int port});
  Future<void> disconnect();

  Future<void> setChannelFader(int channel, double level);
  Future<void> setChannelMute(int channel, bool muted);
  Future<void> setChannelPan(int channel, double pan);
  Future<void> setMainFader(double level);
  Future<void> setCrossover({
    required bool isHighPass,
    required double freqHz,
    required String slopeType,
  });
  Future<void> setFirEnabled(bool enabled);
}

/// Offline mock protocol for developing & testing the Android tablet UI.
class MockMixerProtocol implements MixerProtocol {
  bool _connected = false;

  @override
  bool get isConnected => _connected;

  @override
  Future<bool> connect({required String host, required int port}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _connected = true;
    return true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
  }

  @override
  Future<void> setChannelFader(int channel, double level) async {}

  @override
  Future<void> setChannelMute(int channel, bool muted) async {}

  @override
  Future<void> setChannelPan(int channel, double pan) async {}

  @override
  Future<void> setMainFader(double level) async {}

  @override
  Future<void> setCrossover({
    required bool isHighPass,
    required double freqHz,
    required String slopeType,
  }) async {}

  @override
  Future<void> setFirEnabled(bool enabled) async {}
}
