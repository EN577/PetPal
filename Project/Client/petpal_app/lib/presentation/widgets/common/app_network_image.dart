import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';


class AppNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final BoxFit fit;
  final Widget placeholder;
  final double? width;
  final double? height;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    required this.placeholder,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) return placeholder;

    return Image.network(
      url,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Container(
          color: AppColors.gray100,
          child: const Center(
            child: CircularProgressIndicator(
              color: AppColors.primaryMain,
              strokeWidth: 2,
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
}
