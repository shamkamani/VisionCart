import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/product_model.dart';

enum ArStatus { idle, loading, active, error }

class ArState {
  final ArStatus status;
  final ProductModel? product;
  final String? errorMessage;
  final bool isPlaced;

  const ArState({
    this.status = ArStatus.idle,
    this.product,
    this.errorMessage,
    this.isPlaced = false,
  });

  ArState copyWith({
    ArStatus? status,
    ProductModel? product,
    String? errorMessage,
    bool? isPlaced,
  }) {
    return ArState(
      status: status ?? this.status,
      product: product ?? this.product,
      errorMessage: errorMessage ?? this.errorMessage,
      isPlaced: isPlaced ?? this.isPlaced,
    );
  }
}

class ArSessionManager extends StateNotifier<ArState> {
  ArSessionManager() : super(const ArState());

  Future<void> startSession(ProductModel product) async {
    state = state.copyWith(status: ArStatus.loading, product: product);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      state = state.copyWith(status: ArStatus.active);
    } catch (e) {
      state = state.copyWith(
        status: ArStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void placeProduct() {
    if (state.status != ArStatus.active) return;
    state = state.copyWith(isPlaced: true);
  }

  void endSession() {
    state = const ArState();
  }
}