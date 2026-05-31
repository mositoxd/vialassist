import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'app.dart';
import 'firebase_options.dart';
import 'features/solicitudes/providers/solicitud_realtime_provider.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  print('📩 Mensaje en background: ${message.messageId}');
  print('📦 Data background: ${message.data}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  print('🌐 BASE URL: ${AppConfig.baseUrl}');

  final stripeKey = dotenv.env['STRIPE_PUBLISHABLE_KEY'];

  print('🔑 STRIPE KEY MAIN: $stripeKey');

  if (stripeKey == null || stripeKey.isEmpty) {
    throw Exception('❌ STRIPE_PUBLISHABLE_KEY no configurada');
  }

  Stripe.publishableKey = stripeKey;

  await Stripe.instance.applySettings();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SolicitudRealtimeProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}