import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/review_model.dart';

class ReviewTile extends StatelessWidget {
  final ReviewModel review;
  const ReviewTile({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: AppColors.primarySurface,
                child: Text(
                  review.user?.firstName.isNotEmpty == true
                      ? review.user!.firstName[0].toUpperCase()
                      : 'U',
                  style: AppTextStyles.labelLarge
                      .copyWith(color: AppColors.primary),
                ),
              ),
              10.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.user?.fullName ?? 'User',
                        style: AppTextStyles.labelLarge),
                    4.verticalSpace,
                    RatingBarIndicator(
                      rating: review.rating.toDouble(),
                      itemBuilder: (_, _) => Icon(
                        Icons.star_rounded,
                        color: AppColors.starColor,
                      ),
                      itemSize: 14.sp,
                    ),
                  ],
                ),
              ),
              if (review.createdAt != null)
                Text(
                  Helpers.timeAgo(review.createdAt!),
                  style: AppTextStyles.caption,
                ),
            ],
          ),
          10.verticalSpace,
          Text(review.comment, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}