import 'package:core/core.dart';
import 'package:test/test.dart';

import '../../support/fake_product_repository.dart';

CartLine line(int n, int quantity, {Product? product}) => CartLine(
  item: CartItem(id: 'i-$n', productId: 'p-$n', quantity: quantity),
  product: product,
);

Product priced(int n, String price, String currency) => Product(
  id: 'p-$n',
  name: 'Product $n',
  description: '',
  price: price,
  currency: currency,
  category: null,
  available: 5,
);

void main() {
  test('a line costs its price times its quantity', () {
    final Money total = line(3, 4, product: productOf(3)).total!;
    expect(total.amount, '12.00');
    expect(total.currency, 'USD');
  });

  test('the total is the sum of the lines', () {
    final Cart cart = Cart(
      lines: <CartLine>[
        line(1, 2, product: productOf(1)),
        line(2, 3, product: productOf(2)),
      ],
    );
    expect(cart.totals.single.amount, '8.00');
    expect(cart.isTotalComplete, isTrue);
    expect(cart.quantityOf('p-2'), 3);
    expect(cart.quantityOf('p-9'), 0);
  });

  test('each currency has its own total', () {
    final Cart cart = Cart(
      lines: <CartLine>[
        line(1, 1, product: priced(1, '1.00', 'USD')),
        line(2, 1, product: priced(2, '2.00', 'EUR')),
        line(3, 1, product: priced(3, '3.00', 'USD')),
      ],
    );
    expect(cart.totals.map((Money m) => '${m.currency} ${m.amount}'), <String>[
      'USD 4.00',
      'EUR 2.00',
    ]);
  });

  test('what has no price is left out, and the total says so', () {
    for (final CartLine unknown in <CartLine>[
      line(2, 1),
      line(2, 1, product: priced(2, '', 'USD')),
    ]) {
      final Cart cart = Cart(
        lines: <CartLine>[
          line(1, 2, product: productOf(1)),
          unknown,
        ],
      );
      expect(cart.totals.single.amount, '2.00');
      expect(cart.isTotalComplete, isFalse);
    }
  });

  test('offers only quantities that can be ordered', () {
    (int?, int?) steps(int quantity, int available) {
      final CartLine l = line(
        1,
        quantity,
        product: productOf(1, available: available),
      );
      return (l.lower, l.higher);
    }

    expect(steps(2, 5), (1, 3));
    expect(steps(1, 5), (null, 2), reason: 'removing has its own button');
    expect(steps(5, 5), (4, null));
    expect(steps(9, 3), (3, null), reason: 'straight to what is left');
    expect(steps(2, 0), (null, null), reason: 'sold out');
    expect((line(1, 2).lower, line(1, 2).higher), (null, null));
  });

  test('knows when there are fewer units than it holds', () {
    CartLine of(int available) =>
        line(1, 2, product: productOf(1, available: available));
    expect(of(1).isShort, isTrue);
    expect(of(2).isShort, isFalse);
  });

  group('what keeps a cart from being ordered', () {
    CheckoutObstacle? obstacle(List<CartLine> lines) =>
        Cart(lines: lines).obstacle;

    test('nothing', () {
      expect(obstacle(<CartLine>[line(1, 5, product: productOf(1))]), isNull);
    });

    test('nothing to order', () {
      expect(obstacle(<CartLine>[]), CheckoutObstacle.empty);
    });

    test('a product that is gone, sold out, short or without a price', () {
      for (final CartLine unavailable in <CartLine>[
        line(2, 1),
        line(2, 1, product: productOf(2, available: 0)),
        line(2, 3, product: productOf(2, available: 2)),
        line(2, 1, product: priced(2, '', 'USD')),
      ]) {
        expect(
          obstacle(<CartLine>[line(1, 1, product: productOf(1)), unavailable]),
          CheckoutObstacle.unavailable,
        );
      }
    });

    test('two currencies', () {
      expect(
        obstacle(<CartLine>[
          line(1, 1, product: priced(1, '1.00', 'USD')),
          line(2, 1, product: priced(2, '2.00', 'EUR')),
        ]),
        CheckoutObstacle.currencies,
      );
    });
  });
}
