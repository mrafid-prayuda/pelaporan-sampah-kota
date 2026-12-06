import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/screens/splash_screen.dart';
import 'package:apps/components/size_config.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:apps/components/routes/routes_config.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    debugPrint("✅ Firebase Berhasil Diinisialisasi");
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data['route'] != null) {
        String route = message.data['route'];
        debugPrint("Navigasi Notif (Background) ke: $route");
        navigatorKey.currentState?.pushNamed(route);
      }
    });
    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? message,
    ) {
      if (message != null && message.data['route'] != null) {
        String route = message.data['route'];
        debugPrint("Navigasi Notif (Terminated) ke: $route");
        Future.delayed(const Duration(seconds: 1), () {
          navigatorKey.currentState?.pushNamed(route);
        });
      }
    });
  } catch (e) {
    debugPrint("⚠️ Peringatan: Firebase gagal jalan. Error: $e");
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return MaterialApp(
      navigatorKey: navigatorKey,
      routes: appRoutes,
      debugShowCheckedModeBanner: false,
      initialRoute: SplashScreen.routeName,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Lexend',
        scaffoldBackgroundColor: primaryColor,
      ),
    );
  }
}
