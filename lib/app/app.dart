import 'package:flutter/material.dart';

import '../dependencies.dart';

class App extends StatelessWidget {
  const App({super.key, required this.dependencies});

  final Dependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Virtual Pet', // placeholder, the app name will be changed
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const Scaffold(body: Center(child: Text('TODO: app shell'))),
    );
  }
}