import 'dart:convert';

import '../../domain/entities/product.dart';

String encodeImages(List<ProductImage> images) => jsonEncode(<Object>[
  for (final ProductImage i in images)
    <String, String>{'small': i.small, 'large': i.large},
]);

/// Leaves out what cannot be read: a product without a photo is still useful.
List<ProductImage> decodeImages(String text) {
  try {
    return <ProductImage>[
      if (jsonDecode(text) case final List<Object?> images)
        for (final Object? image in images)
          if (image case <String, Object?>{
            'small': final String small,
            'large': final String large,
          })
            ProductImage(small: small, large: large),
    ];
  } on FormatException {
    return const <ProductImage>[];
  }
}
