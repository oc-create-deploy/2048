import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'game.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Hive.initFlutter();
  final progress = await Hive.openBox<dynamic>('merge_routes');
  runApp(GameApp(progress: progress));
}

class GameApp extends StatelessWidget {
  final Box<dynamic>? progress;
  const GameApp({super.key, this.progress});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Merge Routes',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xff001923),
            colorSchemeSeed: const Color(0xff49eff1)),
        home: Game(progress: progress),
      );
}
