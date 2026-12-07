import 'package:firebase_core/firebase_core.dart';

/// Настройки Firebase, вписанные вручную (без flutterfire CLI).
/// Значения взяты из google-services.json.
class DefaultFirebaseOptions {
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: 'AIzaSyAERf__osbLX81uNkIY5BuclLAJvOGnP1k',
    appId: '1:31614583447:android:29a0cfd9e08f7c7d7edfd2',
    messagingSenderId: '31614583447',
    projectId: 'expense-tracker-6cdea',
    storageBucket: 'expense-tracker-6cdea.firebasestorage.app',
  );
}