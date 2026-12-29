import 'package:core/core.dart';

/// Data for tests of what is saved on the phone.
Product lamp({
  String id = 'p-1',
  String name = 'Desk Lamp',
  String? category = 'Lighting',
  int available = 5,
  List<ProductImage> images = const <ProductImage>[],
}) => Product(
  id: id,
  name: name,
  description: 'With "quotes", 100% wool_',
  price: '45.00',
  currency: 'USD',
  category: category,
  available: available,
  images: images,
);

ProductImage photo(String id) => ProductImage(
  small: 'http://test/api/images/$id/small',
  large: 'http://test/api/images/$id/large',
);

Order orderPlaced(
  DateTime? at, {
  String id = 'o-1',
  OrderStatus status = OrderStatus.paid,
  int secondsToPay = 0,
}) => Order(
  id: id,
  status: status,
  lines: <OrderLine>[
    OrderLine(
      productId: 'p-1',
      name: 'Desk Lamp',
      quantity: 2,
      unitPrice: Money.tryParse('45.00', 'USD'),
    ),
  ],
  total: Money.tryParse('90.00', 'USD'),
  address: const Address(
    recipientName: 'Mona Ali',
    phone: '01001234567',
    street: 'Tahrir 1',
    city: 'Cairo',
    postalCode: '11511',
    country: 'EG',
  ),
  secondsToPay: secondsToPay,
  placedAt: at,
);
