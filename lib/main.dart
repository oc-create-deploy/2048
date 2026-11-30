import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'game.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Fredoka'],
        await rootBundle.loadString('assets/fonts/Fredoka-OFL.txt'));
    yield LicenseEntryWithLineBreaks(['DejaVu'],
        await rootBundle.loadString('assets/fonts/LICENSE-DejaVu.txt'));
  });
  await Hive.initFlutter();
  final progress = await Hive.openBox<dynamic>('merge_routes');
  runApp(GameApp(progress: progress));
}

class GameApp extends StatelessWidget {
  final Box<dynamic>? progress;
  final Future<bool> Function()? rewardGate;
  const GameApp({super.key, this.progress, this.rewardGate});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Merge Routes',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            brightness: Brightness.light,
            useMaterial3: true,
            fontFamily: 'Fredoka',
            scaffoldBackgroundColor: const Color(0xffdaf4ff),
            colorSchemeSeed: const Color(0xfff4ad48)),
        home: Game(progress: progress, rewardGate: rewardGate),
      );
}
