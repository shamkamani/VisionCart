import '../datasources/remote/payment_api.dart';

class PaymentRepository {
  final PaymentApi _api;
  PaymentRepository(this._api);

  Future<Map<String, dynamic>> createPaymentIntent({
    required int amount,
    required int userId,
  }) =>
      _api.createPaymentIntent(amount: amount, userId: userId);

  Future<List<dynamic>> getAllPayments() => _api.getAllPayments();
}