import 'package:flutter/material.dart';
import 'package:flutter_websocket/chat_app.dart';
import 'package:flutter_websocket/services/local_notification.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await localNotification.initialize();
  await localNotification.requestPermissions();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: ChatApp(),
    );
  }
}
