# Katalog ofert

[IkeaCatalogClient](ikea_catalog_client.dart) wysyła zapytanie do [Search API](https://ingmar.dels.ink/ikea-openapi/search/) według kategorii mebla. Źródłem opisu API jest nieoficjalna dokumentacja [idelsink/ikea-openapi](https://github.com/idelsink/ikea-openapi) na licencji MIT. Cena w PLN pochodzi z pola `salesPrice.numeral`. Aplikacja zapisuje wybraną kwotę w groszach. Wyszukiwanie po nazwie działa na pobranej liście.

Gdy pobranie się nie uda, aplikacja udostępnia poniższe ceny przykładowe z 9 listopada 2026 r. Przed zakupem sprawdź w sklepie wymiary, aktualną cenę i dostępność. Modele GLB mają stałe wymiary z katalogu aplikacji. Wybór oferty zmienia tylko opis i cenę.

| Rodzaj | Produkt | Wymiary S × G × W (m) | Referencyjnie PLN | Źródło |
|---|---|---|---|---|
| Łóżko | KLEPPSTAD 004.926.77 | 1,46 × 2,07 × 0,86 | 599,00 | https://www.ikea.com/pl/pl/p/kleppstad-rama-lozka-bialy-vissle-bezowy-00492677/ |
| Biurko | LAGKAPTEN / ADILS 094.170.18 | 1,20 × 0,60 × 0,73 | 139,00 | https://www.ikea.com/pl/pl/p/lagkapten-adils-biurko-czarnybraz-bialy-s09417018/ |
| Szafa | KLEPPSTAD 004.417.58 | 1,17 × 0,55 × 1,76 | 499,00 | https://www.ikea.com/pl/pl/p/kleppstad-szafa-3-drzwi-bialy-00441758/ |
| Krzesło | TEODORES 205.306.21 | 0,46 × 0,54 × 0,80 | 149,00 | https://www.ikea.com/pl/pl/p/teodores-krzeslo-czarny-20530621/ |
| Sofa | KLIPPAN 790.106.14 | 1,80 × 0,88 × 0,66 | 899,00 | https://www.ikea.com/pl/pl/p/klippan-sofa-2-osobowa-vissle-szary-s79010614/ |
| Stół | LISABO 702.943.39 | 1,40 × 0,78 × 0,74 | 599,00 | https://www.ikea.com/pl/pl/p/lisabo-stol-okleina-jesionowa-70294339/ |
| Lampa | TÅGARP 204.040.95 | 0,24 × 0,24 × 1,80 | 59,99 | https://www.ikea.com/pl/pl/p/tagarp-lampa-podlogowa-czarny-bialy-20404095/ |
| Regał | BILLY 002.638.50 | 0,80 × 0,28 × 2,02 | 279,00 | https://www.ikea.com/pl/pl/p/billy-regal-bialy-00263850/ |

Wymiary łóżka to rama, nie sam materac. Podana cena łóżka nie obejmuje materaca i pościeli. Lampa ma obrys maksymalnej średnicy klosza i cenę bez żarówki.
