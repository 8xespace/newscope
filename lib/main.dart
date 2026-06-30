import 'package:flutter/material.dart';

import 'intro/intro_splash.dart';

void main() {
  runApp(const NewscopeApp());
}

class NewscopeApp extends StatelessWidget {
  const NewscopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '頂極制作所',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFDD315D),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFDD315D),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const IntroSplashPage(),
    );
  }
}
