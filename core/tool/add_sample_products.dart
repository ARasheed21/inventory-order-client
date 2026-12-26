import 'dart:io';

import 'package:dio/dio.dart';

/// Adds sample products to a development backend, which starts without any.
/// Products that are already there, by name, are left alone, but get their
/// photos if they have none. The photos are in `sample_photos/`.
///
///   dart run tool/add_sample_products.dart [API address]
///
/// The address defaults to `http://localhost:8080/api`. Signs in as the demo
/// admin, or as ADMIN_USERNAME with ADMIN_PASSWORD from the environment.
Future<void> main(List<String> arguments) async {
  final Dio dio = Dio(
    BaseOptions(baseUrl: arguments.firstOrNull ?? 'http://localhost:8080/api'),
  );
  try {
    final Map<String, String> env = Platform.environment;
    final Map<String, dynamic> login = (await dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: <String, String>{
        'username': env['ADMIN_USERNAME'] ?? 'admin',
        'password': env['ADMIN_PASSWORD'] ?? 'admin',
      },
    )).data!;
    dio.options.headers['Authorization'] = 'Bearer ${login['accessToken']}';

    final Map<String, Map<String, dynamic>> existing = await _products(dio);
    int added = 0;
    int photos = 0;
    for (final (String category, List<_Sample> samples) in _catalog) {
      for (final (String name, String price, int stock, String about)
          in samples) {
        Map<String, dynamic>? product = existing[name];
        if (product == null) {
          product = (await dio.post<Map<String, dynamic>>(
            '/inventory/products',
            data: <String, Object>{
              'name': name,
              'description': about,
              'price': price,
              'currency': 'USD',
              'quantityInStock': stock,
              'category': category,
            },
          )).data!;
          added++;
        }
        if ((product['images'] as List<dynamic>).isEmpty) {
          photos += await _addPhotos(dio, '${product['id']}', name);
        }
      }
    }
    stdout.writeln(
      'Added $added products and $photos photos to ${dio.options.baseUrl}.',
    );
  } on DioException catch (e) {
    stderr.writeln(
      'Could not add products to ${dio.options.baseUrl}: '
      '${e.response?.statusCode ?? e.message ?? e.error}',
    );
    exitCode = 1;
  } finally {
    dio.close();
  }
}

/// Adds the photos of the product [name], for example `desk_lamp_1.jpg`, and
/// says how many there are.
Future<int> _addPhotos(Dio dio, String id, String name) async {
  final String files = Platform.script
      .resolve('sample_photos/${name.toLowerCase().replaceAll(' ', '_')}')
      .toFilePath();
  int count = 0;
  while (File('${files}_${count + 1}.jpg').existsSync()) {
    count++;
    await dio.post<Object>(
      '/inventory/products/$id/images',
      data: FormData.fromMap(<String, Object>{
        'file': await MultipartFile.fromFile('${files}_$count.jpg'),
      }),
    );
  }
  return count;
}

/// The products that are already there, by name.
Future<Map<String, Map<String, dynamic>>> _products(Dio dio) async {
  final Map<String, Map<String, dynamic>> products =
      <String, Map<String, dynamic>>{};
  for (int page = 0; ; page++) {
    final Map<String, dynamic> body = (await dio.get<Map<String, dynamic>>(
      '/products',
      queryParameters: <String, int>{'page': page, 'size': 100},
    )).data!;
    final List<dynamic> content = body['content'] as List<dynamic>;
    for (final dynamic product in content) {
      final Map<String, dynamic> known = product as Map<String, dynamic>;
      products['${known['name']}'] = known;
    }
    if (content.isEmpty || (page + 1) * 100 >= (body['total'] as int)) {
      return products;
    }
  }
}

/// Name, price, units in stock, description.
typedef _Sample = (String, String, int, String);

