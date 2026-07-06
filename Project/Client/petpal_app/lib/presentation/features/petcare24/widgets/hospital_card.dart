import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';


class HospitalCard extends StatelessWidget {
  final VetClinic? clinic;
  final String? name;
  final String? city;
  final String? coverImage;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;

  const HospitalCard({
    super.key,
    this.clinic,
    this.name,
    this.city,
    this.coverImage,
    this.isFavorite = false,
    this.onTap,
    this.onFavorite,
  }) : assert(clinic != null || name != null);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final displayName  = clinic?.clinicName ?? name ?? '';
    final displayCity  = clinic?.city ?? city ?? '';
    final displayImage = clinic?.coverImage ?? coverImage;
    final fav          = clinic?.isFavorite ?? isFavorite;

    final Widget imgPlaceholder = Container(
      color: cs.secondary.withValues(alpha: 0.15),
      child: const Center(child: Icon(
        Icons.local_hospital_outlined, size: 34, color: AppColors.dark,
      )),
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6, right: 6, left: 2, top: 2),
        decoration: BoxDecoration(
          color: cs.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(
            color: cs.secondary.withValues(alpha: 0.25),
            offset: const Offset(4, 4), blurRadius: 0,
          )],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 90,
              child: Stack(fit: StackFit.expand, children: [
                AppNetworkImage(
                  imageUrl: displayImage,
                  placeholder: imgPlaceholder,
                ),
                if (onFavorite != null)
                  Positioned(top: 6, right: 6,
                    child: GestureDetector(
                      onTap: onFavorite,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          fav ? Icons.star : Icons.star_border,
                          size: 14,
                          color: fav ? AppColors.dark : AppColors.gray500,
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(displayName,
                        style: AppTextStyles.smallSemibold.copyWith(
                            color: AppColors.dark, fontSize: 13),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    if (clinic != null) ...[
                      _row(Icons.location_on_outlined,
                          '${clinic!.address}, ${clinic!.city}'),
                      const SizedBox(height: 2),
                      _row(Icons.phone_outlined, clinic!.phoneNumber),
                    ] else
                      _row(Icons.location_on_outlined, displayCity),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String text) => Row(children: [
    Icon(icon, size: 12, color: AppColors.gray500),
    const SizedBox(width: 4),
    Expanded(child: Text(text,
        style: AppTextStyles.extraSmallSemibold.copyWith(color: AppColors.dark),
        maxLines: 1, overflow: TextOverflow.ellipsis)),
  ]);
}
