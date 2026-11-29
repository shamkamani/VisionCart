import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class BannerSlider extends StatefulWidget {
  const BannerSlider({super.key});

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  final _ctrl = PageController();
  int _current = 0;

  final _banners = const [
    _Banner(
      'Summer Sale',
      'Up to 50% off on selected items',
      Color(0xFF1A1A2E),
      Color(0xFF2E2E52),
      Icons.local_offer_rounded,
    ),
    _Banner(
      'New Arrivals',
      'Discover the latest products just for you',
      Color(0xFF16213E),
      Color(0xFF0F3460),
      Icons.new_releases_rounded,
    ),
    _Banner(
      'AR Try-On',
      'See products in your space before buying',
      Color(0xFF1A1A2E),
      Color(0xFF533483),
      Icons.view_in_ar_rounded,
    ),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 16 / 7,
          child: PageView.builder(
            controller: _ctrl,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, i) {
              final b = _banners[i];
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [b.colorStart, b.colorEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 10.h,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                'SPECIAL OFFER',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: AppColors.white,
                                  letterSpacing: 1.0,
                                  fontSize: 9.sp,
                                ),
                              ),
                            ),
                            6.verticalSpace,
                            Text(
                              b.title,
                              style: AppTextStyles.h2.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            3.verticalSpace,
                            Text(
                              b.subtitle,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.white.withValues(alpha: 0.82),
                                fontSize: 10.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            8.verticalSpace,
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 5.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                'Shop Now',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: b.colorStart,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        b.icon,
                        size: 56.sp,
                        color: AppColors.white.withValues(alpha: 0.12),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        8.verticalSpace,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (i) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: EdgeInsets.symmetric(horizontal: 3.w),
              width: _current == i ? 20.w : 6.w,
              height: 6.h,
              decoration: BoxDecoration(
                color: _current == i ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(3.r),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _Banner {
  final String title, subtitle;
  final Color colorStart, colorEnd;
  final IconData icon;
  const _Banner(
    this.title,
    this.subtitle,
    this.colorStart,
    this.colorEnd,
    this.icon,
  );
}
