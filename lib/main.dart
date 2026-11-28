import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/boycott_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BoycottStore.instance.load(); // Kayıtlı boykot listesini yükle
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ana Ekran',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blueGrey,
      ),
      home: const HomeScreen(),
    );
  }
}
