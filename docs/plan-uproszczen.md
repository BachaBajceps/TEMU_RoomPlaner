# Room Planner. Plan uproszczenia kodu na zajęcia

> **Status: wdrożono wariant C, bez odczytu starszych projektów.** Plan opisuje wersję bazową z commita `8836250`, dlatego część linków prowadzi do plików, których już nie ma. Aktualny kod opisuje [architektura](architecture.md).

Punkt odniesienia to lokalny commit `8836250` z 17 grudnia 2026 r. Poniższe zmiany były propozycją. Wersja bazowa pozwala nadal pokazać pełny zakres projektu.

**Polecam wariant studencki z zachowaniem 2D i 3D.** Użytkownik tworzy pokój, ustawia meble, pobiera ofertę IKEA i widzi koszt wyposażenia. Po zamknięciu aplikacji wraca do zapisanego układu. Na zajęciach każdy krok można pokazać w interfejsie i wskazać odpowiadający mu fragment kodu.

## Jak mierzyć prostotę

Na przykładzie jednego krzesła powinno dać się odpowiedzieć na cztery pytania.

1. **Gdzie powstaje mebel?** [Katalog](../lib/model/furniture_catalog.dart) podaje typ, rozmiar i kolor. Edytor szuka wolnego miejsca.
2. **Kto sprawdza położenie?** [Geometria](../lib/model/room_geometry.dart) sprawdza obrys, ściany i pozostałe meble przy użyciu biblioteki JTS.
3. **Co zmienia się po puszczeniu palca?** [Plan](../lib/editor/plan_canvas.dart) kończy przeciąganie. [Edytor](../lib/editor/editor_page.dart) zatwierdza zmianę i zapisuje krok historii.
4. **Skąd krzesło wraca po restarcie?** [Kontroler projektów](../lib/projects/projects_controller.dart) korzysta z [bazy SQLite](../lib/storage/project_store.dart). Wiersz zawiera zapis pokoju w JSON.

Po każdej zmianie przejdź tę ścieżkę. Jeżeli trzeba wyjaśnić nową warstwę, generator albo drugi sposób zapisu, sprawdź, jaki konkretny problem to rozwiązuje.

## Co zajmuje miejsce w obecnej wersji

Pomiar obejmuje 38 plików `.dart` w katalogu `lib`, łącznie z komentarzami i pustymi liniami. Testy są poza pomiarem. Własny kod podglądu HTML i JavaScript ma osobno 149 linii, Kotlin 5, a serwer Python 372. Gotowa biblioteka Three.js jest zależnością zewnętrzną.

| Obszar | Linie Darta | Główna przyczyna złożoności |
| --- | ---: | --- |
| Edytor | 2152 | Zmiana obrysu, przesuwanie mebli, dialogi i obsługa orientacji |
| Oferty | 1022 | Dwa sposoby pobierania danych, filtry i formularz ręczny |
| Kosztorys | 892 | Stawki, usługi, pozycje własne, rezerwa i CSV |
| Udostępnianie | 698 | Adresy serwerów, tokeny, publikacja, aktualizacja i odwołanie |
| Modele i geometria | 639 | Zgodność zapisów, obrysy, otwory, kolizje |
| Podgląd, tekstury i czujniki | 355 | WebView, ładowanie modeli i cykl życia sensorów |
| Konto | 334 | Formularze oraz stan sesji Firebase |
| Lista projektów, zapis, wspólne pola i start | 563 | Nawigacja, SQLite i obsługa formularzy |
| **Razem** | **6655** | **Edytor, oferty i kosztorys stanowią 61% kodu** |

## Wariant A – prostszy kod przy obecnych funkcjach

Od tego etapu warto zacząć. Zmiany można wprowadzać niezależnie i sprawdzać po każdej z nich.

