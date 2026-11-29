import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_colors.dart';

class ShimmerBox extends StatelessWidget {
  final double width, height;
  final double radius;
  const ShimmerBox(
      {super.key,
      required this.width,
      required this.height,
      this.radius = 12});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      // Warm white highlight for a natural sweep
      highlightColor: const Color(0xFFFAFAF8),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(radius.r),
        ),
      ),
    );
  }
}

class ProductCardShimmer extends StatelessWidget {
  const ProductCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160.w,
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        // Clean white card with border — matches new product card style
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 160.w, height: 140.h, radius: 14),
          Padding(
            padding: EdgeInsets.all(10.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 100.w, height: 10.h, radius: 6),
                6.verticalSpace,
                ShimmerBox(width: 130.w, height: 12.h, radius: 6),
                8.verticalSpace,
                ShimmerBox(width: 70.w, height: 14.h, radius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ListTileShimmer extends StatelessWidget {
  final int count;
  const ListTileShimmer({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        count,
        (_) => Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 6,
                ),
              ],
            ),
            child: Row(children: [
              ShimmerBox(width: 68.w, height: 68.h, radius: 10),
              12.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: double.infinity, height: 12.h, radius: 6),
                    8.verticalSpace,
                    ShimmerBox(width: 140.w, height: 10.h, radius: 6),
                    8.verticalSpace,
                    ShimmerBox(width: 70.w, height: 12.h, radius: 6),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
