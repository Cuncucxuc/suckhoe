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
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAtus16uwJiuPOy51GjeKbSy-P7k7kLUlc',
    appId: '1:84929257610:web:7fa195e4e39b2519c54d73',
    messagingSenderId: '84929257610',
    projectId: 'suckhoe-c770d',
    authDomain: 'suckhoe-c770d.firebaseapp.com',
    storageBucket: 'suckhoe-c770d.firebasestorage.app',
    measurementId: 'G-DX5BML4VB3',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDLPcg1FjOUjSDjJitQfBCgUhiWyXVFZWk',
    appId: '1:84929257610:android:2f7a1ef5555bf6eac54d73',
    messagingSenderId: '84929257610',
    projectId: 'suckhoe-c770d',
    storageBucket: 'suckhoe-c770d.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAKlGEYdivoQR1CkjPKPABxe6GSxDO_JWQ',
    appId: '1:84929257610:ios:12547cc44a33d40dc54d73',
    messagingSenderId: '84929257610',
    projectId: 'suckhoe-c770d',
    storageBucket: 'suckhoe-c770d.firebasestorage.app',
    iosBundleId: 'com.example.suckhoe',
  );

}