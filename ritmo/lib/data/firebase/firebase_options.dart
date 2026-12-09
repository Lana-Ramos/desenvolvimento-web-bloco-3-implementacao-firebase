import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBmHaqNnUeUbFXIRCKUx0LgiC0gkoOuZNo',
    appId: '1:118796601207:web:7f08b03728fac2f9e98372',
    messagingSenderId: '118796601207',
    projectId: 'ritmo-ca85b',
    authDomain: 'ritmo-ca85b.firebaseapp.com',
    storageBucket: 'ritmo-ca85b.firebasestorage.app',
  );

  static FirebaseOptions get currentPlatform {
    if (web.apiKey == 'COLE_AQUI' || web.projectId == 'COLE_AQUI') {
      throw StateError(
        'Firebase não configurado. Preencha lib/data/firebase/firebase_options.dart '
        'com os dados do app web (veja PASSO_A_PASSO_FIREBASE_E_PUBLICACAO.md).',
      );
    }
    return web;
  }
}
