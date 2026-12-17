# Stan wdrożenia — 11.11.2026

> Raport historyczny dotyczący wersji z podanej daty. Bieżące działanie opisuje [architektura projektu](architecture.md), a najnowsze wyniki zawiera [instrukcja uruchomienia i testów](development.md#ostatnia-weryfikacja-dokumentacji).

## Wdrożone

| Obszar | Stan i sposób działania |
| --- | --- |
| AR | Usunięto widok AR, mostek ARCore, flutter_sceneview, lokalny fork oraz testy i skrypty wyłącznie dla AR. SDK i istniejących AVD nie kasowano. |
| Edytor | Obrys wielokątny 3–32 narożniki, kształt L, ręczna korekta współrzędnych, drzwi/okna przypisane do boków, ściany wewnętrzne. Kolizje uwzględniają wklęsły obrys. |
| Zapis | Każda zakończona zmiana, cofnięcie i ponowienie trafiają do kolejki automatycznego zapisu. Zapis atomowy, zachowana zgodność starszego JSON. |
| Oferty | Lokalne wyszukiwanie produktów po typie, nazwie, wymiarach i cenie; rzeczywiste linki sklepowe, własne oferty, potwierdzanie ceny, opcjonalne zastosowanie wymiarów z kontrolą kolizji. |
| Kosztorys | Wyposażenie, podłoga, ściany po odjęciu otworów, własne pozycje, transport, montaż i rezerwa; grosze, oznaczanie braków ceny i CSV. |
| Udostępnianie | Konfiguracja adresu serwera, test bez wysyłania projektu, tworzenie/aktualizacja migawki, kopiowanie i panel Androida, odwołanie linku. Backend HTTP + SQLite w server/. |
| Kamera | CameraX Preview + ImageCapture powiązane z cyklem życia; prywatna Activity, uprawnienie CAMERA, normalizacja orientacji zdjęcia i analiza krawędzi poza wątkiem UI. |
| Skan wspomagany | Kalibracja homografii przez 4 punkty i znane wymiary wzorca na podłodze, obrys z zaznaczonych punktów, kandydaci prostokątnych krawędzi zatwierdzani jako okno/drzwi. |
| Orientacja i sensory | Układ pionowy/poziomy; zachowane sterowanie 3D żyroskopem i akcelerometrem. |

Katalog ofert nie jest usługą cen/stanów magazynowych na żywo. Modele GLB są
ilustracjami typów mebli, nie modelami konkretnych produktów sklepowych.
Stare projekty i osiem lokalnych modeli zachowano.

## Weryfikacja

- Analiza Dart: bez błędów, ostrzeżeń i uwag.
- Testy Flutter: 36 scenariuszy — geometria, homografia, zapis, kolizje, kosztorys,
  formularze, klient HTTP, modele, renderer i orientacja.
- Serwer: 8 testów na rzeczywistym HTTP, w tym uprawnienia, aktualizacja,
  odwołanie linku, limity i walidacja.
- Końcowa kompilacja Android debug zakończyła się powodzeniem; APK zainstalowano
  i uruchomiono na emulator-5556 (Android 13 / API 33 / x86_64).
- APK zawiera osiem GLB i ABI arm64-v8a, armeabi-v7a, x86_64.
  Nie zawiera natywnych bibliotek ARCore, Filament ani gltfio.
- Nie ma już ostrzeżenia KGP pochodzącego z flutter_sceneview.
  Pozostają niezwiązane ostrzeżenia narzędzi: przestarzałe android.newDsl=false
  i compileSdk 37 powyżej zakresu testowanego przez AGP 9.1.0.

Na emulatorze ręcznie sprawdzono:

1. Utworzenie nowego projektu obok wcześniejszego projektu użytkownika.
2. Zdjęcie w CameraX, analizę krawędzi, przejście kalibracji i obliczenie obrysu.
   Punkty w tym teście były kontrolnymi danymi UI — nie jest to walidacja
   dokładności pomiaru prawdziwego pokoju.
3. Anulowanie skanu i usunięcie tymczasowego zdjęcia z cache.
4. Zmianę obrysu na L (12 m²), automatyczny zapis i odtworzenie po restarcie.
5. Kosztorys zgodny z obrysem: podłoga 12 m², ściany 43,2 m²;
   brakujące stawki oznaczone jako niepełny kosztorys.
6. Konfigurację lokalnego serwera, sprawdzenie połączenia, publikację z aplikacji,
   weryfikację linku i odwołanie przez właściciela. Podgląd HTTP: 200 przed,
   404 po odwołaniu.
7. Dodanie biurka GLB, podgląd 3D oraz obrót pion → poziom → pion.
   Brak wyjątków Fluttera w logach testowanej sesji.
8. Zachowanie wcześniejszego projektu użytkownika.

Podczas testu całego przepływu wykryto i naprawiono niezgodność transportu:
klient Dart wysyłał JSON jako chunked, a serwer wymaga Content-Length.
Klient ustawia teraz długość bajtów UTF-8; test sprawdza ten nagłówek.

## Pozostałe wymagania prezentacji

- **Pełny automatyczny skan obrysu, okien i drzwi nie jest zaimplementowany.**
  Obecna homografia wymaga ręcznego zaznaczania i wspólnej płaszczyzny wzorca
  oraz podłogi. Sobel wykrywa prostokątne krawędzie, nie rozpoznaje semantycznie
  okien i drzwi. Potrzebny jest osobny moduł rekonstrukcji i rozpoznawania
  oraz walidacja dokładności na zestawie rzeczywistych pomieszczeń.
- Publicznego serwera HTTPS i domeny nie wdrożono. Kod serwera działa lokalnie;
  instrukcja własnego wdrożenia jest w server/README.md.
- Nie potwierdzono wymagania 30 kl./s w scenie referencyjnej ani zużycia energii
  na fizycznym telefonie. Test emulatora nie zastępuje takich pomiarów.
- Nie wykonano nowych testów na fizycznym telefonie: podczas tej sesji dostępne
  były emulatory, bez urządzenia USB.
- Konfiguracja release nadal używa klucza debug ze szablonu. Wydanie sklepowe
  wymaga własnego podpisu, konfiguracji HTTPS i testów odbiorczych.

## Artefakt

build/app/outputs/apk/debug/app-debug.apk

SHA-256: 302E21D27FCA3832E92BB656AE73E1B78516EF6D8799D278A7106A1340E89CCD

To wersja debug do testów. Nie oznacza pełnego odbioru wszystkich wymagań prezentacji.
