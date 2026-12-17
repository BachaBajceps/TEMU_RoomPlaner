# Uruchomienie i testowanie wersji C

Wykonuj polecenia z katalogu zawierającego `pubspec.yaml`.

## Środowisko

| Element | Konfiguracja projektu |
| --- | --- |
| Flutter i Dart | Sprawdzono Flutter 3.47.8 z Dartem 3.13.7. Ograniczenie Darta jest w [pubspec.yaml](../pubspec.yaml). |
| Android | Urządzenie lub emulator z API 24 lub nowszym. Do budowania zainstaluj platformę SDK z `compileSdk = 37`, Platform-Tools oraz komponenty wskazane przez `flutter doctor -v` i Gradle. |
| Gradle i JDK | Gradle Wrapper 9.3.1, AGP 9.1.0, Kotlin 2.4.0 w konfiguracji projektu. Sprawdzono JDK 21. Kod Androida ma docelowy bajtkod Java/Kotlin 17. |


W Android Studio otwórz główny katalog projektu Flutter. Jeżeli narzędzia zgłaszają błędne ścieżki, sprawdź `sdk.dir` i `flutter.sdk` w lokalnym pliku `android/local.properties`. `android/gradlew.bat` korzysta z wersji zapisanej w [Gradle Wrapperze](../android/gradle/wrapper/gradle-wrapper.properties). Katalog `.android-sdk-local` zawiera materiały robocze tego stanowiska. Na innym komputerze użyj własnego SDK i własnych ścieżek.

## Uruchomienie i instalacja

Włącz emulator w Menedżerze urządzeń Android Studio albo podłącz telefon z debugowaniem USB i zaakceptuj połączenie na urządzeniu.

```powershell
flutter doctor -v
flutter pub get
flutter devices
flutter run -d ID_URZADZENIA
```

## Firebase Authentication

1. W Firebase zarejestruj aplikację Android z identyfikatorem `com.roomplaner.example.room_planer` ustawionym w [module Android](../android/app/build.gradle.kts).
2. Umieść pobrany `google-services.json` w `android/app/`. Gradle włącza wtyczkę Google Services, gdy ten plik istnieje.
3. W **Authentication → Sign-in method** włącz **Email/Password**. Przebuduj aplikację i sprawdź rejestrację, logowanie i wylogowanie z konta testowego. [Konfiguracja Androida w Firebase](https://firebase.google.com/docs/android/setup) · [Konfiguracja logowania hasłem](https://firebase.google.com/docs/auth/android/password-auth).

Na emulatorze Androida dostępna jest też lokalna próba Auth. Mając Node.js z `npx`, uruchom dwa polecenia w osobnych terminalach. [Konfiguracja portów](../firebase.json).

```powershell
npx -y firebase-tools@latest emulators:start --only auth --project demo-room-planner
```

```powershell
flutter run -d emulator-5554 --dart-define=ROOM_AUTH_EMULATOR=true
```

`ROOM_AUTH_EMULATOR` działa w debug. Aplikacja używa adresu `10.0.2.2:9099` z emulatora. Konta utworzone w tej konfiguracji należą do lokalnej usługi testowej.

## Testowanie

```powershell
flutter analyze
flutter test
```

Testy integracyjne uruchamiaj na osobnym emulatorze z WebGL, akcelerometrem i żyroskopem. Narzędzia testowe instalują własny pakiet pod identyfikatorem aplikacji, więc dane tej instalacji mogą zostać utracone. Wstaw identyfikator z `flutter devices`.

```powershell
flutter test integration_test -d ID_EMULATORA
```

Aby dodatkowo przejść rejestrację, logowanie i wylogowanie w lokalnym Firebase oraz pobrać bieżące oferty IKEA, uruchom emulator Auth zgodnie z instrukcją powyżej, a następnie wykonaj poniższą komendę. Test API wymaga internetu.

```powershell
flutter test integration_test/acceptance_test.dart -d ID_EMULATORA --dart-define=ROOM_AUTH_EMULATOR=true --dart-define=ROOM_LIVE_IKEA=true
```

## Przygotowanie APK

```powershell
flutter build apk --debug
```

Plik wynikowy to `build/app/outputs/flutter-apk/app-debug.apk`. [Konfiguracja Gradle](../android/app/build.gradle.kts) stosuje klucz deweloperski również do wariantu release. Do dystrybucji potrzebny jest własny podpis.

### Ostatnia weryfikacja dokumentacji

Wersja C zastąpiła wcześniejszy edytor i serwer udostępniania. Raporty z listopada opisują starszą wersję. Do sprawdzenia aktualnej aplikacji na fizycznym telefonie użyj [scenariusza pokazu](user-guide.md#scenariusz-pokazu).
