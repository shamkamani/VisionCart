import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:visioncart/providers/core/dio_provider.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../data/datasources/remote/order_api.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../providers/repositories/order_repository_provider.dart';
import '../../../providers/app_providers.dart';
import '../../cart/providers/cart_provider.dart';

class CheckoutState {
  final bool loading;
  final OrderModel? order;
  final String? error;
  final String paymentType; // 'COD' | 'Stripe'
  final String firstName, lastName, email, phone, address, city, province;

  const CheckoutState({
    this.loading     = false,
    this.order,
    this.error,
    this.paymentType = 'COD',
    this.firstName   = '',
    this.lastName    = '',
    this.email       = '',
    this.phone       = '',
    this.address     = '',
    this.city        = '',
    this.province    = '',
  });

  CheckoutState copyWith({
    bool? loading, OrderModel? order, String? error,
    String? paymentType, String? firstName, String? lastName,
    String? email, String? phone, String? address,
    String? city, String? province,
  }) =>
      CheckoutState(
        loading:     loading     ?? this.loading,
        order:       order       ?? this.order,
        error:       error,
        paymentType: paymentType ?? this.paymentType,
        firstName:   firstName   ?? this.firstName,
        lastName:    lastName    ?? this.lastName,
        email:       email       ?? this.email,
        phone:       phone       ?? this.phone,
        address:     address     ?? this.address,
        city:        city        ?? this.city,
        province:    province    ?? this.province,
      );
}

class CheckoutNotifier extends StateNotifier<CheckoutState> {
  final OrderRepository _repo;
  final Ref _ref;
  final DioClient _dio;

  CheckoutNotifier(this._repo, this._ref, this._dio)
      : super(const CheckoutState());

  void setPaymentType(String t) => state = state.copyWith(paymentType: t);

  void updateAddress({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String address,
    required String city,
    required String state,
  }) =>
      this.state = this.state.copyWith(
        firstName: firstName,
        lastName:  lastName,
        email:     email,
        phone:     phone,
        address:   address,
        city:      city,
        province:  state,
      );

  String _clean(Object e) =>
      e.toString().replaceFirst('Exception: ', '');

  static const _webCardMsg =
      'Card payment is available on the mobile app only. '
      'Please choose Cash on Delivery on web.';

  /// Creates the PaymentIntent (server computes the PKR total from items),
  /// shows the Stripe sheet. Returns the paymentIntentId, or null if the
  /// payment was cancelled / failed (state.error is set on failure).
  Future<String?> _payWithStripe(
      int uid, List<Map<String, dynamic>> products) async {
    // Stripe payment sheet does not exist on web.
    if (kIsWeb) {
      state = state.copyWith(loading: false, error: _webCardMsg);
      return null;
    }

    try {
      final res = await _dio.post(
        ApiEndpoints.createPaymentIntent,
        data: {'userId': uid, 'items': products},
      );
      if ((res.statusCode ?? 200) >= 400) {
        state = state.copyWith(
            loading: false, error: extractApiMessage(res.data));
        return null;
      }

      final clientSecret = res.data['clientSecret'] as String?;
      final intentId = res.data['paymentIntentId'] as String?;
      if (clientSecret == null || intentId == null) {
        state = state.copyWith(
            loading: false, error: 'Payment setup failed. Please try again.');
        return null;
      }

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'VisionCart',
          returnURL: 'visioncart://stripe-redirect',
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return intentId; // paid
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) {
        state = state.copyWith(loading: false); // user closed the sheet
      } else {
        state = state.copyWith(
          loading: false,
          error: e.error.localizedMessage ?? 'Payment failed.',
        );
      }
      return null;
    } on StripeConfigException {
      state = state.copyWith(
        loading: false,
        error: 'Stripe is not configured. Check the publishable key in '
            'main.dart and do a full restart.',
      );
      return null;
    } catch (e) {
      state = state.copyWith(loading: false, error: _clean(e));
      return null;
    }
  }

  /// Returns true ONLY when the server confirmed the order.
  Future<bool> placeOrder() async {
    if (state.loading) return false;

    final uid = _ref.read(currentUserIdProvider);
    final cartAsync = _ref.read(cartProvider);
    final items = cartAsync.whenData((v) => v).value ?? [];

    if (uid == null) {
      state = state.copyWith(error: 'Please log in to place an order.');
      return false;
    }
    if (items.isEmpty) {
      state = state.copyWith(error: 'Your cart is empty.');
      return false;
    }

    final products = items
        .where((c) => c.product?.id != null)
        .map((c) => {'productId': c.product!.id, 'quantity': c.quantity})
        .toList();

    state = state.copyWith(loading: true);

    String? intentId;
    if (state.paymentType == 'Stripe') {
      intentId = await _payWithStripe(uid, products);
      if (intentId == null) return false; // cancelled or failed
    }

    try {
      final dto = CreateOrderDto(
        firstName:   state.firstName,
        lastName:    state.lastName,
        email:       state.email,
        mobileNo:    state.phone,
        address:     state.address,
        city:        state.city,
        state:       state.province,
        paymentType: state.paymentType,
        paymentIntentId: intentId,
        userId:      uid,
        products:    products,
      );

      final order = await _repo.createOrder(dto);
      await _ref.read(cartProvider.notifier).clear();
      state = state.copyWith(loading: false, order: order);
      return true;
    } catch (e) {
      debugPrint('placeOrder error: $e');
      final extra = intentId != null
          ? '\nIf you were charged, the payment is refunded automatically.'
          : '';
      state = state.copyWith(loading: false, error: '${_clean(e)}$extra');
      return false;
    }
  }

  void reset() => state = const CheckoutState();
}

final checkoutProvider =
    StateNotifierProvider<CheckoutNotifier, CheckoutState>((ref) {
  final repo = ref.watch(orderRepositoryProvider);
  final dio  = ref.watch(dioClientProvider);
  return CheckoutNotifier(repo, ref, dio);
});