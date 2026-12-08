import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sasacation/core/app_locale.dart';
import 'package:sasacation/core/connectivity_service.dart';
import 'package:sasacation/core/notification_service.dart';
import 'package:sasacation/core/sasacation_app.dart';
import 'package:sasacation/data/api/api_client.dart';
import 'package:sasacation/firebase_options.dart';
import 'package:sasacation/route/approuter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // S1.2: muat preferensi bahasa tersimpan sebelum UI pertama dibangun.
  await AppLocale.load();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Crash reporting + error tak tertangani. Crashlytics tidak tersedia di web.
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (!kIsWeb) {
      FirebaseCrashlytics.instance.recordFlutterError(details);
    }
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    if (!kIsWeb) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    return true;
  };

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await NotificationService.instance.initialize();

  // Deteksi offline global (tanpa dependency tambahan) untuk banner di seluruh app.
  ConnectivityService.instance.start();

  // Sesi kedaluwarsa (401): ApiClient sudah membersihkan sesi, di sini cukup
  // mengarahkan user kembali ke halaman login.
  ApiClient.onUnauthorized = () {
    try {
      Routes.router.go(AppRouter.login);
    } catch (_) {
      // Router belum/tidak siap (mis. saat startup) — redirect router akan
      // menangani flag login yang sudah dibersihkan.
    }
  };

  runApp(const LombokApp());
}
