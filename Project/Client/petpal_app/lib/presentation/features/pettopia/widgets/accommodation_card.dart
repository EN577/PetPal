import 'package:flutter/material.dart';
import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';


class AccommodationCard extends StatelessWidget {
  final Caretaker accommodation;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;

  const AccommodationCard({
    super.key,
    required this.accommodation,
    required this.onTap,
    this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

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
                Container(
                  color: cs.secondary.withValues(alpha: 0.15),
                  child: (accommodation.image != null &&
                          accommodation.image!.isNotEmpty)
                      ? Image.network(accommodation.image!, fit: BoxFit.cover)
                      : const Center(child: Icon(Icons.house_outlined,
                          size: 34, color: AppColors.dark)),
                ),
                if (onFavorite != null)
                  Positioned(top: 6, right: 6,
                    child: GestureDetector(
                      onTap: onFavorite,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          accommodation.isFavorite ? Icons.star : Icons.star_border,
                          size: 14,
                          color: accommodation.isFavorite
                              ? AppColors.dark : AppColors.gray500,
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
                    Text(accommodation.fullName,
                        style: AppTextStyles.smallSemibold.copyWith(
                            color: AppColors.dark, fontSize: 13),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (accommodation.caretakerTitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(accommodation.caretakerTitle,
                          style: AppTextStyles.extraSmallSemibold
                              .copyWith(color: AppColors.gray600),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: 4),
                    _infoRow(Icons.location_on_outlined, accommodation.address),
                    const SizedBox(height: 2),
                    _infoRow(Icons.phone_outlined, accommodation.phoneNumber),
                    const SizedBox(height: 2),
                    _infoRow(Icons.email_outlined, accommodation.email),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String value) => Row(children: [
    Icon(icon, size: 12, color: AppColors.gray500),
    const SizedBox(width: 4),
    Expanded(child: Text(value,
        style: AppTextStyles.extraSmallSemibold.copyWith(color: AppColors.dark),
        maxLines: 1, overflow: TextOverflow.ellipsis)),
  ]);
}
