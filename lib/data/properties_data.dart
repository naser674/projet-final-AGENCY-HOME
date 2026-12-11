class PropertiesData {
  static const List<String> cities = [
    'Paris',
    'Marseille',
    'Lyon',
    'Bordeaux',
    'Nice',
    'Toulouse',
    'Lille',
    'Nantes',
    'Montpellier',
    'Strasbourg',
  ];

  static const List<String> categories = [
    'Maison',
    'Appartement',
    'Villa',
    'Studio',
    'Duplex',
    'Penthouse',
  ];

  static const Map<String, int> cityPrices = {
    'Paris': 650000,
    'Marseille': 280000,
    'Lyon': 420000,
    'Bordeaux': 380000,
    'Nice': 480000,
    'Toulouse': 290000,
    'Lille': 260000,
    'Nantes': 310000,
    'Montpellier': 300000,
    'Strasbourg': 320000,
  };

  static const Map<String, List<String>> neighborhoods = {
    'Paris': ['Montmartre', 'Le Marais', 'Passy', 'Bastille', 'Montparnasse'],
    'Marseille': [
      'Vieux-Port',
      'Prado',
      'La Joliette',
      'Endoume',
      'Les Goudes',
    ],
    'Lyon': [
      'Bellecour',
      'Croix-Rousse',
      'Confluence',
      'Part-Dieu',
      'Monplaisir',
    ],
    'Bordeaux': ['Caudéran', 'Chartrons', 'Bastide', 'Saint-Michel', 'Centre'],
    'Nice': ['Cimiez', 'Vieux-Nice', 'Le Port', 'Fabron', 'Libération'],
    'Toulouse': ['Capitole', 'Carmes', 'Saint-Cyprien', 'Compans', 'Minimes'],
    'Lille': ['Vieux-Lille', 'Vauban', 'Wazemmes', 'Centre', 'Fives'],
    'Nantes': ['Centre', 'Île de Nantes', 'Doulon', 'Chantenay', 'Erdre'],
    'Montpellier': [
      'Antigone',
      'Écusson',
      'Port Marianne',
      'Beaux-Arts',
      'Aiguelongue',
    ],
    'Strasbourg': ['Orangerie', 'Krutenau', 'Neudorf', 'Robertsau', 'Centre'],
  };

  static String formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ' ',
    );
  }

  static String getImageForCategory(String category, int index) {
    switch (category) {
      case 'Maison':
        return index.isEven
            ? 'assets/images/villa.jpg'
            : 'assets/images/appartement.jpg';

      case 'Villa':
        return 'assets/images/villa.jpg';

      case 'Appartement':
        return 'assets/images/appartement.jpg';

      case 'Studio':
        return 'assets/images/appartement.jpg';

      case 'Duplex':
        return index.isEven
            ? 'assets/images/appartement.jpg'
            : 'assets/images/villa.jpg';

      case 'Penthouse':
        return 'assets/images/appartement.jpg';

      default:
        return 'assets/images/appartement.jpg';
    }
  }

  static final List<Map<String, String>> properties = generateProperties();

  static List<Map<String, String>> generateProperties() {
    final List<Map<String, String>> result = [];

    int id = 1;

    for (final city in cities) {
      for (int i = 0; i < 10; i++) {
        final buying = i < 5;

        final category =
            categories[(i + cities.indexOf(city)) % categories.length];

        final neighborhood = neighborhoods[city]![i % 5];

        int surface;
        int bedrooms;

        switch (category) {
          case 'Studio':
            surface = 25 + i * 2;
            bedrooms = 0;
            break;

          case 'Appartement':
            surface = 55 + i * 5;
            bedrooms = 2;
            break;

          case 'Maison':
            surface = 100 + i * 8;
            bedrooms = 3;
            break;

          case 'Villa':
            surface = 160 + i * 12;
            bedrooms = 4;
            break;

          case 'Duplex':
            surface = 95 + i * 6;
            bedrooms = 3;
            break;

          default:
            surface = 140 + i * 10;
            bedrooms = 4;
        }

        final rooms = category == 'Studio' ? 1 : bedrooms + 2;
        final bathrooms = bedrooms >= 3 ? 2 : 1;

        final basePrice = cityPrices[city]!;
        final salePrice = (basePrice * surface / 100).round();
        final rentPrice = (salePrice * 0.0035).round();
        final price = buying ? salePrice : rentPrice;

        result.add({
          'id': 'AH-${id.toString().padLeft(3, '0')}',
          'name': '$category - $neighborhood',
          'city': '$city - $neighborhood',
          'ville': city,
          'neighborhood': neighborhood,
          'category': category,
          'price': buying
              ? '${formatPrice(price)} €'
              : '${formatPrice(price)} € / mois',
          'priceValue': price.toString(),
          'image': 'assets/images/agency_${id.toString().padLeft(3, '0')}.jpg',
          'surface': '$surface m²',
          'rooms': '$rooms pièces',
          'bedrooms': '$bedrooms chambres',
          'bathrooms': '$bathrooms',
          'type': buying ? 'vente' : 'location',
          'description':
              'Photo illustrative : ne represente pas necessairement le bien annonce. ' 'Découvrez ce bien situé à $city, dans le quartier $neighborhood. '
              'Cette propriété offre $surface m², $rooms pièces, '
              '$bedrooms chambres et $bathrooms salle(s) de bain. '
              'Une belle opportunité pour votre prochain projet immobilier.',
          'reference': 'AH-${id.toString().padLeft(3, '0')}',
          'status': 'Disponible',
          'address': '$neighborhood, $city',
        });

        id++;
      }
    }

    return result;
  }
}
