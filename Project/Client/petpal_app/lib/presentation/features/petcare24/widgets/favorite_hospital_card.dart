import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/favorite_clinic_model.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';


class FavoriteHospitalCard extends StatelessWidget {
  final FavoriteClinic favorite;
  final VetClinic? fullClinic;
  final VoidCallback? onTap;
  final VoidCallback? onRemoveFavorite;

  const FavoriteHospitalCard({
    super.key,
    required this.favorite,
    this.fullClinic,
    this.onTap,
    this.onRemoveFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final imageUrl = fullClinic?.coverImage ?? favorite.coverImage;
    final phone = fullClinic?.phoneNumber;

    final Widget imgPlaceholder = Container(
      color: cs.secondary.withValues(alpha: 0.15),
      child: const Center(
        child: Icon(
          Icons.local_hospital_outlined,
          size: 34,
          color: AppColors.dark,
        ),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 90,
        margin: const EdgeInsets.only(bottom: 6, right: 6, left: 2, top: 2),
        decoration: BoxDecoration(
          color: cs.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: cs.secondary.withValues(alpha: 0.25),
              offset: const Offset(4, 4),
              blurRadius: 0,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 90,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(
                    imageUrl: imageUrl,
                    placeholder: imgPlaceholder,
                  ),
                  if (onRemoveFavorite != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: onRemoveFavorite,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.star,
                            size: 14,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      favorite.clinicName,
                      style: AppTextStyles.smallSemibold.copyWith(
                        color: AppColors.dark,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    _row(Icons.location_on_outlined, favorite.city),
                    if (phone != null && phone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      _row(Icons.phone_outlined, phone),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 12, color: AppColors.gray500),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          text,
          style: AppTextStyles.extraSmallSemibold.copyWith(
            color: AppColors.dark,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
