import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zalo/View/HomePage.dart';

import 'package:zalo/View/StartScreen.dart';
import 'package:zalo/ViewModel/AuthViewModel.dart';
import 'package:zalo/ViewModel/ChatViewModel.dart';
import 'package:zalo/ViewModel/PostViewModel.dart';
import 'package:zalo/ViewModel/UserViewModel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => AuthViewModel()),
    ChangeNotifierProvider(create: (_) => PostViewModel()),
    ChangeNotifierProvider(create: (_) => UserViewModel()),
    ChangeNotifierProvider(create: (_) => ChatViewModel()),
  ], child: MyApp()));
}

class MyApp extends StatelessWidget {
  final AuthViewModel authViewModel = AuthViewModel();

  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: authViewModel,
      child: MaterialApp(
        title: 'Ứng dụng của bạn',
        home:
            authViewModel.isLoggedIn() ? const HomePage() : const StartScreen(),
      ),
    );
  }
}
