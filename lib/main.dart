import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:totalx_task/controller/auth_provider.dart';
import 'package:totalx_task/controller/search_provider.dart';
import 'package:totalx_task/controller/user_provider.dart';
import 'package:totalx_task/view/userscreen.dart';
import 'package:totalx_task/view/home.dart';
import 'package:totalx_task/view/loginscreen.dart';
import 'package:totalx_task/view/otp.dart';
import 'controller/lazy_provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => Lazy_Provider()),
        ChangeNotifierProvider(create: (_) => Search_Provider() ),
      ],
      child: MaterialApp(
        title: 'User App',
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (_) => LoginScreen(),
          '/otp': (_) => OtpScreen(),
          '/home': (_) => HomeScreen(),
          '/add_user': (_) => UserScreen(),
        },
      ),
    );
  }
}
