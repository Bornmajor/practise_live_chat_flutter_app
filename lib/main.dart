import 'package:flutter/material.dart';
import 'package:practise_live_chat_flutter_app/data/message_type.dart';
import 'package:practise_live_chat_flutter_app/presentation/auth_screen.dart';
import 'package:practise_live_chat_flutter_app/presentation/chat_screen.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isLogin = false;
  UserType? _selectedUserRole;

  //Callback update login state
  void _onChangeLogin(bool value) {
    setState(() {
      isLogin = value;
    });
  }

  void _onSelectUserRole(UserType userType) {
    setState(() {
      _selectedUserRole = userType;
    });
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: isLogin
          ? ChatScreen(
              onChangeLogin: _onChangeLogin,
              selectedUserRole: _selectedUserRole!,
            )
          : AuthScreen(
              onChangeLogin: _onChangeLogin,
              onSelectUserRole: _onSelectUserRole,
            ),
    );
  }
}
