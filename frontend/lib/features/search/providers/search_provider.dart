import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/product_model.dart';
import '../../../providers/repositories/product_repository_provider.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;
  void clear() => state = '';
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [];

  void add(String query) {
    if (query.isEmpty) return;
    final list = [...state];
    list.remove(query);
    list.insert(0, query);
    state = list.take(8).toList();
  }

  void remove(String query) {
    state = state.where((q) => q != query).toList();
  }

  void clear() => state = [];
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
        RecentSearchesNotifier.new);

final searchResultsProvider = FutureProvider<List<ProductModel>>((ref) {
  final q = ref.watch(searchQueryProvider);
  if (q.isEmpty) return Future.value([]);
  return ref.read(productRepositoryProvider).searchProducts(q, 1, 20);
});