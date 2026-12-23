import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'ui/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DamaApp());
}

class DamaApp extends StatelessWidget {
  const DamaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Damas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme(),
      home: const HomePage(),
    );
  }
}
