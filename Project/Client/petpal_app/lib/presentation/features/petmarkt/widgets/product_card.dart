import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/product_model.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';


class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onWishlist;
  final VoidCallback onAddToCart;
  final bool isAdmin;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onWishlist,
    required this.onAddToCart,
    this.isAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final outOfStock = !product.inStock;

    final Widget imgPlaceholder = Container(
      color: cs.secondary.withValues(alpha: 0.15),
      child: Center(
        child: Icon(
          Icons.storefront_outlined,
          size: 32,
          color: AppColors.dark.withValues(alpha: 0.5),
        ),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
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
                    imageUrl: product.image,
                    placeholder: imgPlaceholder,
                  ),
                  if (outOfStock && !isAdmin)
                    Container(
                      color: Colors.black38,
                      child: Center(
                        child: Text(
                          'Sin stock',
                          style: AppTextStyles.extraSmallSemibold.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  if (!isAdmin)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: onWishlist,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            product.isWishlisted
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 14,
                            color: product.isWishlisted
                                ? Colors.red
                                : AppColors.gray500,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product.name,
                      style: AppTextStyles.smallSemibold.copyWith(
                        color: AppColors.dark,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        ...List.generate(
                          5,
                          (i) {
                            final IconData starIcon;

                            if (i < product.averageRating.floor()) {
                              starIcon = Icons.star;
                            } else if (i < product.averageRating) {
                              starIcon = Icons.star_half;
                            } else {
                              starIcon = Icons.star_border;
                            }
                            return Icon(
                              starIcon,
                              size: 11,
                              color: AppColors.dark,
                            );
                          },
                        ), 
                        const SizedBox(width: 3),
                        Text(
                          '(${product.reviewCount})',
                          style: AppTextStyles.extraSmallSemibold.copyWith(
                            color: AppColors.gray500,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${product.price.toStringAsFixed(2)} €',
                              style: AppTextStyles.smallSemibold.copyWith(
                                color: AppColors.dark,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              outOfStock
                                  ? 'Sin stock'
                                  : 'Stock: ${product.stock}',
                              style: AppTextStyles.extraSmallSemibold.copyWith(
                                color: outOfStock
                                    ? AppColors.error300
                                    : AppColors.gray500,
                              ),
                            ),
                          ],
                        ),
                        if (!isAdmin)
                          GestureDetector(
                            onTap: outOfStock ? null : onAddToCart,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: outOfStock
                                    ? AppColors.gray200
                                    : AppColors.secondary200,
                                border: Border.all(
                                  color: outOfStock
                                      ? AppColors.gray300
                                      : AppColors.dark,
                                  width: 1.2,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.add_shopping_cart,
                                size: 15,
                                color: outOfStock
                                    ? AppColors.gray400
                                    : AppColors.dark,
                              ),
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
