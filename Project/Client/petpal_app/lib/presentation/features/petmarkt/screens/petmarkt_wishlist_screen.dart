import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/petmarkt/providers/petmarkt_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:provider/provider.dart';
import '../widgets/product_card.dart';
import 'petmarkt_product_screen.dart';


class PetMarktWishlistScreen extends StatelessWidget {
  const PetMarktWishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetMarktProvider>();
    final wishlist = provider.wishlist;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Lista de Deseos', showBack: true),
      body: wishlist.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.favorite_border,
                    size: 56,
                    color: AppColors.gray300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tu lista de deseos está vacía',
                    style: AppTextStyles.smallRegular.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              itemCount: wishlist.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => ProductCard(
                product: wishlist[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider.value(
                      value: provider,
                      child: PetMarktProductScreen(product: wishlist[i]),
                    ),
                  ),
                ),
                onWishlist: () => provider.toggleWishlist(wishlist[i]),
                onAddToCart: wishlist[i].inStock
                    ? () => provider.addToCart(wishlist[i])
                    : () {},
              ),
            ),
    );
  }
}
