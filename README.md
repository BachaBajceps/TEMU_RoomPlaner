# Room Planner · wersja C

Aplikacja Flutter na Androida do urządzenia prostokątnego pokoju i policzenia kosztu mebli. Projekty i modele 3D są dostępne bez sieci. Konto jest opcjonalne.

## Uruchomienie

```powershell
flutter pub get
flutter devices
flutter run -d ID_URZADZENIA
```

Wybierz **Nowy projekt → Pokój**, wpisz wymiary, a następnie dodaj mebel. Dotknij torby przy zaznaczonym meblu, aby pobrać oferty IKEA lub wpisać własną cenę. Ikona paragonu otwiera sumę cen.

## Wymagania na zajęcia

| Zajęcia | Co pokazać | Gdzie zajrzeć |
| --- | --- | --- |
| 3/5 | Modele pokoju i mebla, pobieranie ofert, ładowanie, brak połączenia i ponowienie | [Dane](lib/model/room_project.dart), [klient IKEA](lib/commerce/ikea_catalog_client.dart), [ekran ofert](lib/commerce/offer_picker_screen.dart) |
| 5/6 | Lokalny zapis, wspólna lista projektów, opcjonalne konto e-mail i praca offline | [SQLite](lib/storage/project_store.dart), [stan projektów](lib/projects/projects_controller.dart), [Firebase Auth](lib/account/account_session.dart) |
| 7/8 | Obracanie i pochylanie kamery ruchem telefonu | [Żyroskop i akcelerometr](lib/visual/motion_button.dart), [podgląd 3D](lib/visual/room_preview_3d.dart) |

## Zmiany w wersji C

Nowe pokoje mają prostokątny plan. Użytkownik może zmieniać wymiary, przesuwać, obracać i usuwać osiem rodzajów mebli, cofać zmiany oraz przypisywać ceny. Pełny kosztorys zastąpiła suma cen mebli. Wycofano edytor obrysu, przegród, drzwi i okien, aparat, edycję materiałów, import, eksport oraz publikowanie projektów.

Aplikacja nie wczytuje projektów z wcześniejszych wersji. Nowe projekty zapisuje w osobnym pliku bazy.

## Dokumentacja

- [Instrukcja i scenariusz pokazu](docs/user-guide.md)
- [Jak wyjaśnić działanie kodu](docs/architecture.md)
- [Środowisko, Firebase i testy](docs/development.md)
- [Źródła ofert](lib/commerce/PRODUCT_SOURCES.md) i [licencje modeli](assets/models/README.md)

[Film](presentation/Room-Planner-demo-2-min.mp4), [slajdy](presentation/Room-Planner-pokaz-aplikacji.pptx) i [listopadowy raport](docs/acceptance_report.md) dotyczą wcześniejszej wersji.
