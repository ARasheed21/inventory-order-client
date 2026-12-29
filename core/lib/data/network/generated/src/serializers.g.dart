// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers =
    (Serializers().toBuilder()
          ..add(ApiError.serializer)
          ..add(AuditEntryResponse.serializer)
          ..add(AuditHistoryPage.serializer)
          ..add(AuthResponse.serializer)
          ..add(CartItemRequest.serializer)
          ..add(CartResponse.serializer)
          ..add(CheckoutRequest.serializer)
          ..add(CreateOrderItemRequest.serializer)
          ..add(CreateOrderRequest.serializer)
          ..add(CreateProductRequest.serializer)
          ..add(InventoryResponse.serializer)
          ..add(LoginRequest.serializer)
          ..add(OrderItemResponse.serializer)
          ..add(OrderListResponse.serializer)
          ..add(OrderResponse.serializer)
          ..add(OrderTimelineEntry.serializer)
          ..add(PaymentSessionResponse.serializer)
          ..add(PaymentSessionResponseProviderEnum.serializer)
          ..add(ProductImageResponse.serializer)
          ..add(ProductListResponse.serializer)
          ..add(ProductResponse.serializer)
          ..add(RefreshRequest.serializer)
          ..add(RegisterDeviceRequest.serializer)
          ..add(RegisterRequest.serializer)
          ..add(RegisterResponse.serializer)
          ..add(ReorderProductImagesRequest.serializer)
          ..add(ReservedInventoryItem.serializer)
          ..add(ShippingAddress.serializer)
          ..add(UpdateCartItemRequest.serializer)
          ..add(UpdateProductRequest.serializer)
          ..add(UserProfileResponse.serializer)
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(AuditEntryResponse),
            ]),
            () => ListBuilder<AuditEntryResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(CreateOrderItemRequest),
            ]),
            () => ListBuilder<CreateOrderItemRequest>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(OrderItemResponse),
            ]),
            () => ListBuilder<OrderItemResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(OrderResponse)]),
            () => ListBuilder<OrderResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [
              const FullType(ProductImageResponse),
            ]),
            () => ListBuilder<ProductImageResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(ProductResponse)]),
            () => ListBuilder<ProductResponse>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(String)]),
            () => ListBuilder<String>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(String)]),
            () => ListBuilder<String>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType.nullable(JsonObject),
            ]),
            () => MapBuilder<String, JsonObject?>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltMap, const [
              const FullType(String),
              const FullType.nullable(JsonObject),
            ]),
            () => MapBuilder<String, JsonObject?>(),
          ))
        .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
