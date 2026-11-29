import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/custom_appbar.dart';

class ShippingAddressScreen extends StatelessWidget {
  const ShippingAddressScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: const CustomAppBar(title: 'Shipping Address'),
        body: const SizedBox(),
      );
}
