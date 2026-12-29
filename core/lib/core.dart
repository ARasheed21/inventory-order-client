/// Public API of the `core` package.
///
/// This is the ONLY import surface allowed for the `app` and `web` clients
/// (Constitution II, FR-003). Internal modules must never be imported
/// directly; violations fail the quality gate.
library;

// Application primitives.
export 'application/async_state.dart';
export 'application/injection.dart';
export 'application/providers/analytics_provider.dart';
export 'application/providers/auth_provider.dart';
export 'application/providers/cart_provider.dart';
export 'application/providers/catalog_provider.dart';
export 'application/providers/device_provider.dart';
export 'application/providers/order_list_provider.dart';
export 'application/providers/order_provider.dart';
export 'application/providers/order_sources.dart';
export 'application/providers/order_timeline_provider.dart';
export 'application/providers/product_provider.dart';
export 'application/providers/profile_provider.dart';
export 'application/shop_event.dart';

// Constants.
export 'constants/strings.dart';

// Data ports.
export 'data/cache/read_cache.dart';
export 'data/cache/saved_data.dart';
export 'data/network/api_http_client.dart';
export 'data/network/auth_interceptor.dart';
export 'data/network/failure_mapper.dart';
export 'data/realtime/hint.dart';
export 'data/realtime/realtime_channel.dart';

// Design tokens.
export 'design/tokens.dart';

// Domain.
export 'domain/entities/account.dart';
export 'domain/entities/address.dart';
export 'domain/entities/cart.dart';
export 'domain/entities/money.dart';
export 'domain/entities/order.dart';
export 'domain/entities/order_message.dart';
export 'domain/entities/payment_session.dart';
export 'domain/entities/product.dart';
export 'domain/entities/profile.dart';
export 'domain/entities/session.dart';
export 'domain/failures.dart';
export 'domain/value_objects/email.dart';
export 'domain/value_objects/password.dart';
export 'domain/value_objects/username.dart';
export 'domain/repositories/auth_repository.dart';
export 'domain/repositories/cart_repository.dart';
export 'domain/repositories/device_repository.dart';
export 'domain/repositories/order_feed.dart';
export 'domain/repositories/order_repository.dart';
export 'domain/repositories/payment_sheet.dart';
export 'domain/repositories/product_repository.dart';
export 'domain/resource_key.dart';

// Infrastructure facades. Crash reports come from a package of its own.
export 'package:app_telemetry/app_telemetry.dart';
export 'infrastructure/config/env_config.dart';
export 'infrastructure/database/saved_database.dart';
export 'infrastructure/observability/auth_logging.dart';
export 'infrastructure/security/credential_storage.dart';
export 'infrastructure/security/secure_storage_mobile.dart';
export 'infrastructure/security/secure_storage_web.dart';
