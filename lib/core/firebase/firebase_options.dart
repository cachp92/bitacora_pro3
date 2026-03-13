// IMPORTANTE: Este archivo debe generarse con FlutterFire CLI.
//
// Pasos para generarlo:
//   1. dart pub global activate flutterfire_cli
//   2. firebase login
//   3. flutterfire configure  (en la raíz del proyecto)
//
// Esto sobrescribirá este placeholder con los valores reales de tu proyecto Firebase.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions no está configurado para esta plataforma. '
          'Ejecuta: flutterfire configure',
        );
    }
  }

  // TODO: Reemplazar con los valores reales — ejecuta: flutterfire configure
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REEMPLAZAR',
    appId: 'REEMPLAZAR',
    messagingSenderId: 'REEMPLAZAR',
    projectId: 'REEMPLAZAR',
    authDomain: 'REEMPLAZAR',
    storageBucket: 'REEMPLAZAR',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REEMPLAZAR',
    appId: 'REEMPLAZAR',
    messagingSenderId: 'REEMPLAZAR',
    projectId: 'REEMPLAZAR',
    storageBucket: 'REEMPLAZAR',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REEMPLAZAR',
    appId: 'REEMPLAZAR',
    messagingSenderId: 'REEMPLAZAR',
    projectId: 'REEMPLAZAR',
    storageBucket: 'REEMPLAZAR',
    iosBundleId: 'REEMPLAZAR',
  );
}
