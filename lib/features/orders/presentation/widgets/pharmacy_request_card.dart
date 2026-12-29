import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/values/strings.dart';
import '../../domain/entities/pharmacy_request.dart';
import '../work_status_label.dart';
import 'prescription_image.dart';

/// "Pharmacy order": what to buy, where, and the prescription if there is
/// one. Shown on the offer and while the Driver is on the way to buy it.
class PharmacyRequestCard extends StatelessWidget {
  final int orderId;
  final PharmacyRequest request;

  const PharmacyRequestCard({
    super.key,
    required this.orderId,
    required this.request,
  });

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.md.r),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.local_pharmacy_outlined,
                color: c.secondary,
                size: AppSizes.icon.r,
              ),
              SizedBox(width: AppSpacing.xs.w),
              Expanded(
                child: Text(
                  Strings.pharmacyOrderTitle,
                  style: AppTextStyles.title(color: c.textPrimary),
                ),
              ),
            ],
          ),
          if (request.requestText.isNotEmpty) ...<Widget>[
            SizedBox(height: AppSpacing.sm.h),
            _Field(
              label: Strings.pharmacyRequestLabel,
              value: request.requestText,
            ),
          ],
          SizedBox(height: AppSpacing.sm.h),
          _Field(label: Strings.pharmacyNameLabel, value: request.displayName),
          if (request.hasPrescription) ...<Widget>[
            SizedBox(height: AppSpacing.sm.h),
            Text(
              Strings.pharmacyPrescriptionLabel,
              style: AppTextStyles.caption(color: c.textSecondary),
            ),
            SizedBox(height: AppSpacing.xxs.h),
            // Keyed so another order never shows this one's image.
            PrescriptionImage(key: ValueKey<int>(orderId), orderId: orderId),
          ],
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String value;

  const _Field({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTextStyles.caption(color: c.textSecondary)),
        Text(value, style: AppTextStyles.titleSmall(color: c.textPrimary)),
      ],
    );
  }
}
