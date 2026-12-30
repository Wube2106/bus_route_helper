import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;

import '../../firebase_options.dart';
import 'app_environment.dart';

// A compile-time branch keeps emulator initialization out of production builds.
const _productionBuild =
    appFlavor == 'production' ||
    String.fromEnvironment('APP_ENV') == 'production';

Future<void> initializeFirebase(AppEnvironment environment) async {
  if (environment.isDevelopment == _productionBuild) {
    throw StateError('Firebase environment does not match the build.');
  }
  if (_productionBuild) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return;
  }

  // A demo project cannot access the existing production Firebase project.
  final options = FirebaseOptions(
    apiKey: 'AIzaSy000000000000000000000000000000000',
    appId: kIsWeb
        ? '1:123456789012:web:0000000000000000000000'
        : '1:123456789012:android:0000000000000000000000',
    messagingSenderId: '123456789012',
    projectId: 'demo-bus-route-helper',
    authDomain: 'demo-bus-route-helper.firebaseapp.com',
  );
  await Firebase.initializeApp(options: options);
  FirebaseFirestore.instance.useFirestoreEmulator(
    environment.emulatorHost,
    18080,
    automaticHostMapping: false,
  );
  await FirebaseAuth.instance.useAuthEmulator(
    environment.emulatorHost,
    19099,
    automaticHostMapping: false,
  );
}
