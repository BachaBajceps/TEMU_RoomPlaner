# Przegląd jakości kodu — 12.11.2026

> Raport historyczny dotyczący wersji z podanej daty. Bieżące działanie opisuje [architektura projektu](architecture.md), a najnowsze wyniki zawiera [instrukcja uruchomienia i testów](development.md#ostatnia-weryfikacja-dokumentacji).

## Zakres i wynik

Przejrzano kod Dart, testy Flutter i HTTP, zależności, zasoby oraz integracje
Androida. Usunięto potwierdzone nieużywane elementy i szablony. Nie jest to
gwarancja braku wszystkich błędów ani odbiór produkcyjny całego produktu.

## Wprowadzone porządki

- Usunięto nieużywane scaffolding web/ i windows/. Aplikacja pozostaje projektem
  na Androida. Katalog third_party po wycofaniu AR był pusty i również go usunięto.
- Usunięto cupertino_icons oraz komentarze i przykłady szablonowe w pubspec,
  ustawieniach analizy i konfiguracji Androida. Odświeżono pubspec.lock.
- Zastąpiono logo Flutter własną wektorową ikoną rzutu pokoju: fallback API 24+,
  ikona adaptacyjna API 26+ i monochromatyczna API 33+.
- Usunięto nieużywane ProjectStore.saveAll, ScanRectangle.corners/edgeScore,
  opcję validateRoom oraz niewykorzystywane pole score w odpowiedzi dla Darta.
  Kalibracja zawsze waliduje wynik; analiza nadal używa wewnętrznego wyniku
  jakości krawędzi do wyboru kandydatów.
- FurnitureModel nie przechowuje już nieużywanego bufora źródłowego GLB po
  zdekodowaniu geometrii. Nie zmieniono siatek ani materiałów.
- Jawnie wymieniono osiem plików GLB w zasobach aplikacji; dokumentacja modeli
  i licencje pozostają w repozytorium.
- main.dart zawiera wyłącznie punkt wejścia. Konfiguracja aplikacji znajduje się
  w app.dart, ekran projektów w projects/projects_page.dart, edytor w
  editor/editor_page.dart, a bezpieczne dialogi w shared/project_dialogs.dart.
- Włączono dodatkowe reguły analizy: cancel_subscriptions, close_sinks i
  unawaited_futures. Nie dodawano wyłączeń reguł do maskowania problemów.

## Naprawione problemy

- Podgląd 3D wstrzymuje sensory i zlecanie nowych klatek po zasłonięciu inną
  trasą lub przejściu aplikacji w tło. Wznowienie wymaga aktywnej trasy i aplikacji.
- MainActivity jawnie zwalnia natywnego słuchacza sensorów przy odłączaniu
  silnika i niszczeniu Activity, również gdy Dart nie zdąży anulować strumienia.
- Wspólny widget zarządzający TextEditingController ma poprawną widoczność po
  rozdzieleniu bibliotek. Kontrolery nadal żyją do usunięcia dialogu z drzewa.
- Obsługa zapisu przed udostępnianiem nie przechwytuje już szerokim, pustym
  catch-em także błędów nawigacji.
- Otwarcie i zamknięcie niezmienionego kosztorysu nie dodaje już pustego wpisu
  do historii cofania. Rozszerzony test edytora sprawdza ten przypadek.

## Ocena testów

Nie usuwano testów ze względu na nazwę lub liczbę. Testy zapisu, geometrii,
kolizji, homografii, groszy, uprawnień do linków i cyklu życia dialogów
sprawdzają rzeczywiste regresje.

Usunięto jeden powierzchowny test podglądu 3D, który mógł zakończyć się przed
ukończeniem renderowania. Istniejący test renderera sprawdza teraz faktyczne
nieprzezroczyste piksele ośmiu modeli z czterech stron.
Wzmocniono asercje autosave, cofania/ponawiania i zapisu otworów.
Rozdzielono pliki testów skanu, modelu i magazynu projektów.

Dodano jedną regresję sensorów: zasłonięcie trasy, wznowienie aplikacji pod inną
trasą, powrót do podglądu, przejście w tło i usunięcie widgetu. Sprawdza ona
rzeczywiste wywołania listen/cancel kanału platformowego z atrapą Androida.

## Weryfikacja

- dart analyze lib test: brak błędów, ostrzeżeń i uwag.
- flutter test --no-pub: 36/36 scenariuszy zaliczonych.
- Testy serwera na rzeczywistym lokalnym HTTP: 8/8 zaliczonych.
- Gradle assembleDebug: kompilacja zakończona powodzeniem, w tym Kotlin i zasoby.
- APK: osiem modeli GLB, brak zasobów Cupertino i bibliotek ARCore/Filament/gltfio;
  poprawne warianty własnej ikony.
- Emulator-5554: aktualizacja bez usuwania projektów, uruchomienie edytora,
  widoczny model łóżka w 3D i przejście do kosztorysu. dumpsys sensorservice
  potwierdził rejestrację obu sensorów, ich odłączenie pod inną trasą oraz
  ponowną rejestrację po powrocie. Po teście sterowanie ruchem wyłączono.
  W logach procesu nie wystąpiły wyjątki Fluttera w sprawdzanej sesji.
  To test integracji na emulatorze, nie pomiar wydajności ani sensorów fizycznego telefonu.

Pierwsza kompilacja po usunięciu zduplikowanego zasobu launch_background
natrafiła na niespójny stan pośrednich zasobów. Ponowne wykonanie
:app:processDebugResources --rerun-tasks rozwiązało problem; nie usuwano SDK
ani danych emulatora.

Artefakt debug: build/app/outputs/apk/debug/app-debug.apk
SHA-256: 26D822EBC2FAC3C76621EA902271B7061882E680A3C1C67EBFD183C04789539D

## Zachowane celowo i pozostałe ograniczenia

- Zachowano identyfikator pakietu i format danych, aby nie odcinać dotychczasowych
  instalacji i projektów od ich danych.
- Zachowano metadata Fluttera, pliki generowane przez narzędzia, lokalny SDK/AVD,
  materiały prezentacji oraz licencje. To nie jest martwy kod aplikacji.
- Pozostają ostrzeżenia zgodności narzędzi AGP/compileSdk oraz deweloperski podpis
  release. Wydanie sklepowe wymaga własnego klucza i osobnego odbioru.
- Skan jest nadal wspomagany, katalog ofert lokalny, a publiczny hosting wymaga
  własnego wdrożenia. Ten przegląd nie zmienia wcześniejszego zakresu funkcji.
