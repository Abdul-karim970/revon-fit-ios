import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/auth.dart';
import 'core/session.dart';
import 'core/steps.dart';
import 'features/compliance/legal_ui.dart';
import 'firebase_options.dart';
import 'screens/auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  signedOutLegalLinks = (context) => LegalLinks(fallback: publicLegalResources(context));
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initializeDateFormatting();

  final options = DefaultFirebaseOptions.currentPlatform;
  if (options.apiKey.startsWith('REPLACE')) {
    runApp(const RevonApp(missingFirebase: true));
    return;
  }
  try {
    await Firebase.initializeApp(options: options);
  } catch (_) {
    runApp(const RevonApp(firebaseInitializationFailed: true));
    return;
  }
  session = Session(auth: FirebaseGateway(), steps: PhoneSteps());
  runApp(const RevonApp());
  await session.start();
}
