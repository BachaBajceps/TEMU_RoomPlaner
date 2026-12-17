# Odbiór według prezentacji — 12.11.2026

> Raport historyczny dotyczący wersji z podanej daty. Bieżące działanie opisuje [architektura projektu](architecture.md), a najnowsze wyniki zawiera [instrukcja uruchomienia i testów](development.md#ostatnia-weryfikacja-dokumentacji).

## Wniosek

**Nie można jeszcze uznać całej aplikacji za realizację prezentacji.**
Edytor, oferty, kosztorys i prywatne udostępnianie mają rzeczywiste implementacje
i przeszły próbę na Androidzie. Główny brak to automatyczne skanowanie pokoju.
Usługa linków wymaga wdrożenia pod osiągalnym adresem HTTPS. Cel 30 FPS
wymaga pomiaru całego widoku na fizycznym telefonie; sam benchmark renderera
i wynik testów funkcjonalnych go nie potwierdzają.

Podstawą jest sześć slajdów pliku
[Room_Planner_prezentacja_6_slajdow.pptx](../presentation/concept_2026-11-09/output/Room_Planner_prezentacja_6_slajdow.pptx),
w szczególności slajdy 2 i 6. Nie zmieniano prezentacji w celu dopasowania jej
do aktualnego kodu. Slajdy o czterech osobach, harmonogramie do stycznia 2027,
pilocie i wydaniu są planem pracy zespołu, a nie dowodem wykonanego wdrożenia.

## Macierz wymagań

| Wymaganie z prezentacji | Ocena | Dowód i granica potwierdzenia |
|---|---|---|
| Automatyczny obrys pokoju, okna i drzwi z kamery | **Niewykonane** | CameraX robi rzeczywiste zdjęcie. Użytkownik wskazuje wzorzec i obrys; homografia przelicza płaską podłogę. Sobel wykrywa prostokątne krawędzie, nie rozpoznaje semantycznie drzwi i okien ani nie rekonstruuje całego pokoju. |
| Korekta obrysu, drzwi i okien | Wykonane, sprawdzone | Edytor narożników i otworów; testy geometrii i formularzy, próba obrysu L na emulatorze. Nie jest to korekta wyniku automatycznego skanera, którego jeszcze nie ma. |
| Edytor 2D/3D, wiele zapisanych projektów | Wykonane, sprawdzone | Zapis do rzeczywistych prywatnych plików Androida, ponowne otwarcie, osiem modeli GLB. Testy regresji kolizji, geometrii, zapisu i nieprzezroczystości renderera. |
| Oferta lub zamiennik dla umieszczonego mebla | Wykonane dla ograniczonego katalogu MVP | Osiem rzeczywistych produktów z wymiarami i stroną sklepu. Wyszukiwanie/filtry, własna oferta, przypisanie i potwierdzenie ceny. Slajd 6 dopuszcza ograniczony katalog i zamiennik. |
| Kosztorys mebli, materiałów i kosztów dodatkowych | Wykonane, sprawdzone | Meble, powierzchnie podłogi i ścian, stawki, własne pozycje, dostawa, montaż, rezerwa i CSV; całkowite kwoty w groszach. Brak ceny pozostaje brakiem, a nie zerowym kosztem. |
| Zmiana wyposażenia aktualizuje kosztorys | Wykonane, sprawdzone | Przypisanie oferty, duplikowanie, cofanie i ponawianie potwierdzone na emulatorze oraz w testach. |
| Prywatny link otwierany bez konta i wyłączany przez właściciela | Działa w integracji lokalnej; **brak publicznego wdrożenia** | Aplikacja publikuje do prawdziwego serwera Python/SQLite. Oddzielny klient bez tokenu właściciela odczytał projekt; po odwołaniu odczyt został zablokowany. Nie ma skonfigurowanej publicznej domeny HTTPS. |
| Kontrola publikacji i prywatność skanu | Potwierdzone w przejrzanym kodzie i testach HTTP | Publikacja jest jawna. Zdjęcie jest tymczasowe i lokalne; nie wchodzi do JSON projektu. Token wyłączenia jest poza projektem i poza odpowiedzią dla odbiorcy. Serwer nie udostępnia listy projektów. |
| Automatyczny zapis, edycja offline, tryb ręczny | Wykonane | Edytor używa prywatnego pliku i serializowanej kolejki zapisu; nie potrzebuje usługi HTTP. Test urządzenia sprawdza zapis i ponowne otwarcie. Szczegóły osobnej próby offline są poniżej. |
| Czytelny pion i poziom | Sprawdzone w objętych próbach | Widgety testowane przy różnych wymiarach oraz rzeczywista zmiana orientacji Androida podczas widoku 3D. Bez odtworzenia wcześniejszych wyjątków kontrolerów i nakładek. |
| Minimum 30 FPS sceny referencyjnej | **Niepotwierdzone** | Test funkcjonalny nie mierzy FPS. Dodano oddzielny benchmark rzeczywistego renderera w trybie profile; jego zakres i wynik opisano poniżej. Fizyczny telefon nie jest obecnie podłączony. |

Usunięty wcześniej moduł wyświetlania AR nie został przywrócony. Implementacja
automatycznego pomiaru i rozpoznawania wymaga wyboru architektury oraz prób na
rzeczywistych wnętrzach. Nie zastąpiono tego wymagania gotowym, fikcyjnym obrysem.

## Potwierdzone testy

Osobno uruchomiono zwykłą aplikację z włączonym trybem samolotowym i wyłączonym
Wi-Fi emulatora (airplane_mode_on=1, wifi_on=0). Utworzono własny projekt,
dodano łóżko, wymuszono zamknięcie procesu i ponownie uruchomiono aplikację.
Lista odtworzyła projekt 16 m² z jednym meblem. Potwierdza to zapis po restarcie
procesu bez połączenia z usługą. Po próbie usunięto wyłącznie projekt QA i
przywrócono ustawienia łączności. Zakończono również testowy serwer HTTP.

Środowisko: Windows 11, Flutter 3.47.8, Dart 3.13.7,
emulator-5554, Android 16 / API 36, x86_64.
Odczytany fingerprint: google/sdk_gphone64_x86_64/emu64xa:16/BE4B.251210.005/14574095:user/release-keys.

- flutter analyze --no-pub: brak problemów; obejmuje także integrację i sterownik.
- flutter test --no-pub --reporter expanded: **36/36**.
- python -m unittest discover -s server -p 'test_*.py' -v: **8/8**, rzeczywisty HTTP.
- Zwykłe flutter run -d emulator-5554 --no-resident --verbose: exit 0.
  Poprzedniego nieudanego uruchomienia z IDE nie udało się odtworzyć.
- Test integration_test/acceptance_test.dart: **zaliczony**, exit 0.
  Siedem punktów kontrolnych w
  [device-results.json](verification/2026-11-12/device-results.json).

Próba integracyjna uruchamia pełną aplikację i natywne wtyczki, zapisuje pliki
w prywatnym katalogu Androida oraz rozmawia z usługą HTTP. Nie podstawia
magazynu w pamięci, atrap kanałów platformowych ani fikcyjnej odpowiedzi serwera.
Tworzy i usuwa wyłącznie własny projekt testowy, przywraca ustawienie usługi.

Dla pokoju L o powierzchni 12 m² i ścianach 43,2 m² potwierdzono:
mebel 100 zł + podłoga 120 zł + ściany 216 zł + dostawa 10 zł + montaż 20 zł,
następnie rezerwa 10% = **512,60 zł**. Po duplikowaniu mebla:
**622,60 zł**. Kwota 100 zł jest kontrolowanym wejściem testowym formularza,
a nie deklaracją aktualnej ceny sklepowej. Sprawdzono CSV w systemowym schowku,
cofanie/ponawianie, pion/poziom, odczyt linku bez uprawnienia właściciela,
odwołanie linku i ponowne otwarcie zapisanego projektu.

Pierwsze uruchomienia nowego testu wymagały poprawienia jego przewijania
oraz oczekiwania na zakończenie asynchronicznego powrotu do listy projektów.
Nie obchodzono asercji budżetu ani nie zmieniano kodu produktu w celu ich zaliczenia.

## Kamera i sensory

W zwykłej aplikacji, nadal offline, udzielono kamerze jednorazowego dostępu
przez systemowy dialog Androida. CameraX pokazał rzeczywisty strumień VirtualScene,
zrobił zdjęcie, przeprowadził analizę i przekazał je do ekranu kalibracji
(0/4 wskazanych narożników). Po opuszczeniu ekranu tymczasowy JPEG z katalogu
cache/room_scan został usunięty. Nie zaznaczano fikcyjnego wzorca na ścianie;
nie uznaje się tej próby za test dokładności pomiaru prawdziwego pomieszczenia.

Zrzuty: [kamera](verification/2026-11-12/camera.png),
[podgląd modelu offline](verification/2026-11-12/offline-3d.png).
SensorService wykazał słuchacza SensorBridge po włączeniu sterowania ruchem
w widoku 3D; pod ekranem skanu słuchacz był nieobecny. Sterowanie wyłączono
po powrocie. To rzeczywista integracja z SensorManagerem emulatora,
nie certyfikacja fizycznego żyroskopu i akcelerometru telefonu.
W logach nowego procesu nie znaleziono wyjątków Fluttera ani AndroidRuntime
w objętej próbą sesji.

## Dane sklepowe

12.11.2026 ponownie otwarto wszystkie osiem kart IKEA wymienionych w
[PRODUCT_SOURCES.md](../lib/commerce/PRODUCT_SOURCES.md): łóżko, biurko,
szafę, krzesło, sofę, stół, lampę i regał. Strony produktów odpowiadały.
Istnienie karty nie gwarantuje stanu magazynu w wybranym sklepie.

Daty i kwoty referencyjne w aplikacji nadal odnoszą się do 09.11.2026.
Nie udawano bieżącego API cen ani dostępności. Model GLB przedstawia rodzaj mebla;
propozycja sklepowa może być zamiennikiem zgodnie ze slajdem 6.

## Wydajność i uruchomienie końcowe

Benchmark w trybie profile zakończył się powodzeniem na emulatorze. Dla pokoju
8 × 8 m i wszystkich ośmiu modeli wykonano 32 pomiary po trzech rozgrzewkowych,
przy pełnym obrocie kamery, płótnie 390 × 550 i buforze 585 × 825 pikseli.
Średnia: **32,53 ms** (30,74 obrazu/s); 95. percentyl: **48,43 ms**.
Dane: [render-performance.json](verification/2026-11-12/render-performance.json).

Pomiar obejmuje produkcyjną rasteryzację, transfer do/z izolatu i dekodowanie
obrazu. Nie obejmuje całego cyklu prezentacji klatki na ekranie, rysowania pokoju
ani reakcji na nieprzerwany strumień sensorów. Średnia przekracza 30 obrazów/s
minimalnie, a część klatek przekracza 33,3 ms. **Wymaganie stabilnych 30 FPS
na docelowym telefonie pozostaje nieodebrane.** Nie zastąpiono go pomiarem
odświeżania statycznego interfejsu Fluttera.

Po próbach zainstalowano i uruchomiono zwykłe lib/main.dart (flutter run,
exit 0), zamiast pozostawiać punkt wejścia testów. Artefakt debug:
build/app/outputs/flutter-apk/app-debug.apk.
SHA-256: C48B4B816D20C2995B999AC15C533CDDDDC2CD2F8BE7D61F1D3F655D27038376.

## Jakość kodu i testów

Nie znaleziono w produkcyjnym kodzie Dart/Kotlin/Python implementacji TODO,
UnimplementedError, fikcyjnych produktów example.com ani demonstracyjnego
licznika Fluttera. Nie jest to matematyczny dowód braku każdej zbędnej linii.
Gałęzie result.notImplemented() dotyczą nieobsługiwanych nazw metod kanału
platformowego i są prawidłowym elementem protokołu Fluttera.

Wcześniejsze usuwanie zbędnych platform, ikon szablonowych i martwych funkcji
opisano w [przeglądzie jakości](code_quality_review.md).
Pozostawione atrapy w testach jednostkowych służą izolowaniu regresji;
nie są częścią działającej aplikacji. Nowa próba urządzenia pokrywa także
rzeczywiste integracje.

## Powtórzenie próby

Uruchomić lokalny serwer w osobnym terminalu:

    python server/room_share_server.py --host 127.0.0.1 --port 8787 --database build/acceptance/shares.sqlite3 --public-base-url http://10.0.2.2:8787

Następnie:

    flutter drive --driver=test_driver/acceptance_driver.dart --target=integration_test/acceptance_test.dart -d emulator-5554 --no-pub

Na telefonie zmienić adres na osiągalny z urządzenia i przekazać
--dart-define=ACCEPTANCE_SHARE_SERVER=https://adres-uslugi.
Test może usunąć wyłącznie utworzony przez siebie projekt; nie używać jego
backendu testowego do publikowania prywatnych projektów użytkownika.

Oddzielny pomiar renderera:

    flutter drive --profile --driver=test_driver/acceptance_driver.dart --target=integration_test/render_performance_test.dart -d ID_URZADZENIA --no-pub

Po próbach zainstalować zwykły punkt wejścia:

    flutter run -t lib/main.dart -d ID_URZADZENIA --no-resident --no-pub

## Co pozostaje do pełnego odbioru

1. Rzeczywisty automatyczny skaner obrysu, okien i drzwi oraz jego ocena
   na zróżnicowanych pomieszczeniach; obecny tryb wspomagany nie zalicza tego punktu.
2. Publiczna usługa HTTPS z trwałym przechowywaniem i ustalonym operatorem,
   aby prywatny link działał poza lokalnym środowiskiem testowym.
3. Pomiar 30 FPS całego widoku na uzgodnionym fizycznym telefonie i scenie.
4. Pilot oraz przygotowanie wydania sklepowego z własnym kluczem podpisu.
   Obecna konfiguracja release ma deweloperski podpis; nie jest wydaniem sklepowym.
