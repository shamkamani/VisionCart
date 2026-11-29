import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});
  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  RangeValues _priceRange = const RangeValues(0, 50000);
  String _sortBy = 'Newest';
  final _sortOptions = ['Newest', 'Price: Low to High', 'Price: High to Low', 'Top Rated'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Filters'),
      body: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section label style
            Text('PRICE RANGE', style: AppTextStyles.sectionLabel),
            16.verticalSpace,

            // Price range display
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _PricePill('Rs. ${_priceRange.start.round()}'),
                Icon(Icons.arrow_forward_rounded,
                    size: 16.sp, color: AppColors.textHint),
                _PricePill('Rs. ${_priceRange.end.round()}'),
              ],
            ),

            8.verticalSpace,

            // Navy range slider
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.primary,
                inactiveTrackColor: AppColors.border,
                thumbColor: AppColors.primary,
                overlayColor: AppColors.primary.withValues(alpha: 0.12),
                rangeThumbShape: const RoundRangeSliderThumbShape(
                    enabledThumbRadius: 10),
              ),
              child: RangeSlider(
                values: _priceRange,
                min: 0,
                max: 100000,
                divisions: 100,
                labels: RangeLabels(
                  'Rs. ${_priceRange.start.round()}',
                  'Rs. ${_priceRange.end.round()}',
                ),
                onChanged: (v) => setState(() => _priceRange = v),
              ),
            ),

            28.verticalSpace,

            Text('SORT BY', style: AppTextStyles.sectionLabel),
            16.verticalSpace,

            // Sort option chips
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: _sortOptions.map((opt) {
                final sel = _sortBy == opt;
                return GestureDetector(
                  onTap: () => setState(() => _sortBy = opt),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.symmetric(
                        horizontal: 16.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : AppColors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                          color: sel ? AppColors.primary : AppColors.border),
                      boxShadow: sel
                          ? [
                              BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2))
                            ]
                          : null,
                    ),
                    child: Text(opt,
                        style: AppTextStyles.labelMedium.copyWith(
                            color: sel
                                ? AppColors.white
                                : AppColors.textPrimary)),
                  ),
                );
              }).toList(),
            ),

            const Spacer(),

            CustomButton(
              text: 'Apply Filters',
              onTap: () => Navigator.pop(context, {
                'priceRange': _priceRange,
                'sortBy': _sortBy,
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _PricePill extends StatelessWidget {
  final String label;
  const _PricePill(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.primaryFixed),
      ),
      child: Text(label,
          style: AppTextStyles.labelMedium
              .copyWith(color: AppColors.primary)),
    );
  }
}
