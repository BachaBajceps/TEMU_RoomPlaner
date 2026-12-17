// Ekran konta: logowanie, rejestracja, reset hasła.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'account_session.dart';

// Ekran konta.
class AccountPage extends StatefulWidget {
  const AccountPage({super.key, required this.session});

  // Informacja, kto jest zalogowany.
  final AccountSession session;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  // Formularz. Pozwala sprawdzić wszystkie pola naraz.
  final _form = GlobalKey<FormState>();
  // Tekst wpisany w polach.
  final _email = TextEditingController();
  final _password = TextEditingController();
  // Prawda = rejestracja, fałsz = logowanie.
  bool _register = false;
  // Czy trwa wysyłanie?
  bool _busy = false;
  // Komunikat o błędzie.
  String? _error;
  // Zwykła informacja.
  String? _notice;

  // Sprzątanie pól tekstowych.
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Wykonaj akcję: pokaż ładowanie i złap błędy.
  Future<void> _run(Future<void> Function() action) async {
    // Nie klikaj dwa razy.
    if (_busy) return;
    // Schowaj klawiaturę.
    FocusScope.of(context).unfocus();
    // Włącz ładowanie i skasuj stare komunikaty.
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      // Wykonaj, np. logowanie.
      await action();
    } on FirebaseAuthException catch (error) {
      // Błąd z Firebase.
      if (mounted) setState(() => _error = _messageFor(error));
    } on Exception {
      // Każdy inny błąd.
      if (mounted) setState(() => _error = 'Spróbuj ponownie za chwilę.');
    } finally {
      // Zawsze wyłącz ładowanie.
      if (mounted) setState(() => _busy = false);
    }
  }

  // Zamień kod błędu na zrozumiały tekst.
  String _messageFor(FirebaseAuthException error) {
    // Firebase nie jest ustawiony.
    if (error.code == 'configuration-not-found' ||
        error.message?.contains('CONFIGURATION_NOT_FOUND') == true) {
      return 'Usługa logowania Firebase wymaga konfiguracji.';
    }
    // Wybierz tekst do kodu błędu.
    return switch (error.code) {
      'invalid-email' => 'Podaj poprawny adres e-mail.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Sprawdź adres e-mail i hasło.',
      'email-already-in-use' => 'Nie udało się utworzyć konta. Spróbuj zalogować się lub zresetować hasło.',
      'weak-password' ||
      'password-does-not-meet-requirements' => 'Wybierz silniejsze hasło.',
      'network-request-failed' =>
        'Sprawdź połączenie z internetem i spróbuj ponownie.',
      'too-many-requests' => 'Zbyt wiele prób. Spróbuj ponownie za chwilę.',
      'operation-not-allowed' =>
        'Logowanie e-mailem jest wyłączone w Firebase.',
      _ => 'Nie udało się wykonać operacji na koncie. Spróbuj ponownie.',
    };
  }

  // Sprawdź e-mail. Null = poprawny.
  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    // Musi być: coś@coś.coś
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
        ? null
        : 'Podaj poprawny adres e-mail.';
  }

  // Przycisk „Zaloguj się” lub „Utwórz konto”.
  Future<void> _submit(FirebaseAuth auth) async {
    // Formularz ma błędy? Nie wysyłaj.
    if (_busy || !_form.currentState!.validate()) return;
    // Odczytaj pola.
    final email = _email.text.trim();
    final password = _password.text;
    await _run(() async {
      // Nowe konto.
      if (_register) {
        await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        // Logowanie na istniejące konto.
        await auth.signInWithEmailAndPassword(email: email, password: password);
      }
      // Udało się: wyczyść hasło.
      if (mounted) {
        _password.clear();
        _register = false;
      }
    });
  }

  // Wyślij link do zmiany hasła.
  Future<void> _resetPassword(FirebaseAuth auth) => _run(() async {
    final email = _email.text.trim();
    // Najpierw sprawdź e-mail.
    final validationError = _validateEmail(email);
    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }
    try {
      // Firebase wysyła wiadomość.
      await auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      // Nie zdradzaj, że takiego konta nie ma.
      if (error.code != 'user-not-found') rethrow;
    }
    // Pokaż informację.
    if (mounted) {
      setState(
        () => _notice = 'Jeśli konto istnieje, otrzymasz link do zmiany hasła.',
      );
    }
  });

  // Formularz logowania i rejestracji.
  Widget _signIn(FirebaseAuth auth) => AutofillGroup(
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pole e-mail.
          TextFormField(
            controller: _email,
            enabled: !_busy,
            autocorrect: false,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Adres e-mail'),
            validator: _validateEmail,
          ),
          const SizedBox(height: 16),
          // Pole hasła.
          TextFormField(
            controller: _password,
            enabled: !_busy,
            // Ukryj wpisywane znaki.
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            autofillHints: [
              _register ? AutofillHints.newPassword : AutofillHints.password,
            ],
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(labelText: 'Hasło'),
            // Sprawdź hasło.
            validator: (value) {
              if (value == null || value.isEmpty) return 'Wpisz hasło.';
              if (_register && value.length < 6) {
                return 'Użyj co najmniej 6 znaków.';
              }
              return null;
            },
            // Enter na klawiaturze też wysyła.
            onFieldSubmitted: (_) => _submit(auth),
          ),
          const SizedBox(height: 24),
          // Główny przycisk.
          FilledButton(
            onPressed: _busy ? null : () => _submit(auth),
            child: Text(_register ? 'Utwórz konto' : 'Zaloguj się'),
          ),
          // Przełącz logowanie / rejestrację.
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _register = !_register;
                    _error = null;
                    _notice = null;
                    _password.clear();
                  }),
            child: Text(_register ? 'Mam już konto' : 'Zarejestruj się'),
          ),
          // Reset hasła tylko przy logowaniu.
          if (!_register)
            TextButton(
              onPressed: _busy ? null : () => _resetPassword(auth),
              child: const Text('Nie pamiętam hasła'),
            ),
          const SizedBox(height: 8),
          const Text('Z edytora pokojów możesz korzystać także bez konta.'),
        ],
      ),
    ),
  );

  // Widok po zalogowaniu.
  Widget _signedIn(FirebaseAuth auth, User user) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Zalogowano', style: Theme.of(context).textTheme.titleLarge),
      // Pokaż e-mail.
      if (user.email case final email?) SelectableText(email),
      const SizedBox(height: 24),
      // Wyloguj.
      OutlinedButton(
        onPressed: _busy ? null : () => _run(auth.signOut),
        child: const Text('Wyloguj się'),
      ),
    ],
  );

  // Wybierz, co pokazać.
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Konto')),
    // Odśwież, gdy zmieni się konto.
    body: ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final session = widget.session;
        // Trwa łączenie: kółko ładowania.
        if (session.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        final auth = session.auth;
        // Firebase nie działa: komunikat i ponowienie.
        if (auth == null) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Logowanie jest niedostępne. Sprawdź konfigurację Firebase aplikacji.',
                ),
                TextButton(
                  onPressed: session.initialize,
                  child: const Text('Spróbuj ponownie'),
                ),
              ],
            ),
          );
        }
        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              // Na szerokim ekranie nie rozciągaj formularza.
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  // Zalogowany? Pokaż konto. Nie? Pokaż formularz.
                  if (session.user case final user?)
                    _signedIn(auth, user)
                  else
                    _signIn(auth),
                  // Pasek ładowania.
                  if (_busy) const LinearProgressIndicator(),
                  // Błąd na czerwono.
                  if (_error case final message?)
                    Text(
                      message,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  // Zwykła informacja.
                  if (_notice case final message?) Text(message),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
