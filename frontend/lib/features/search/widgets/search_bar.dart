import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/search_provider.dart';

class SearchBar extends ConsumerStatefulWidget {
  final VoidCallback? onBack;
  const SearchBar({super.key, this.onBack});

  @override
  ConsumerState<SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends ConsumerState<SearchBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    ref.read(searchQueryProvider.notifier).state = q.trim();
  }

  void _onClear() {
    _controller.clear();
    ref.read(searchQueryProvider.notifier).state = '';
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);

    return Row(
      children: [
        if (widget.onBack != null) ...[
          GestureDetector(
            onTap: widget.onBack,
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 16.sp, color: AppColors.textPrimary),
            ),
          ),
          12.horizontalSpace,
        ],
        Expanded(
          child: Container(
            height: 48.h,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              onChanged: _onChanged,
              onSubmitted: (q) {
                if (q.trim().isEmpty) return;
                final list = [...ref.read(recentSearchesProvider)];
                list.remove(q.trim());
                list.insert(0, q.trim());
                ref.read(recentSearchesProvider.notifier).state =
                    list.take(8).toList();
              },
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search products...',
                hintStyle: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textHint),
                prefixIcon: Icon(Icons.search_rounded,
                    color: AppColors.primary, size: 20.sp),
                suffixIcon: query.isNotEmpty
                    ? GestureDetector(
                        onTap: _onClear,
                        child: Icon(Icons.close_rounded,
                            color: AppColors.textHint, size: 18.sp),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14.h),
              ),
            ),
          ),
        ),
      ],
    );
  }
}