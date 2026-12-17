// Oferta sklepu i lista cen działająca bez internetu.

// Jeden produkt ze sklepu.
class ProductOffer {
  const ProductOffer({
    required this.kind,
    required this.name,
    required this.url,
    required this.priceGrosze,
  });
  // Rodzaj mebla, nazwa i link.
  final String kind, name, url;
  // Cena w groszach.
  final int priceGrosze;
}

// Zapasowe ceny z 09.11.2026. Używane, gdy nie ma internetu.
const productOffers = <ProductOffer>[
  ProductOffer(
    kind: 'bed',
    name: 'KLEPPSTAD rama łóżka 140 × 200',
    url: 'https://www.ikea.com/pl/pl/p/kleppstad-rama-lozka-bialy-vissle-bezowy-00492677/',
    priceGrosze: 59900,
  ),
  ProductOffer(
    kind: 'desk',
    name: 'LAGKAPTEN / ADILS biurko',
    url: 'https://www.ikea.com/pl/pl/p/lagkapten-adils-biurko-czarnybraz-bialy-s09417018/',
    priceGrosze: 13900,
  ),
  ProductOffer(
    kind: 'wardrobe',
    name: 'KLEPPSTAD szafa 3-drzwiowa',
    url: 'https://www.ikea.com/pl/pl/p/kleppstad-szafa-3-drzwi-bialy-00441758/',
    priceGrosze: 49900,
  ),
  ProductOffer(
    kind: 'chair',
    name: 'TEODORES krzesło',
    url: 'https://www.ikea.com/pl/pl/p/teodores-krzeslo-czarny-20530621/',
    priceGrosze: 14900,
  ),
  ProductOffer(
    kind: 'sofa',
    name: 'KLIPPAN sofa 2-osobowa',
    url: 'https://www.ikea.com/pl/pl/p/klippan-sofa-2-osobowa-vissle-szary-s79010614/',
    priceGrosze: 89900,
  ),
  ProductOffer(
    kind: 'table',
    name: 'LISABO stół',
    url: 'https://www.ikea.com/pl/pl/p/lisabo-stol-okleina-jesionowa-70294339/',
    priceGrosze: 59900,
  ),
  ProductOffer(
    kind: 'lamp',
    name: 'TÅGARP lampa podłogowa',
    url: 'https://www.ikea.com/pl/pl/p/tagarp-lampa-podlogowa-czarny-bialy-20404095/',
    priceGrosze: 5999,
  ),
  ProductOffer(
    kind: 'shelf',
    name: 'BILLY regał',
    url: 'https://www.ikea.com/pl/pl/p/billy-regal-bialy-00263850/',
    priceGrosze: 27900,
  ),
];
