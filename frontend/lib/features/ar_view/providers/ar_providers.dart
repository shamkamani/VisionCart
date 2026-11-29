import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/ar_session_model.dart';
import '../../../data/repositories/ar_repository.dart';
import '../../../providers/repositories/ar_repository_provider.dart';
import '../../../providers/app_providers.dart';

class ArState {
  final bool active;
  final ProductModel? product;
  final DateTime? sessionStart;

  const ArState({
    this.active = false,
    this.product,
    this.sessionStart,
  });
}

class ArNotifier extends StateNotifier<ArState> {
  final ArRepository _repo;
  final Ref _ref;

  ArNotifier(this._repo, this._ref) : super(const ArState());

  void startSession(ProductModel product) {
    state = ArState(
      active: true,
      product: product,
      sessionStart: DateTime.now(),
    );
  }

  Future<void> endSession() async {
    if (!state.active || state.product == null) return;
    final uid = _ref.read(currentUserProvider)?.id;
    final dur = state.sessionStart != null
        ? DateTime.now().difference(state.sessionStart!).inSeconds
        : 0;
    try {
      await _repo.logSession(CreateArSessionDto(
        userId: uid,
        productId: state.product!.id,
        durationSeconds: dur,
        action: 'viewed',
      ));
    } catch (_) {}
    state = const ArState();
  }
}

final arProvider = StateNotifierProvider<ArNotifier, ArState>(
    (ref) => ArNotifier(ref.watch(arRepositoryProvider), ref));