import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:responsi/data/shared_pref.dart';
import 'login_page.dart';
import 'main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  await Hive.openBox('cartBox');

  // Menggunakan helper SharedPref secara dinamis
  bool loginStatus = await SharedPrefHelper.isLoggedIn();

  runApp(MyApp(isLoggedIn: loginStatus));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shopedia',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFF7F9F6),
      ),
      home: isLoggedIn ? const MainNavigation() : const LoginPage(),
    );
  }
}