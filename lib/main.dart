import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/mixer_home_screen.dart';
import 'theme/mixer_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const MaraniM16App());
}

class MaraniM16App extends StatelessWidget {
  const MaraniM16App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marani M16 Controller',
      debugShowCheckedModeBanner: false,
      theme: MixerTheme.dark(),
      home: const MixerHomeScreen(),
    );
  }
}
