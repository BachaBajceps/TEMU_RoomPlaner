// Pamięta, kto jest zalogowany.

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

// Stan konta. Gdy się zmieni, ekrany same się odświeżą.
class AccountSession extends ChangeNotifier {
  // Usługa logowania. Null = niedostępna.
  FirebaseAuth? _auth;
  // Zalogowana osoba. Null = nikt.
  User? _user;
  // Nasłuch zmian logowania.
  StreamSubscription<User?>? _subscription;
  // Trwające łączenie z Firebase.
  Future<void>? _initialization;
  // Czy jeszcze się łączymy?
  bool _loading = true;
  // Czy obiekt jest już zamknięty?
  bool _disposed = false;

  // Odczyt danych dla ekranów.
  FirebaseAuth? get auth => _auth;
  User? get user => _user;
  bool get loading => _loading;

  // Połącz się z Firebase.
  Future<void> initialize() {
    // Już połączone? Nic nie rób.
    if (_disposed || _auth != null) return Future<void>.value();
    // Już się łączy? Poczekaj na to samo połączenie.
    if (_initialization case final pending?) return pending;

    // Pokaż ładowanie i zacznij łączyć.
    _loading = true;
    final initialization = Future<void>.microtask(_initialize);
    _initialization = initialization;
    notifyListeners();
    return initialization;
  }

  // Właściwe łączenie.
  Future<void> _initialize() async {
    try {
      if (_disposed) return;
      // Do testów można użyć lokalnego Firebase.
      const localAuth =
          kDebugMode && bool.fromEnvironment('ROOM_AUTH_EMULATOR');
      // Testy: dane na niby. Normalnie: prawdziwy projekt.
      final app = localAuth
          ? await Firebase.initializeApp(
              name: 'room-planner-local',
              options: const FirebaseOptions(
                apiKey: 'demo-room-planner',
                appId: '1:1234567890:android:0000000000000000000000',
                messagingSenderId: '1234567890',
                projectId: 'demo-room-planner',
              ),
            )
          : await Firebase.initializeApp();
      if (_disposed) return;
      // Weź usługę logowania.
      final auth = FirebaseAuth.instanceFor(app: app);
      // 10.0.2.2 to komputer widziany z emulatora.
      if (localAuth) await auth.useAuthEmulator('10.0.2.2', 9099);
      if (_disposed) return;

      // Słuchaj, czy ktoś się zalogował lub wylogował.
      _subscription = auth.authStateChanges().listen(
        _updateUser,
        onError: (Object error, StackTrace stack) =>
            _updateUser(auth.currentUser),
      );
      // Zapamiętaj wynik.
      _auth = auth;
      _user = auth.currentUser;
    } catch (_) {
      // Błąd: logowanie niedostępne, reszta aplikacji działa.
      _auth = null;
      _user = null;
    } finally {
      // Koniec ładowania. Odśwież ekrany.
      _initialization = null;
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  // Zmienił się użytkownik.
  void _updateUser(User? user) {
    if (_disposed) return;
    _user = user;
    notifyListeners();
  }

  // Sprzątanie: przestań słuchać Firebase.
  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
