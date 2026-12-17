import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  runApp(const StreamTvApp());
}

class StreamTvApp extends StatelessWidget {
  const StreamTvApp({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFFE53935), brightness: Brightness.dark);
    return MaterialApp(
      title: 'StreamTV',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: scheme, useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF0E0E12)),
      home: const HomeScreen(),
    );
  }
}
