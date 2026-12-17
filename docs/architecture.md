# Jak działa wersja C

## Jak opowiedzieć o kodzie na zajęciach

Na przykładzie biurka można prześledzić całą drogę od dotknięcia ekranu do zapisu.

1. [Katalog](../lib/model/furniture_catalog.dart) tworzy mebel o stałych wymiarach i własnym identyfikatorze. [Edytor](../lib/editor/editor_page.dart) szuka wolnego miejsca.
2. [Plan 2D](../lib/editor/plan_canvas.dart) przelicza przesunięcie palca z pikseli na metry. Podczas ruchu trzyma wyłącznie tymczasową pozycję.
3. [Geometria](../lib/model/room_geometry.dart) sprawdza, czy prostokąt mebla mieści się w pokoju i czy nie nakłada się na sąsiednie prostokąty. Po obrocie o 90° szerokość i głębokość zamieniają się miejscami.
4. Po puszczeniu palca edytor zatwierdza jedną zmianę w [historii](../lib/editor/project_history.dart). Cofanie i ponawianie również zapisują wynik.
5. [Kontroler projektów](../lib/projects/projects_controller.dart) zapisuje pokój w [SQLite](../lib/storage/project_store.dart) i powiadamia obserwujące widżety. Po restarcie odczytuje projekty z tej samej bazy.

## Stan i zapis

[RoomPlannerApp](../lib/app.dart) tworzy na czas życia aplikacji dwa obiekty ChangeNotifier. ProjectsController zarządza listą zapisanych pokoi. [AccountSession](../lib/account/account_session.dart) obserwuje zmiany użytkownika Firebase Auth. ListenableBuilder odświeża odpowiednie ekrany. Brak konta lub błąd inicjalizacji Firebase nie blokuje odczytu z SQLite.

Każdy projekt zajmuje jeden wiersz w pliku `projects.sqlite3`. Kolumna `snapshot` przechowuje JSON. Biblioteka synchronized porządkuje zapisy, a transakcja aktualizuje istniejący wiersz albo wstawia nowy.

[RoomProject](../lib/model/room_project.dart) zamienia pokój i meble na JSON w `toJson` i odtwarza je w `fromJson`. Ten sam JSON trafia do sceny 3D. Projekty z wcześniejszych wersji aplikacji nie są wczytywane.

## Sieć i ceny

[Klient HTTP](../lib/commerce/ikea_catalog_client.dart) wysyła do IKEA identyfikator kategorii i limit 48 produktów. Z odpowiedzi pobiera nazwę, cenę w PLN i odnośnik. [Ekran ofert](../lib/commerce/offer_picker_screen.dart) pokazuje ładowanie, pustą listę, błąd połączenia, przekroczenie 12 sekund lub błąd danych. Po nieudanej próbie udostępnia lokalne przykłady i ponowienie.

Wybór oferty zapisuje nazwę i kwotę przy meblu. Cena jest liczbą całkowitą w groszach. Brak ceny to null. Dzięki temu 0 zł nie zwiększa liczby brakujących wycen.

## Widok 3D i czujniki

[Podgląd](../lib/visual/room_preview_3d.dart) przekazuje geometrię pokoju i używane modele GLB do lokalnego WebView. [Skrypt sceny](../assets/preview/room.js) korzysta z Three.js, GLTFLoader i OrbitControls. Do wczytania sceny nie potrzeba internetu.

[MotionButton](../lib/visual/motion_button.dart) pobiera dane przez sensors_plus. Akcelerometr określa nachylenie i kierunek grawitacji. Żyroskop dostarcza prędkość obrotu. Pomnożenie jej składowej wokół pionu przez czas między próbkami daje zmianę kąta kamery. Po ukryciu podglądu lub przejściu w tło nasłuch zostaje zatrzymany.