| Kolejność | Fragment | Co zmienić | Jak sprawdzić |
| --- | --- | --- | --- |
| 1 | [Edytor](../lib/editor/editor_page.dart) i [historia](../lib/editor/project_history.dart) | Zostawić na ekranie otwieranie okien, komunikaty i zaznaczenie. Operacje dodaj, przesuń, obróć, skopiuj i usuń umieścić obok siebie w jednym kontrolerze edytora. Wykorzystać istniejącą historię jako jedyne źródło bieżącego pokoju. | Przesunąć krzesło, cofnąć i ponowić. Jeden ruch daje jeden wpis i jeden zapis. |
| 2 | [Plan 2D](../lib/editor/plan_canvas.dart) | Podzielić rysowanie na nazwane metody podłogi, ścian, otworów i mebli. W trakcie ruchu pokazywać propozycję położenia. Po puszczeniu palca zatwierdzać ją we wspólnej funkcji używanej także przez obrót. | Przeciągnąć mebel poza pokój i na inny mebel. Obie próby mają zachować ostatnią poprawną pozycję. |
| 3 | [Oferta](../lib/commerce/purchase_dialog.dart) i [formularze kosztorysu](../lib/budget/budget_dialogs.dart) | Zastąpić kontrolery pól odczytywanych dopiero przy zapisie przez `TextFormField(initialValue, onSaved)`. Pozostawić kontrolery dla pól zmienianych programowo, np. po pobraniu ceny IKEA. Współdzielić odczyt kwot i wymiarów. | Wpisać 1,25 i 1.25, zamknąć okno z otwartą klawiaturą, ponownie otworzyć. |
| 4 | [Lista ofert](../lib/commerce/offer_picker_screen.dart) i [kosztorys](../lib/budget/budget_screen.dart) | Użyć `Card` z `ListTile` dla zwykłego wiersza. Zostawić osobną sekcję dla działań i dłuższych nazw. Dla pobierania ofert pokazywać jeden stan ekranu naraz – ładowanie, wynik, pusty wynik albo błąd z katalogiem offline. | Odłączyć internet. Sprawdzić komunikat, cenę ręczną i ponowne pobranie danych. |
| 5 | [Udostępnianie](../lib/sharing/share_project_screen.dart) | Jeśli linki zostają, oddzielić ustawienia serwera od ekranu gotowego linku. Zostawić możliwość odwołania wcześniej wydanych linków. Nie usuwać sprawdzenia, do którego serwera trafia token właściciela. | Utworzyć link, opublikować zmianę, odwołać link i potwierdzić brak dalszego dostępu. |

### Przepływ po pierwszym kroku

```text
PlanCanvas → EditorPage → EditorController → ProjectHistory
                                 ↓
                         ProjectsController → ProjectStore → SQLite
```

Kontroler edytora ma istnieć tylko na czas edycji pokoju. Globalny kontroler nadal obsługuje listę projektów. Jeżeli wyodrębnienie kontrolera skończy się samym przekazywaniem metod między klasami, prostsze będą zwykłe funkcje obok modelu. Podział długiej metody może nawet dodać kilka linii.

## Wariant B – rekomendowany zakres na zajęcia

Wprowadzić po sprawdzeniu, czy prowadzący wymaga linku dostępnego w przeglądarce, dowolnego obrysu i pełnego kosztorysu. Każda pozycja zmienia zakres demonstracji.

| Priorytet | Co usunąć lub ograniczyć | Co użytkownik zachowa | Orientacyjny spadek liczby linii Darta |
| --- | --- | --- | ---: |
| 1 | Serwer prywatnych linków, ustawienia, zarządzanie publikacją i tokenami | Wysyłanie kopii JSON i otwieranie jej jako nowego projektu. Odbiorca potrzebuje aplikacji. Brak zdalnego odwołania lub aktualizacji kopii. | 480–580 |
| 2 | Wyszukiwanie po numerze artykułu, rozbudowane filtry i ręczna edycja parametrów produktu | Jedno zapytanie IKEA po kategorii, filtr nazwy, cena, otwarcie sklepu i ręczna korekta ceny. Model zachowuje wymiary wybrane w edytorze. | 250–400 |
| 3 | Rezerwa, osobne stawki usług, rozbudowane pozycje dodatkowe i eksport CSV | Lista mebli, cena podłogi i ścian za m², pojedyncza pozycja „Inne koszty” i suma. Nieznana cena jest widoczna. | 300–450 |
| 4 | Dowolne przesuwanie narożników i automatyczne przestawianie wszystkich mebli po zmianie obrysu | Prostokąt i kształt L z wpisywanymi wymiarami. Gdy układ się nie mieści, edytor wskazuje problem i zachowuje poprzedni obrys. | 240–350 |

**Szacunek po tych czterech zmianach to około 4900–5400 linii Darta.** Zakres wynika z odjęcia 1270–1780 linii od 6655. To założenia do sprawdzenia po implementacji. Usunięcie serwera oznacza dodatkowo 372 linie Pythona poza tym rachunkiem. Jeżeli prowadzący wymaga linków, pomiń pierwszy punkt.

### Jak zastąpić serwer plikiem

