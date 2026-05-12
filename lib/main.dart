import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:job_portal/core/app_service.dart';
import 'package:job_portal/screens/home_screen.dart';
import 'package:job_portal/screens/login_screen.dart';

void main() {
  runApp(MultiProvider(providers: AppService.provideMultiProviders(), child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'job_portal',
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
    );
  }
}
