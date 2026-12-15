import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'screens/home/home_screen.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  await controller.init();
  runApp(VidMakerApp(controller: controller));
}

class VidMakerApp extends StatelessWidget {
  final AppController controller;
  const VidMakerApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
        value: controller,
        child: MaterialApp(
          title: 'Video Maker',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: const HomeScreen(),
        ),
      );
}