- Do eksportu użyć istniejącego `RoomProject.toJson(includeTextures: false)`, kodowania UTF-8 i systemowego udostępniania pliku. Zachowuje to obecne zasady dotyczące zdjęć. [share_plus](https://pub.dev/packages/share_plus)
- Do importu dodać przycisk „Otwórz projekt” i systemowy wybór pliku. Odczytać zwykły projekt lub obiekt z polem `project` ze starszego eksportu serwera. [file_selector](https://pub.dev/packages/file_selector)
- Sprawdzić format, rozsądny rozmiar pliku, poprawność obrysu i zgodność typów mebli z katalogiem. Nadać nowy identyfikator pokoju. Zachować identyfikatory mebli, bo wiążą je z cenami. Błąd ma przerwać import przed zapisem.
- Przed wyłączeniem obsługi serwera rozstrzygnąć, co zrobić z aktywnymi linkami. Usunięcie kodu klienta nie usuwa już opublikowanych danych. Zachować możliwość ich odwołania do zakończenia migracji.

## Wariant C – maksymalne uproszczenie

Około 3000 linii to cel dla mniejszej aplikacji demonstracyjnej. Z obecnej wersji należałoby usunąć 3655 linii Darta, czyli około 55%. Samo wycięcie walidacji i zamiana kontrolek nie przyniosą takiej redukcji.

Po wariancie B ograniczyć nowe pokoje do prostokątów. Usunąć przegrody, osobne narzędzia drzwi i okien, fotografowanie materiałów, zaawansowaną edycję wyglądu i import projektów. Zostawić katalog mebli o stałych wymiarach, przeciąganie, obrót o 90°, usuwanie, zapis, pobieranie ofert i sumę cen. W wersji z 3D zachować gotowy podgląd Three.js i sterowanie ruchem. Uprościć geometrię nowych układów do prostokątów, jeżeli wszystkie obsługiwane kąty są wielokrotnościami 90°.

**Warunek zgodności.** Starszy pokój w kształcie L musi zachować obrys, tekstury i kosztorys. Jeśli uproszczona wersja nie potrafi go edytować, otworzyć go tylko do odczytu lub prowadzić demonstrację na osobnej bazie. Nie zapisywać starego pokoju jako pustego prostokąta. Zgodność z każdą starszą funkcją może znacznie podnieść rozmiar wariantu C. Dlatego nie traktowałbym 3000 linii jako kryterium odbioru.

## Gotowe elementy warte użycia

| Potrzeba | Wybór | Dlaczego |
| --- | --- | --- |
| Stan całej aplikacji | Obecny `ChangeNotifier` i [ListenableBuilder](https://api.flutter.dev/flutter/widgets/ListenableBuilder-class.html) | Wystarczą do listy projektów i konta. Jeden mechanizm powiadamiania. |
| Formularze i listy | [TextFormField](https://api.flutter.dev/flutter/material/TextFormField-class.html), [ListTile](https://api.flutter.dev/flutter/material/ListTile-class.html) | Obsługa zapisu formularza i gotowy układ typowego wiersza. |
| Zapis offline | Obecne `sqflite`, `synchronized`, `dart:convert` | Jeden pokój w jednym wierszu. Zachować migrację starszych plików i kolejność zapisów. |
| Konto | Obecne `firebase_auth`. Opcjonalnie [Firebase UI Auth](https://pub.dev/packages/firebase_ui_auth) | Gotowe ekrany logowania i profilu mają sens po sprawdzeniu zgodności z wersją Firebase, języka polskiego i logowania testowego. |
| Podgląd 3D | Obecne `webview_flutter`, Three.js, `GLTFLoader`, `OrbitControls` | Kod projektu ustawia scenę. Biblioteka ładuje modele i obraca kamerę. Podgląd działa lokalnie. |
| Czujniki i zdjęcia | Obecne `sensors_plus`, `image_picker`, `image` | Zachować odczyty obu czujników i wyłączanie nasłuchu w tle. |
| Model danych | Ręczny JSON dla obecnego projektu. Opcjonalnie [json_serializable](https://pub.dev/packages/json_serializable) | Generator zmniejsza liczbę ręcznych przypisań, ale dodaje generowanie plików i zasady migracji. Przy tej skali łatwiej pokazać jeden zapis bez generatora. |
| Sieć i ceny | Obecne `http` i kwoty w groszach | Zachować obsługę błędu sieci, pustej odpowiedzi, braku ceny i różnicy między 0 zł a brakiem danych. |

## Odbiór po każdym etapie

1. Uruchomić `flutter analyze` i `flutter test`. Przy zachowanym serwerze wykonać też `python -m unittest discover -s server -p "test_*.py"`.
2. Otworzyć zapisany pokój, przesunąć mebel, sprawdzić kolizję, cofnąć ruch i ponownie uruchomić aplikację bez internetu. Porównać obrys, meble i ceny.
3. Pokazać logowanie Firebase, jedno pobranie z IKEA oraz błąd przy braku sieci. Po wylogowaniu projekty pozostają lokalne.
4. Na telefonie sprawdzić obrót sceny i pochylenie z żyroskopu i akcelerometru. Przy zachowanym aparacie wykonać zdjęcie i sprawdzić je po restarcie.
5. Przy wymianie przez pliki dwukrotnie zaimportować ten sam pokój. Oryginał i obie kopie muszą się otwierać niezależnie. Uszkodzony plik nie może zmienić bazy.

Każdy etap zakończyć osobnym commitem. Do porównań z wersją bazową służy `git diff --stat 8836250 HEAD`. [Instrukcja uruchomienia i testów](development.md).
