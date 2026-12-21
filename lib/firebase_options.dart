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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBIxsnqFmIT4hrJQX9xX3klceZe7lqxTjI',
    appId: '1:293675979976:web:50589cb7b2020bc88941fd',
    messagingSenderId: '293675979976',
    projectId: 'weatherlogin-ef6f4',
    authDomain: 'weatherlogin-ef6f4.firebaseapp.com',
    storageBucket: 'weatherlogin-ef6f4.firebasestorage.app',
    measurementId: 'G-7WWWWKJL99',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAnStfJnB2PAYBJpdGFNs17AFNMY-aKSms',
    appId: '1:293675979976:android:f1e23868cb00a34d8941fd',
    messagingSenderId: '293675979976',
    projectId: 'weatherlogin-ef6f4',
    storageBucket: 'weatherlogin-ef6f4.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAOUiBO9jq3E7oCs5Lgb82fT0H-2D15h98',
    appId: '1:293675979976:ios:b1b9c5606a0546168941fd',
    messagingSenderId: '293675979976',
    projectId: 'weatherlogin-ef6f4',
    storageBucket: 'weatherlogin-ef6f4.firebasestorage.app',
    iosBundleId: 'com.example.flutterResponsiveLoginUi',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAOUiBO9jq3E7oCs5Lgb82fT0H-2D15h98',
    appId: '1:293675979976:ios:b1b9c5606a0546168941fd',
    messagingSenderId: '293675979976',
    projectId: 'weatherlogin-ef6f4',
    storageBucket: 'weatherlogin-ef6f4.firebasestorage.app',
    iosBundleId: 'com.example.flutterResponsiveLoginUi',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBIxsnqFmIT4hrJQX9xX3klceZe7lqxTjI',
    appId: '1:293675979976:web:81786a8e9abd7ba28941fd',
    messagingSenderId: '293675979976',
    projectId: 'weatherlogin-ef6f4',
    authDomain: 'weatherlogin-ef6f4.firebaseapp.com',
    storageBucket: 'weatherlogin-ef6f4.firebasestorage.app',
    measurementId: 'G-YYQJX4D849',
  );
}
