import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_view/photo_view.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../injection_container.dart';
import '../cubit/prescription_cubit.dart';
import '../cubit/prescription_state.dart';

/// An order's prescription photo, fetched with the Driver's token. Tapping it
/// opens it full screen with pinch-to-zoom.
class PrescriptionImage extends StatelessWidget {
  final int orderId;

  const PrescriptionImage({super.key, required this.orderId});

  static const double _height = 140;

  /// Plenty for the preview; full-size camera photos aren't decoded for it.
  static const int _previewCacheWidth = 1080;

  static void _openFullScreen(BuildContext context, Uint8List image) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => _PrescriptionViewer(image: image),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return BlocProvider<PrescriptionCubit>(
      create: (_) =>
          ServiceLocator.instance<PrescriptionCubit>()..load(orderId),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        child: Container(
          height: _height.h,
          color: c.background,
          child: BlocBuilder<PrescriptionCubit, PrescriptionState>(
            builder: (BuildContext context, PrescriptionState state) =>
                switch (state) {
                  PrescriptionLoading() => Center(
                    child: CircularProgressIndicator(color: c.secondary),
                  ),
                  PrescriptionFailed(:final String message) => _LoadFailed(
                    message: message,
                    onRetry: () =>
                        context.read<PrescriptionCubit>().load(orderId),
                  ),
                  PrescriptionLoaded(:final Uint8List image) => Semantics(
                    button: true,
                    label: Strings.pharmacyPrescriptionLabel,
                    child: GestureDetector(
                      onTap: () => _openFullScreen(context, image),
                      child: Image.memory(
                        image,
                        fit: BoxFit.contain,
                        cacheWidth: _previewCacheWidth,
                        errorBuilder: (BuildContext context, _, __) =>
                            _LoadFailed(
                              message: Strings.somethingWentWrong,
                              onRetry: () => context
                                  .read<PrescriptionCubit>()
                                  .load(orderId),
                            ),
                      ),
                    ),
                  ),
                },
          ),
        ),
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadFailed({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;

    return Padding(
      padding: EdgeInsets.all(AppSpacing.xs.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Flexible(
            child: Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(color: c.textSecondary),
            ),
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: Icon(Icons.refresh_rounded, color: c.secondary, size: 20.r),
            label: Text(
              Strings.retry,
              style: AppTextStyles.label(color: c.secondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrescriptionViewer extends StatelessWidget {
  final Uint8List image;

  const _PrescriptionViewer({required this.image});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(Strings.pharmacyPrescriptionLabel)),
      body: PhotoView(
        imageProvider: MemoryImage(image),
        minScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.covered * 4,
      ),
    );
  }
}
