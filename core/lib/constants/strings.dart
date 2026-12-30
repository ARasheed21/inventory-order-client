/// Centralized user-visible strings (FR-015).
///
/// Grouped per feature. No inline string literals are allowed in widgets.
/// The structure is intentionally key-based so future `.arb` extraction is
/// mechanical when i18n arrives (English-only for now, per PRD).
library;

import '../domain/entities/cart.dart';
import '../domain/entities/order.dart';
import '../domain/entities/session.dart';

final class CommonStrings {
  const CommonStrings();

  String get appName => 'Inventory Manager';

  String get retry => 'Retry';

  String get cancel => 'Cancel';

  String get signOut => 'Sign out';

  String get loading => 'Loading…';

  String get staleData => 'Showing saved information — may be out of date.';
}

final class AuthStrings {
  const AuthStrings();

  String get loginTitle => 'Sign in';

  String get registerTitle => 'Create account';

  String get usernameLabel => 'Username';

  String get usernameHint =>
      '3–30 characters, letters, digits, dot, underscore or hyphen';

  String get usernameValidation =>
      'Username must be 3–30 characters, letters, digits, dot, underscore or hyphen only';

  String get emailLabel => 'Email';

  String get emailInvalid => 'Please enter a valid email address';

  String get passwordLabel => 'Password';

  String get passwordHint => 'At least 8 characters with a letter and a digit';

  String get passwordValidation =>
      'Password must be 8–128 characters and contain a letter and a digit';

  String get signInAction => 'Sign in';

  String get registerAction => 'Register';

  String get goToRegister => 'New here? Create an account';

  String get goToLogin => 'Already have an account? Sign in';

  String get alreadyRegistered => 'Username or email already registered.';

  String get invalidCredentials => 'Invalid username or password.';

  String rateLimited(int seconds) =>
      'Too many attempts. Try again in $seconds '
      '${seconds == 1 ? 'second' : 'seconds'}.';

  String get sessionExpired =>
      'Your session has expired. Please sign in again.';

  String get permissionDenied => "You don't have permission to do that.";

  String get requiredField => 'This field is required';

  String get registerSuccess => 'Account created — welcome!';

  String get emailHint => 'alice@example.com';
}

final class HomeStrings {
  const HomeStrings();

  String get title => 'Home';

  String get placeholderBody =>
      'Foundation ready. Feature screens arrive with the next epics.';
}

final class ShellStrings {
  const ShellStrings();

  String get shop => 'Shop';

  String get cart => 'Cart';

  String get orders => 'Orders';

  String get account => 'Account';
}

final class ShopStrings {
  const ShopStrings();

  String get searchHint => 'Search products';

  String get clearSearch => 'Clear search';

  String get allCategories => 'All';

  String get categoriesFailed => 'The categories could not be loaded.';

  String get noProducts => 'There are no products yet.';

  String get nothingFound => 'No products match your search.';

  String get productTitle => 'Product';

  String get category => 'Category';

  /// What a screen reader says about a photo.
  String photo(int number, int count, String product) =>
      count == 1 ? 'Photo of $product' : 'Photo $number of $count of $product';

  /// Which photo of how many is on screen.
  String photoCount(int number, int count) => '$number / $count';

  String get openPhoto => 'Open full screen';

  String get outOfStock => 'Out of stock';

  String available(int units) => '$units available';

  String price(String amount, String currency) => '$currency $amount';
}

final class CartStrings {
  const CartStrings();

  String get empty => 'Your cart is empty.';

  String get goToShop => 'Go to the shop';

  String get add => 'Add to cart';

  String added(String product) => '$product is in your cart.';

  String get view => 'View cart';

  String inCart(int units) => '$units in your cart';

  String get allInCart => 'All available units are in your cart.';

  String limit(int available) => available == 1
      ? 'Only 1 unit is available.'
      : 'Only $available units are available.';

  String each(String price) => '$price each';

  String get gone => 'No longer available';

  String fewer(String product) => 'Fewer of $product';

  String more(String product) => 'More of $product';

  String quantity(int units) => 'Quantity: $units';

  String remove(String product) => 'Remove $product';

  String get total => 'Total';

  String get totalIncomplete =>
      'Products that are no longer available are not in the total.';
}

final class CheckoutStrings {
  const CheckoutStrings();

  String get title => 'Check out';

  String get action => 'Check out';

  String get unavailable =>
      'Remove what is not available, or take fewer, to check out.';

  String get currencies =>
      'Products in different currencies cannot be ordered together.';

  String reason(CheckoutObstacle obstacle) => switch (obstacle) {
    CheckoutObstacle.empty => AppStrings.cart.empty,
    CheckoutObstacle.unavailable => unavailable,
    CheckoutObstacle.currencies => currencies,
  };

  String get addressTitle => 'Where should we deliver it?';

  String get recipientName => 'Full name';

  String get phone => 'Phone number';

  String get phoneHint => 'Such as 0100 123 4567';

  String get phoneInvalid => 'Please enter a phone number of 8 to 15 digits.';

  String get nameTooLong => 'Please use at most 100 characters.';

  String get street => 'Street and house number';

  String get city => 'City';

  String get state => 'State or province (optional)';

  String get postalCode => 'Postal code (optional)';

  String get country => 'Country code';

  String get countryHint => 'Two letters, such as EG';

  String get required => 'Please fill this in.';

  String get tooLong => 'Please use at most 255 characters.';

  String get countryInvalid => 'Please enter a two-letter code, such as EG.';

  String get timeToPay => 'You then have 15 minutes to pay.';

  String get placeOrder => 'Place order';

  /// Payments are off for everyone, so nobody can order or pay.
  String get paused => 'Payment is paused right now. Please try again later.';

