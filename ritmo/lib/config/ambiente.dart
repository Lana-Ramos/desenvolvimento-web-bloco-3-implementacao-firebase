/// Escolhe a fonte de dados em tempo de compilação.
///
/// - `flutter run -d chrome`                               -> dados em memória (demonstração)
/// - `flutter run -d chrome --dart-define=USE_FIREBASE=true` -> Firebase (Auth + Firestore)
///
/// Os testes automatizados rodam sempre no modo em memória.
const bool usarFirebase = bool.fromEnvironment('USE_FIREBASE');
