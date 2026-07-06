import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/petmarkt/providers/petmarkt_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';
import '../widgets/product_card.dart';


class PetMarktSearchScreen extends StatelessWidget {
  const PetMarktSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetMarktProvider>();
    final results = provider.filteredProducts;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Búsqueda Avanzada', showBack: true),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    onChanged: provider.setSearch,
                    style: AppTextStyles.body.copyWith(color: AppColors.dark),
                    decoration: InputDecoration(
                      hintText: 'Nombre del producto...',
                      hintStyle: AppTextStyles.body.copyWith(
                        color: AppColors.gray400,
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.dark,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                          color: AppColors.dark,
                          width: 1.2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                          color: AppColors.dark,
                          width: 1.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                          color: AppColors.primaryMain,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Categoría',
                    style: AppTextStyles.smallSemibold.copyWith(
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: provider.categoryNames.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final cat = provider.categoryNames[i];
                        final isSelected = cat == provider.selectedCategory;
                        return GestureDetector(
                          onTap: () => provider.setCategory(cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryMain
                                  : AppColors.white,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryMain
                                    : AppColors.gray300,
                                width: 1.2,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              cat,
                              style: AppTextStyles.extraSmallSemibold.copyWith(
                                color: isSelected
                                    ? AppColors.white
                                    : AppColors.gray600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (provider.userPets.isNotEmpty) ...[
                    Text(
                      'Filtrar por mascota',
                      style: AppTextStyles.smallSemibold.copyWith(
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Muestra productos relacionados con el tipo de tu mascota',
                      style: AppTextStyles.extraSmallSemibold.copyWith(
                        color: AppColors.gray400,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 34,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: provider.userPets.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final pet = provider.userPets[i];
                          final isSelected = provider.selectedPetId == pet.id;
                          return GestureDetector(
                            onTap: () => provider.setPetFilter(
                              isSelected ? null : pet.id,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.secondary
                                    : AppColors.white,
                                border: Border.all(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.secondary
                                      : AppColors.gray300,
                                  width: 1.2,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.pets,
                                    size: 13,
                                    color: isSelected
                                        ? AppColors.white
                                        : AppColors.gray500,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${pet.name}${pet.animalTypeName != null ? ' (${pet.animalTypeName})' : ''}',
                                    style: AppTextStyles.extraSmallSemibold
                                        .copyWith(
                                          color: isSelected
                                              ? AppColors.white
                                              : AppColors.gray600,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Precio máximo',
                        style: AppTextStyles.smallSemibold.copyWith(
                          color: AppColors.dark,
                        ),
                      ),
                      Text(
                        '${provider.maxPrice.toStringAsFixed(0)} €',
                        style: AppTextStyles.smallSemibold.copyWith(
                          color: AppColors.primaryMain,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: provider.maxPrice.clamp(0, 200),
                    min: 0,
                    max: 200,
                    divisions: 40,
                    activeColor: AppColors.primaryMain,
                    inactiveColor: AppColors.gray200,
                    onChanged: provider.setMaxPrice,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: provider.resetFilters,
                      icon: const Icon(
                        Icons.refresh,
                        size: 16,
                        color: AppColors.gray500,
                      ),
                      label: Text(
                        'Limpiar filtros',
                        style: AppTextStyles.smallRegular.copyWith(
                          color: AppColors.gray500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${results.length} resultado${results.length != 1 ? 's' : ''}',
                  style: AppTextStyles.smallSemibold.copyWith(
                    color: AppColors.gray600,
                  ),
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Text(
                        'Sin resultados con estos filtros',
                        style: AppTextStyles.smallRegular.copyWith(
                          color: AppColors.gray400,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => ProductCard(
                        product: results[i],
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.petmarktProduct,
                          arguments: results[i],
                        ),
                        onWishlist: () => provider.toggleWishlist(results[i]),
                        onAddToCart: () => provider.addToCart(results[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
