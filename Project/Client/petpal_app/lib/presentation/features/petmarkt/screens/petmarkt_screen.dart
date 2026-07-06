import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/petmarkt/providers/petmarkt_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_drawer.dart';
import 'package:petpal_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';
import '../widgets/product_card.dart';


class PetMarktScreen extends StatefulWidget {
  const PetMarktScreen({super.key});
  @override
  State<PetMarktScreen> createState() => _PetMarktScreenState();
}

class _PetMarktScreenState extends State<PetMarktScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final petMarktProvider = context.read<PetMarktProvider>(); 
    Future.microtask(() {
      if (petMarktProvider.products.isEmpty && !petMarktProvider.isLoading) {
        petMarktProvider.loadAll();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetMarktProvider>();
    final products = provider.filteredProducts;
    final hasFilter = provider.hasActiveFilter;
    final Color filterIconColor = hasFilter
                                    ? AppColors.primaryMain
                                    : AppColors.dark;
    final Widget marketProductsBody;

    if (products.isEmpty) {
      marketProductsBody = Center(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 60),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.storefront_outlined,
                                    size: 56,
                                    color: AppColors.gray300,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No se encontraron productos',
                                    style: AppTextStyles.smallRegular.copyWith(
                                      color: AppColors.gray500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
    } else {
      marketProductsBody = ListView.separated(
                            itemCount: products.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => ProductCard(
                              product: products[i],
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.petmarktProduct,
                                arguments: products[i],
                              ),
                              onWishlist: () =>
                                  provider.toggleWishlist(products[i]),
                              onAddToCart: () async {
                                final ok = await provider.addToCart(
                                  products[i],
                                );
                                if (context.mounted && ok) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${products[i].name} añadido a la cesta',
                                      ),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                }
                              },
                            ),
                          );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: Text('PetMarkt', style: Theme.of(context).textTheme.titleLarge),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.petmarktCart),
              ),
              if (provider.cartItemCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      '${provider.cartItemCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      drawer: const AppDrawer(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 4),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryMain),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Búsqueda',
                    style: AppTextStyles.extraSmallSemibold.copyWith(
                      color: AppColors.dark,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _searchController,
                    onChanged: provider.setSearch,
                    decoration: InputDecoration(
                      hintText: 'Buscar productos...',
                      hintStyle: AppTextStyles.body.copyWith(
                        color: AppColors.gray500,
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.dark,
                        size: 22,
                      ),
                      suffixIcon: GestureDetector(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.petmarktSearch,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                Icons.tune_rounded,
                                color: filterIconColor,
                                size: 22,
                              ),
                              if (hasFilter)
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryMain,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                          color: AppColors.dark,
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                          color: AppColors.dark,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                          color: AppColors.primaryMain,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  if (hasFilter) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (provider.selectedCategory != 'Todos')
                          _FilterChip(
                            label: provider.selectedCategory,
                            onRemove: () => provider.setCategory('Todos'),
                          ),
                        GestureDetector(
                          onTap: provider.resetFilters,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gray100,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.gray300),
                            ),
                            child: Text(
                              'Limpiar todo',
                              style: AppTextStyles.extraSmallSemibold.copyWith(
                                color: AppColors.gray500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _quickAction(
                        context,
                        icon: Icons.favorite_border,
                        label: 'Lista Deseos',
                        count: provider.wishlist.length,
                        route: AppRoutes.petmarktWishlist,
                      ),
                      const SizedBox(width: 12),
                      _quickAction(
                        context,
                        icon: Icons.receipt_long_outlined,
                        label: 'Mis pedidos',
                        count: provider.orders.length,
                        route: AppRoutes.petmarktOrders,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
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
                              horizontal: 14,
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
                  const SizedBox(height: 16),
                  Expanded(
                    child: marketProductsBody
                  ),
                ],
              ),
            ),
    );
  }

  Widget _quickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int count,
    required String route,
  }) => Expanded(
    child: GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.secondary50,
          border: Border.all(color: AppColors.dark, width: 1.2),
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [
            BoxShadow(
              color: AppColors.secondary100,
              offset: Offset(4, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.dark, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.smallSemibold.copyWith(
                  color: AppColors.dark,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryMain,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onRemove;
  // ignore: unused_element_parameter
  const _FilterChip({required this.label, required this.onRemove, this.icon});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onRemove,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryMain, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: AppColors.primaryMain),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: AppTextStyles.extraSmallSemibold.copyWith(
              color: AppColors.primaryMain,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.close, size: 12, color: AppColors.primaryMain),
        ],
      ),
    ),
  );
}
