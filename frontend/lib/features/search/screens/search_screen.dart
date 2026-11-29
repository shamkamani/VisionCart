// ── SEARCH SCREEN — visual redesign only, all providers/logic preserved ──────
// Changes: search container → surfaceVariant fill (no border/shadow),
// back button → surfaceVariant circle, recent chips → white with border,
// clear icon color → textHint. ALL search logic, routing, providers unchanged.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/search_provider.dart';
import '../../../shared/widgets/product_card.dart';
import '../../../shared/widgets/shimmer_loader.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focus      = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    ref.read(searchQueryProvider.notifier).state = q.trim();
  }

  void _addRecent(String q) {
    if (q.isEmpty) return;
    ref.read(recentSearchesProvider.notifier).add(q);
  }

  void _clearRecent(String q) {
    ref.read(recentSearchesProvider.notifier).remove(q);
  }

  @override
  Widget build(BuildContext context) {
    final query   = ref.watch(searchQueryProvider);
    final recents = ref.watch(recentSearchesProvider);
    final results = ref.watch(searchResultsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Search bar row ────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
              child: Row(
                children: [
                  // Back button — surfaceVariant rounded rect
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.pop(),
                      child: Container(
                        width: 42.w,
                        height: 42.w,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(Icons.arrow_back_ios_new_rounded,
                            size: 16.sp, color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                  12.horizontalSpace,
                  // Search field — surfaceVariant fill, navy focus border
                  Expanded(
                    child: Container(
                      height: 48.h,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        onChanged: _onSearch,
                        onSubmitted: (q) {
                          _onSearch(q.trim());
                          _addRecent(q.trim());
                        },
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textPrimary),
                        cursorColor: AppColors.primary,
                        decoration: InputDecoration(
                          hintText: 'Search products...',
                          hintStyle: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textHint),
                          prefixIcon: Icon(Icons.search_rounded,
                              color: AppColors.primary, size: 20.sp),
                          suffixIcon: query.isNotEmpty
                              ? GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    _controller.clear();
                                    _onSearch('');
                                  },
                                  child: Icon(Icons.close_rounded,
                                      color: AppColors.textHint,
                                      size: 18.sp),
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(
                                color: AppColors.primary, width: 1.5),
                          ),
                          contentPadding:
                              EdgeInsets.symmetric(vertical: 14.h),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            12.verticalSpace,

            Expanded(
              child: query.isEmpty
                  ? _RecentSearches(
                      recents: recents,
                      onTap: (q) {
                        _controller.text = q;
                        _onSearch(q);
                      },
                      onClear: () =>
                          ref.read(recentSearchesProvider.notifier).clear(),
                    )
                  : results.when(
                      loading: () => _SearchLoading(),
                      error: (e, _) =>
                          _SearchError(message: e.toString()),
                      data: (list) => list.isEmpty
                          ? _EmptyResults(query: query)
                          : _ResultsList(products: list),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentSearches extends StatelessWidget {
  final List<String> recents;
  final ValueChanged<String> onTap;
  final VoidCallback onClear;
  const _RecentSearches(
      {required this.recents,
      required this.onTap,
      required this.onClear});

  @override
  Widget build(BuildContext context) {
    if (recents.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80.w,
              height: 80.w,
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search_rounded,
                  size: 36.sp, color: AppColors.textHint),
            ),
            16.verticalSpace,
            Text('Search for products',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textHint)),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Searches', style: AppTextStyles.labelLarge),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClear,
                child: Text('Clear all',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.primary)),
              ),
            ],
          ),
          12.verticalSpace,
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: recents.map((q) {
              return GestureDetector(
                onTap: () => onTap(q),
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 14.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history_rounded,
                          size: 14.sp, color: AppColors.textHint),
                      6.horizontalSpace,
                      Text(q, style: AppTextStyles.labelMedium),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  final List products;
  const _ResultsList({required this.products});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.all(16.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.72,
      ),
      itemCount: products.length,
      itemBuilder: (_, i) => ProductCard(product: products[i]),
    );
  }
}

class _SearchLoading extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.all(16.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.72,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => const ProductCardShimmer(),
    );
  }
}

class _SearchError extends StatelessWidget {
  final String message;
  const _SearchError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded,
              size: 48.sp, color: AppColors.error),
          12.verticalSpace,
          Text('Search failed', style: AppTextStyles.labelLarge),
          6.verticalSpace,
          Text(message,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  final String query;
  const _EmptyResults({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80.w,
            height: 80.w,
            decoration: const BoxDecoration(
              color: AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.search_off_rounded,
                size: 36.sp, color: AppColors.textHint),
          ),
          16.verticalSpace,
          Text('No results for "$query"',
              style: AppTextStyles.labelLarge),
          8.verticalSpace,
          Text('Try a different search term',
              style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
