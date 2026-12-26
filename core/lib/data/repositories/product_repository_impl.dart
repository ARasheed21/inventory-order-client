import 'dart:async';

import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/product.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/resource_key.dart';
import '../cache/read_cache.dart';
import '../cache/saved_data.dart';
import '../network/failure_mapper.dart';
import '../network/generated/src/api/inventory_api.dart';
import '../network/generated/src/model/product_image_response.dart';
import '../network/generated/src/model/product_list_response.dart';
import '../network/generated/src/model/product_response.dart';
import '../network/generated/src/serializers.dart';

/// Data-layer implementation backed by the generated contract client. Every
/// product it loads is kept in the [ReadCache] and in [SavedData] until the
/// login ends.
final class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required Dio dio,
    required ReadCache cache,
    required SavedData saved,
  }) : _api = InventoryApi(dio, standardSerializers),
       _baseUrl = dio.options.baseUrl.replaceFirst(RegExp(r'/+$'), ''),
       _cache = cache,
       _saved = saved;

  final InventoryApi _api;

  /// Where the addresses of photos continue.
  final String _baseUrl;
  final ReadCache _cache;
  final SavedData _saved;

  @override
  Future<Either<Failure, ProductPage>> list(
    ProductFilter filter, {
    int page = 0,
  }) async {
    try {
      final ProductListResponse? body = (await _api.listProducts(
        search: filter.search.isEmpty ? null : filter.search,
        category: filter.category,
        page: page,
        size: ProductRepository.pageSize,
      )).data;
      final List<Product> products = <Product>[
        for (final ProductResponse p in body?.content ?? <ProductResponse>[])
          if (_toDomain(p) case final Product product) product,
      ];
      _remember(products);
      return Right(
        ProductPage(
          products: products,
          hasMore:
              products.isNotEmpty &&
              (page + 1) * ProductRepository.pageSize < (body?.total ?? 0),
        ),
      );
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

  @override
  Future<Either<Failure, Product>> fetch(String id) async {
    try {
      final ProductResponse? body = (await _api.getProduct(id: id)).data;
      final Product? product = body == null ? null : _toDomain(body);
      if (product == null) return const Left(ServerFailure());
      _remember(<Product>[product]);
      return Right(product);
    } on DioException catch (e, s) {
      final Failure failure = mapDioError(e, stackTrace: s);
      if (failure is NotFoundFailure) {
        _cache.invalidate(_key(id));
        unawaited(_saved.forgetProduct(id));
      }
      return Left(failure);
    }
  }

  @override
  Future<List<Product>> saved(ProductFilter filter) async {
    final List<Product> all = <Product>[
      for (final Product p in await _saved.products()) known(p.id) ?? p,
    ];
    all.forEach(_cacheOne);
    return all.where(filter.matches).toList();
  }

  @override
  Future<List<String>> savedCategories() async {
    // Like the server, once each, however they are written.
    final Map<String, String> found = <String, String>{};
    for (final Product p in await _saved.products()) {
      final String category = p.category ?? '';
      if (category.trim().isEmpty) continue;
      found.putIfAbsent(category.toLowerCase(), () => category);
    }
    return <String>[
      for (final String key in found.keys.toList()..sort()) found[key]!,
    ];
  }

  @override
  Product? known(String id) => _cache.get<Product>(_key(id));

  @override
  Future<Either<Failure, List<String>>> categories() async {
    try {
      final BuiltList<String>? body = (await _api.listCategories()).data;
      return Right(body?.toList() ?? const <String>[]);
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

  void _remember(List<Product> products) {
    products.forEach(_cacheOne);
    // The answer does not wait for the phone.
    unawaited(_saved.saveProducts(products));
  }

  void _cacheOne(Product product) =>
      _cache.put<Product>(_key(product.id), product);

  static ResourceKey _key(String id) => ResourceKey('product', id);

  /// `null` for a product without an id, which could not be opened.
  Product? _toDomain(ProductResponse p) {
    final String id = p.id ?? '';
    if (id.isEmpty) return null;
    return Product(
      id: id,
      name: p.name ?? '',
      description: p.description ?? '',
      price: p.price ?? '',
      currency: p.currency ?? '',
      category: p.category,
      available: p.quantityAvailable ?? 0,
      images: <ProductImage>[
        for (final ProductImageResponse i
            in p.images ?? <ProductImageResponse>[])
          if ((_complete(i.smallUrl), _complete(i.largeUrl)) case (
            final String small,
            final String large,
          ))
            ProductImage(small: small, large: large),
      ],
    );
  }

  /// The contract knows two kinds of address: one that continues the API
  /// address, and a complete https address. `null` for anything else.
  String? _complete(String? address) {
    if (address == null) return null;
    if (address.startsWith('/') && !address.startsWith('//')) {
      return '$_baseUrl$address';
    }
    final Uri? uri = Uri.tryParse(address);
    return uri != null && uri.isScheme('https') && uri.host.isNotEmpty
        ? address
        : null;
  }
}
