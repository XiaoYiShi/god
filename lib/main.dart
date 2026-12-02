import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ui/home_page.dart';

void main() {
  runApp(const PaiPanApp());
}

class PaiPanApp extends StatelessWidget {
  const PaiPanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '农历 · 八字 · 紫微',
      debugShowCheckedModeBanner: false,
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [Locale('zh', 'CN')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B4513), brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF5F0E8),
        fontFamily: 'PingFang SC',
      ),
      home: const HomePage(),
    );
  }
}
