import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/account/providers/pets_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';


class PetsListScreen extends StatefulWidget {
  const PetsListScreen({super.key});
  @override
  State<PetsListScreen> createState() => _PetsListScreenState();
}

class _PetsListScreenState extends State<PetsListScreen> {
  @override
  void initState() {
    super.initState();
    final petsProvider = context.read<PetsProvider>();
    Future.microtask(() => petsProvider.loadPets());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetsProvider>();
    final pets = provider.pets;
    final Widget bodyContent = pets.isEmpty && !provider.isLoading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.pets, size: 56, color: AppColors.gray300),
                  const SizedBox(height: 16),
                  Text(
                    'No tienes mascotas registradas',
                    style: AppTextStyles.smallRegular.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pulsa + para añadir una',
                    style: AppTextStyles.extraSmallSemibold.copyWith(
                      color: AppColors.gray400,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: pets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final pet = pets[i];
                final cs = Theme.of(context).colorScheme;
                final Widget petPlaceholder = Container(
                  color: cs.secondary.withValues(alpha: 0.15),
                  child: const Center(
                    child: Icon(Icons.pets, size: 34, color: AppColors.dark),
                  ),
                );

                return GestureDetector(
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.petDetail,
                    arguments: pet,
                  ).then((_) => provider.loadPets()),
                  child: Container(
                    height: 80,
                    margin: const EdgeInsets.only(
                      bottom: 4,
                      right: 6,
                      left: 2,
                      top: 2,
                    ),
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
                    child: Row(
                      children: [
                        SizedBox(
                          width: 80,
                          child: AppNetworkImage(
                            imageUrl: pet.image,
                            placeholder: petPlaceholder,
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
                                  style: AppTextStyles.smallSemibold.copyWith(
                                    color: AppColors.dark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (pet.ageInYears != null) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    '${pet.ageInYears} años',
                                    style: AppTextStyles.extraSmallSemibold
                                        .copyWith(color: AppColors.gray600),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _confirmDelete(
                            context,
                            provider,
                            pet.id,
                            pet.name,
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Icon(
                              Icons.delete_outline,
                              color: AppColors.error300,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );

    return Scaffold(
      appBar: const PetPalAppBar(title: 'Mis mascotas', showBack: true),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary300,
        elevation: 0,
        shape: const CircleBorder(),
        onPressed: () => Navigator.pushNamed(
          context,
          AppRoutes.petDetail,
        ).then((_) => provider.loadPets()),
        child: const Icon(Icons.add, color: AppColors.dark, size: 30),
      ),
      body: provider.error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error300,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    provider.error!,
                    style: AppTextStyles.smallRegular.copyWith(
                      color: AppColors.gray500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: provider.loadPets,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            )
          : bodyContent
    );
  }

  void _confirmDelete(
    BuildContext context,
    PetsProvider provider,
    String petId,
    String petName,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar mascota'),
        content: Text('¿Seguro que quieres eliminar a $petName?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.deletePet(petId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error300,
            ),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
