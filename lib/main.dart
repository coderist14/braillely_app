import 'package:flutter/material.dart';
import 'package:braillely_app/UI/brailleChart_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Braillely',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const BrailleScreen(), // your screen as home
    );
  }
}
