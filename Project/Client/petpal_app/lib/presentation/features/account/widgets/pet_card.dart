import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/data/models/pet_model.dart';

class PetCard extends StatelessWidget {
  final PetModel pet;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const PetCard({
    super.key,
    required this.pet,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasImage = pet.image != null && pet.image!.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6, right: 6, left: 2, top: 2),
        decoration: BoxDecoration(
          color: cs.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: cs.secondary.withValues(alpha: 0.22),
              offset: const Offset(4, 4),
              blurRadius: 0,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 80,
                color: cs.secondary.withValues(alpha: 0.15),
                child: hasImage
                    ? Image.network(pet.image!, fit: BoxFit.cover)
                    : const Center(
                        child: Icon(Icons.pets, size: 32, color: AppColors.dark),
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
                        pet.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.dark,
                            ),
                      ),
                      if (pet.animalTypeName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          pet.animalTypeName!,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.gray600),
                        ),
                      ],
                      if (pet.ageInYears != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${pet.ageInYears} años',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.gray500),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: onDelete,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.delete_outline,
                      color: AppColors.error300, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
