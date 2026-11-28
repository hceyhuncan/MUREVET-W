import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Firebase ayarları. Varsayılan: gerçek proje `murevet-dev` (europe-west1).
/// Yerel emülatörle çalışmak için:
///   flutter run --dart-define=USE_EMULATOR=true            (Android emülatörü, host 10.0.2.2)
///   flutter run -d chrome -t lib/main_admin.dart --dart-define=USE_EMULATOR=true --dart-define=EMULATOR_HOST=127.0.0.1
///
/// Bu değerler gizli değildir (Firebase istemci kimlikleri); erişim güvenlik kuralları ve
/// sunucu fonksiyonlarıyla korunur. Anahtarlar Google Cloud'da uygulamaya kısıtlanmalı (DOĞRULA).
const useEmulator = bool.fromEnvironment('USE_EMULATOR');
const emulatorHost = String.fromEnvironment('EMULATOR_HOST', defaultValue: '10.0.2.2');

/// Google ile girişte ID token'ın Firebase'e uygun olması için web istemci kimliği.
const googleServerClientId = '213850344705-9pkfgnafsqmgnio2tumru0padk888qtu.apps.googleusercontent.com';

const _android = FirebaseOptions(
  apiKey: 'AIzaSyBt7YXwBnlGS8AZXkMNOaBzmsB26mja2mc',
  appId: '1:213850344705:android:a1de230e42993f14061f00',
  messagingSenderId: '213850344705',
  projectId: 'murevet-dev',
  storageBucket: 'murevet-dev.firebasestorage.app',
);

const _web = FirebaseOptions(
  apiKey: 'AIzaSyCJ4emt1UaHFJuZLR6vzQ-TVZX2KBqTm0A',
  appId: '1:213850344705:web:7f84c92d06b0bde0061f00',
  messagingSenderId: '213850344705',
  projectId: 'murevet-dev',
  authDomain: 'murevet-dev.firebaseapp.com',
  storageBucket: 'murevet-dev.firebasestorage.app',
  measurementId: 'G-0BHS24NMW0',
);

/// Emülatör için sahte proje (testler ve yerel geliştirme).
const _demo = FirebaseOptions(
  apiKey: 'demo-key',
  appId: '1:000000000000:android:0000000000000000',
  messagingSenderId: '000000000000',
  projectId: 'demo-murevet',
  storageBucket: 'demo-murevet.appspot.com',
);

FirebaseOptions get firebaseOptions {
  if (useEmulator) return _demo;
  if (kIsWeb) return _web;
  if (defaultTargetPlatform == TargetPlatform.android) return _android;
  throw UnsupportedError('Murevet şimdilik Android ve web (yönetim paneli) için yapılandırıldı.');
}
