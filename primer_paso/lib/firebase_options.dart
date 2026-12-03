import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      TargetPlatform.macOS => macos,
      TargetPlatform.windows => windows,
      _ => throw UnsupportedError(
        'Firebase no está configurado para esta plataforma.',
      ),
    };
  }

  static const String _apiKey = 'AIzaSyCUH0BMK950vuhvRFUcK7l-ZOqD5qsXRTQ';
  static const String _projectId = 'primerpaso-92fe3';
  static const String _messagingSenderId = '496098287203';
  static const String _storageBucket = 'primerpaso-92fe3.firebasestorage.app';

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBYbVGP_lk8nlkgf10N8hxzFplVXIqtHVY',
    appId: '1:598403359944:web:ac1ff27557e2900e3d31fd',
    messagingSenderId: '598403359944',
    projectId: 'primerpaso-9d702',
    authDomain: 'primerpaso-9d702.firebaseapp.com',
    storageBucket: 'primerpaso-9d702.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAoFE5XDqP0aS9oi_CDM_u4GpdU7iPZ4u0',
    appId: '1:598403359944:android:aa341bb33c2010cc3d31fd',
    messagingSenderId: '598403359944',
    projectId: 'primerpaso-9d702',
    storageBucket: 'primerpaso-9d702.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBivCnS4AWNe66RmxxkakZdPB5Qj0d45Bo',
    appId: '1:598403359944:ios:b8f68c0ec46efe0a3d31fd',
    messagingSenderId: '598403359944',
    projectId: 'primerpaso-9d702',
    storageBucket: 'primerpaso-9d702.firebasestorage.app',
    iosBundleId: 'com.example.primerPaso',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBivCnS4AWNe66RmxxkakZdPB5Qj0d45Bo',
    appId: '1:598403359944:ios:b8f68c0ec46efe0a3d31fd',
    messagingSenderId: '598403359944',
    projectId: 'primerpaso-9d702',
    storageBucket: 'primerpaso-9d702.firebasestorage.app',
    iosBundleId: 'com.example.primerPaso',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBYbVGP_lk8nlkgf10N8hxzFplVXIqtHVY',
    appId: '1:598403359944:web:67f46eea33cdc0cf3d31fd',
    messagingSenderId: '598403359944',
    projectId: 'primerpaso-9d702',
    authDomain: 'primerpaso-9d702.firebaseapp.com',
    storageBucket: 'primerpaso-9d702.firebasestorage.app',
  );
}
