import 'package:flutter/material.dart';
import 'package:hacker_news_app/screens/splash%20screen.dart';

void main() {
  runApp( MyApp());
}

class MyApp extends StatelessWidget {
  Widget build(BuildContext context) {
    return MaterialApp(
      home: SplashScreen(),
    );
  }
}