const List<(String, List<_Sample>)> _catalog = <(String, List<_Sample>)>[
  (
    'Audio',
    <_Sample>[
      ('Bluetooth Speaker', '59.00', 40, 'Splash-proof, plays for 12 hours.'),
      ('Clock Radio', '24.50', 18, 'Wakes you with music or a buzzer.'),
      ('Headphones', '129.00', 25, 'Over the ear, with noise cancelling.'),
      ('Earbuds', '49.90', 60, 'Small, wireless, with a charging case.'),
      ('Record Player', '189.00', 0, 'Belt drive, for all your vinyl.'),
      ('Soundbar', '149.00', 9, 'Better sound for the television.'),
      ('Microphone', '79.00', 14, 'USB, for calls and recordings.'),
      ('Pocket Radio', '19.90', 3, 'FM and AM, runs on two batteries.'),
      ('Studio Monitors', '249.00', 5, 'A pair of flat, honest speakers.'),
    ],
  ),
  (
    'Furniture',
    <_Sample>[
      ('Office Chair', '199.00', 12, 'Adjustable in height, back and arms.'),
      ('Standing Desk', '449.00', 6, 'Electric, remembers two heights.'),
      ('Bookshelf', '89.00', 10, 'Five shelves in light oak.'),
      ('Coffee Table', '119.00', 0, 'Round, with a shelf for magazines.'),
      ('Bar Stool', '69.00', 16, 'Beech, with a foot rest.'),
      ('Nightstand', '59.00', 11, 'One drawer and an open shelf.'),
      ('Shoe Rack', '34.90', 22, 'Room for twelve pairs.'),
      ('Coat Stand', '44.00', 7, 'Eight hooks and an umbrella ring.'),
      ('Folding Table', '54.00', 15, 'Fits behind the door.'),
    ],
  ),
  (
    'Home',
    <_Sample>[
      ('Bath Towel', '14.90', 80, 'Thick cotton, 70 by 140 cm.'),
      ('Cushion', '17.50', 45, 'Linen cover that can be washed.'),
      ('Doormat', '12.00', 33, 'Coconut fibre with a rubber back.'),
      ('Laundry Basket', '22.00', 19, 'Woven, with a cotton bag inside.'),
      ('Picture Frame', '9.90', 70, 'For photos of 13 by 18 cm.'),
      ('Table Runner', '16.00', 0, 'Woven cotton, 40 by 140 cm.'),
      ('Wall Clock', '27.00', 21, 'Silent, 30 cm across.'),
      ('Wool Blanket', '64.00', 13, 'Warm, from pure new wool.'),
      ('Candle Holder', '11.50', 28, 'Brass, for a single candle.'),
    ],
  ),
  (
    'Kitchen',
    <_Sample>[
      ('Chef Knife', '74.00', 17, 'A 20 cm blade that keeps its edge.'),
      ('Cutting Board', '29.00', 26, 'Oiled walnut with a juice groove.'),
      ('Espresso Maker', '39.00', 24, 'Makes six cups on the stove.'),
      ('Frying Pan', '49.00', 20, 'Cast iron, 28 cm.'),
      ('Kettle', '35.00', 30, 'Boils a litre in three minutes.'),
      ('Kitchen Scale', '18.90', 1, 'Accurate to one gram.'),
      ('Mixing Bowls', '32.00', 0, 'Three steel bowls that nest.'),
      ('Pepper Mill', '26.00', 37, 'Ceramic grinder, five settings.'),
      ('Tea Pot', '28.00', 14, 'Glass, with a steel strainer.'),
    ],
  ),
  (
    'Lighting',
    <_Sample>[
      ('Bedside Lamp', '36.00', 23, 'Dims with a touch.'),
      ('Ceiling Light', '84.00', 8, 'Flat, bright enough for a kitchen.'),
      ('Desk Lamp', '45.00', 25, 'Compact, with a flexible arm.'),
      ('Floor Lamp', '99.00', 10, 'Reads over your shoulder.'),
      ('Fairy Lights', '15.00', 55, 'Ten metres of warm white.'),
      ('LED Bulb', '6.50', 200, 'Warm white, fits E27 sockets.'),
      ('Night Light', '9.00', 0, 'Turns itself on in the dark.'),
      ('Reading Light', '21.00', 31, 'Clips on to a book or shelf.'),
      ('Torch', '25.00', 42, 'Aluminium, shines 150 metres.'),
    ],
  ),
];
