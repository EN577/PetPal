import 'package:flutter/material.dart';
import 'package:petpal_app/data/models/cart_item_model.dart';
import 'package:petpal_app/presentation/features/petmarkt/providers/petmarkt_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';
import 'package:provider/provider.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/routes/app_routes.dart';


class PetMarktCartScreen extends StatelessWidget {
  const PetMarktCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetMarktProvider>();
    final items = provider.cart;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Mi Cesta', showBack: true),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 56,
                    color: AppColors.gray300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tu cesta está vacía',
                    style: AppTextStyles.smallRegular.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _CartItemCard(item: items[i]),
                  ),
                ),
                _buildSummary(context, provider),
              ],
            ),
    );
  }

  Widget _buildSummary(BuildContext context, PetMarktProvider provider) {
    final shipping = provider.cartTotal > 29 ? 0.0 : 3.99;
    final total = provider.cartTotal + shipping;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: const Border(top: BorderSide(color: AppColors.gray200)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            _row('Subtotal', '${provider.cartTotal.toStringAsFixed(2)} €'),
            const SizedBox(height: 4),
            _row(
              'Envío',
              provider.cartTotal > 29 ? 'Gratis' : '3.99 €',
              valueColor: provider.cartTotal > 29
                  ? Colors.green
                  : AppColors.dark,
            ),
            const Divider(height: 20, color: AppColors.gray200),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: AppTextStyles.sectionInnerTitle.copyWith(
                    color: AppColors.dark,
                  ),
                ),
                Text(
                  '${total.toStringAsFixed(2)} €',
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: AppColors.primaryMain,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.petmarktConfirm),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryMain,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Confirmar pedido',
                  style: AppTextStyles.oneLinerSemibold.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: AppTextStyles.body.copyWith(color: AppColors.gray600)),
      Text(
        value,
        style: AppTextStyles.smallSemibold.copyWith(
          color: valueColor ?? AppColors.dark,
        ),
      ),
    ],
  );
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  const _CartItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PetMarktProvider>();
    final cs = Theme.of(context).colorScheme;
    final product = provider.products.cast<dynamic>().firstWhere(
      (p) => p.id == item.productId,
      orElse: () => null,
    );

    final Widget imgPlaceholder = Container(
      color: cs.secondary.withValues(alpha: 0.15),
      child: const Center(
        child: Icon(Icons.storefront_outlined, size: 28, color: AppColors.dark),
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 4, right: 6, left: 2, top: 2),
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
            SizedBox(
              width: 80,
              child: AppNetworkImage(
                imageUrl: product?.image as String?,
                placeholder: imgPlaceholder,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.productName,
                            style: AppTextStyles.smallSemibold.copyWith(
                              color: AppColors.dark,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => provider.removeFromCart(item.itemId),
                          child: const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(
                              Icons.delete_outline,
                              color: AppColors.gray400,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.unitPrice.toStringAsFixed(2)} €/ud',
                      style: AppTextStyles.smallRegular.copyWith(
                        color: AppColors.gray600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            _QtyButton(
                              icon: Icons.remove,
                              onTap: () => provider.updateQuantity(
                                item.itemId,
                                item.quantity - 1,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                '${item.quantity}',
                                style: AppTextStyles.oneLinerSemibold.copyWith(
                                  color: AppColors.dark,
                                ),
                              ),
                            ),
                            _QtyButton(
                              icon: Icons.add,
                              onTap: () => provider.updateQuantity(
                                item.itemId,
                                item.quantity + 1,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${item.calculatedSubtotal.toStringAsFixed(2)} €',
                          style: AppTextStyles.smallSemibold.copyWith(
                            color: AppColors.dark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.dark, width: 1.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(icon, size: 14, color: AppColors.dark),
    ),
  );
}
