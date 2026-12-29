import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/tinted_note.dart';

/// Goes next to a pharmacy order's COD amount: that amount is the delivery
/// fee alone, and the medicine is collected separately per the invoice.
class PharmacyCodNote extends StatelessWidget {
  const PharmacyCodNote({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return TintedNote(
      text: Strings.pharmacyCodNote,
      backgroundColor: c.secondaryLight,
      textColor: c.secondaryDark,
    );
  }
}