  String get cartChanged =>
      'Your cart has changed. Please look at it again before you order.';

  /// The cart may be empty because an order was made whose reply was lost.
  String get cartEmptied =>
      'Your cart is empty now. If you have ordered already, you find your '
      'order under Orders.';

  String get backToCart => 'Back to the cart';
}

final class OrderStrings {
  const OrderStrings();

  String get title => 'Order';

  String get number => 'Order number';

  String get copyNumber => 'Copy the order number';

  String get numberCopied => 'The order number was copied.';

  String status(OrderStatus status) => switch (status) {
    OrderStatus.pending => 'Waiting for payment',
    OrderStatus.paid => 'Paid',
    OrderStatus.shipped => 'Shipped',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
    OrderStatus.unknown => 'In progress',
  };

  String get reserved => 'We keep your products for you until you pay.';

  String get timeLeft => 'Time left to pay';

  /// Such as `14:05`.
  String clock(int seconds) =>
      '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';

  /// Whole minutes only, so that a screen reader does not speak every second.
  String spokenTimeLeft(int seconds) => switch (seconds ~/ 60) {
    0 => 'Less than a minute left to pay',
    1 => '1 minute left to pay',
    final int minutes => '$minutes minutes left to pay',
  };

  String get checkingTime => 'Checking the time left…';

  String pay(String? price) => price == null ? 'Pay' : 'Pay $price';

  String get unpaid => 'An order is waiting for your payment.';

  String get openUnpaid => 'Open the order';

  String get cancel => 'Cancel order';

  String get cancelQuestion => 'Cancel this order?';

  String get cancelExplanation =>
      'The products go back to the shop. Your cart stays empty.';

  String get keep => 'Keep it';

  String get thanks => 'Thank you! Your order is paid.';

  String get cancelled => 'This order was cancelled. Nothing was paid.';

  String get timeIsOver =>
      'The 15 minutes to pay are over, so this order cannot be paid any more '
      'and its products go back to the shop. Nothing was paid. You can '
      'order them again.';

  String get paymentFailed =>
      'The payment did not go through, and nothing was paid. '
      'Please try again.';

  String get paymentRefused =>
      'This order cannot be paid in the app. Nothing was paid. You can cancel '
      'it.';

  String get paymentUnknown =>
      'We could not find out whether the payment went through. Check your '
      'connection and try again. If you were charged twice, we refund it.';

  /// Like [paymentUnknown] when it is too late to try again.
  String get paymentUnknownLate =>
      'The time to pay is over, and we could not find out whether your '
      'payment went through. Check your connection and pull down to look '
      'again.';

  /// While the server has not confirmed yet what the checkout screen said.
  String get confirming => 'Confirming your payment…';

  /// After the customer closed the checkout screen, with or without paying.
  String get checking => 'Checking your payment…';

  String get paymentUnconfirmed =>
      'Your payment is still being confirmed. This page updates by itself, '
      'so please do not pay again.';

  String get paymentPending =>
      'Your payment is not finished yet. This page updates by itself when it '
      'is. You can pay again if you did not finish it. If you were charged '
      'twice, we refund it.';

  /// The order ended before the payment was confirmed.
  String get paymentTooLate =>
      'This order was cancelled before your payment was confirmed. If you '
      'were charged, we refund it.';

  String get cancelFailed =>
      'The order could not be cancelled. Please try again.';

  String get cancelUnknown =>
      'We could not find out whether the order was cancelled. Check your '
      'connection and try again.';

  String get cancelTooLate =>
      'The order was paid already, so it can no longer be cancelled.';

  String get items => 'Products';

  String line(int quantity, String product) => '$quantity × $product';

  String get deliverTo => 'Deliver to';

  String get none => 'You have not ordered anything yet.';

  /// Instead of the status of an order that can no longer be paid.
  String get notPaid => 'Not paid in time';

  String moment(String date, String time) => '$date, $time';

  String get timeline => 'Timeline';

  /// Such as `Shipped`, for what happened to an order.
  String step(OrderStatus status) =>
      status == OrderStatus.pending ? 'Ordered' : this.status(status);
}

final class PushStrings {
  const PushStrings();

  String get offer => 'Get a message when this order moves on.';

  String get turnOn => 'Turn on';

  String get blocked =>
      'To get a message when this order moves on, turn on notifications for '
      'this app in the settings of your phone.';

  /// For a message without a title.
  String get news => 'There is news about an order.';

  String get view => 'View';
}

final class UpdateStrings {
  const UpdateStrings();

  String get title => 'Please update the app';

  String get body =>
      'This version is too old to go on. Install the newest one. Your cart '
      'and your orders are still there.';
}

final class AccountStrings {
  const AccountStrings();

  String get accountId => 'Account ID';

  String get role => 'Role';

  String roleName(Role role) => switch (role) {
    Role.customer => 'Customer',
    Role.warehouse => 'Warehouse',
    Role.admin => 'Administrator',
  };

  String get staffTitle => 'This app is for customers';

  String staffBody(String username) =>
      'You are signed in as $username, which is a staff account. '
      'Sign out and use a customer account to shop.';
}

abstract final class AppStrings {
  static const ShellStrings shell = ShellStrings();
  static const ShopStrings shop = ShopStrings();
  static const CartStrings cart = CartStrings();
  static const CheckoutStrings checkout = CheckoutStrings();
  static const OrderStrings orders = OrderStrings();
  static const PushStrings push = PushStrings();
  static const UpdateStrings update = UpdateStrings();
  static const AccountStrings account = AccountStrings();
  static const CommonStrings common = CommonStrings();
  static const AuthStrings auth = AuthStrings();
  static const HomeStrings home = HomeStrings();
}
