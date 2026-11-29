import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:visioncart/core/network/dio_client.dart';
import 'package:visioncart/data/models/cart_model.dart';
import 'package:visioncart/data/models/order_model.dart';
import 'package:visioncart/data/models/product_model.dart';
import 'package:visioncart/data/models/user_model.dart';
import 'package:visioncart/data/repositories/cart_repository.dart';
import 'package:visioncart/data/repositories/order_repository.dart';
import 'package:visioncart/features/checkout/providers/checkout_provider.dart';
import 'package:visioncart/providers/app_providers.dart';
import 'package:visioncart/providers/core/dio_provider.dart';
import 'package:visioncart/providers/repositories/cart_repository_provider.dart';
import 'package:visioncart/providers/repositories/order_repository_provider.dart';
import 'package:visioncart/features/cart/providers/cart_provider.dart';

class MockOrderRepository extends Mock implements OrderRepository {}

class MockCartRepository extends Mock implements CartRepository {}

class MockDioClient extends Mock implements DioClient {}

class FakeCreateOrderDto extends Fake implements CreateOrderDto {}

const _user = UserModel(
  id: 1,
  firstName: 'Ahmed',
  lastName: 'Ali',
  email: 'ahmed@example.com',
);

const _product = ProductModel(
  id: 7,
  title: 'Laundry Basket',
  description: '',
  price: 1000,
  discountPrice: 0,
  discount: 0,
  stock: 5,
);

const _cartItem = CartModel(
  id: 1,
  quantity: 2,
  totalPrice: 2000,
  totalOrderPrice: 2000,
  product: _product,
);

const _fakeOrder = OrderModel(
  id: 99,
  firstName: 'Ahmed',
  lastName: 'Ali',
  email: 'ahmed@example.com',
  mobileNo: '03001234567',
  address: 'Thandi Sarak',
  city: 'Karachi',
  state: 'Sindh',
  paymentType: 'COD',
  status: 'pending',
  products: [],
);

void main() {
  setUpAll(() {
    registerFallbackValue(FakeCreateOrderDto());
  });

  late MockOrderRepository mockOrderRepo;
  late MockCartRepository mockCartRepo;
  late MockDioClient mockDio;

  ProviderContainer makeContainer({UserModel? user}) {
    final c = ProviderContainer(overrides: [
      orderRepositoryProvider.overrideWithValue(mockOrderRepo),
      cartRepositoryProvider.overrideWithValue(mockCartRepo),
      dioClientProvider.overrideWithValue(mockDio),
      currentUserProvider.overrideWith((ref) => user),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    mockOrderRepo = MockOrderRepository();
    mockCartRepo = MockCartRepository();
    mockDio = MockDioClient();
    when(() => mockCartRepo.clearCart(any())).thenAnswer((_) async {});
  });

  group('CheckoutNotifier', () {
    test('placeOrder returns false and sets an error when not logged in',
        () async {
      final container = makeContainer(user: null);
      final result =
          await container.read(checkoutProvider.notifier).placeOrder();
      expect(result, false);
      expect(container.read(checkoutProvider).error,
          'Please log in to place an order.');
    });

    test('placeOrder returns false and sets an error when the cart is empty',
        () async {
      when(() => mockCartRepo.getCartByUser(any()))
          .thenAnswer((_) async => []);
      final container = makeContainer(user: _user);
      container.read(cartProvider);
      await Future.delayed(Duration.zero);

      final result =
          await container.read(checkoutProvider.notifier).placeOrder();
      expect(result, false);
      expect(container.read(checkoutProvider).error, 'Your cart is empty.');
    });

    test(
        'placeOrder returns true, stores the order and clears the cart on '
        'a successful COD order', () async {
      when(() => mockCartRepo.getCartByUser(any()))
          .thenAnswer((_) async => [_cartItem]);
      when(() => mockOrderRepo.createOrder(any()))
          .thenAnswer((_) async => _fakeOrder);

      final container = makeContainer(user: _user);
      container.read(cartProvider);
      await Future.delayed(Duration.zero);

      container.read(checkoutProvider.notifier).updateAddress(
            firstName: 'Ahmed',
            lastName: 'Ali',
            email: 'ahmed@example.com',
            phone: '03001234567',
            address: 'Thandi Sarak',
            city: 'Karachi',
            state: 'Sindh',
          );

      final result =
          await container.read(checkoutProvider.notifier).placeOrder();

      expect(result, true);
      expect(container.read(checkoutProvider).order?.id, 99);
      expect(container.read(checkoutProvider).loading, false);
      verify(() => mockCartRepo.clearCart(_user.id)).called(1);
    });

    test('setPaymentType updates the payment type', () {
      final container = makeContainer();
      container.read(checkoutProvider.notifier).setPaymentType('Stripe');
      expect(container.read(checkoutProvider).paymentType, 'Stripe');
    });

    test('updateAddress stores the entered fields', () {
      final container = makeContainer();
      container.read(checkoutProvider.notifier).updateAddress(
            firstName: 'Sana',
            lastName: 'Khan',
            email: 'sana@example.com',
            phone: '03011234567',
            address: 'Main Road',
            city: 'Lahore',
            state: 'Punjab',
          );
      final state = container.read(checkoutProvider);
      expect(state.firstName, 'Sana');
      expect(state.city, 'Lahore');
      expect(state.province, 'Punjab');
    });

    test('reset returns to the default state', () {
      final container = makeContainer();
      container.read(checkoutProvider.notifier).setPaymentType('Stripe');
      container.read(checkoutProvider.notifier).reset();
      expect(container.read(checkoutProvider).paymentType, 'COD');
      expect(container.read(checkoutProvider).order, null);
    });
  });
}