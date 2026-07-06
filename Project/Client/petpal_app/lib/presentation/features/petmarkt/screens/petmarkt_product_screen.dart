import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/product_model.dart';
import 'package:petpal_app/data/models/product_review_model.dart';
import 'package:petpal_app/presentation/features/petmarkt/providers/petmarkt_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';
import 'package:provider/provider.dart';


class PetMarktProductScreen extends StatefulWidget {
  final Product product;
  const PetMarktProductScreen({super.key, required this.product});
  @override
  State<PetMarktProductScreen> createState() => _PetMarktProductScreenState();
}

class _PetMarktProductScreenState extends State<PetMarktProductScreen> {
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    final petMarktProvider = context.read<PetMarktProvider>();
    Future.microtask(() => petMarktProvider.loadReviews(widget.product.id));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetMarktProvider>();

    final product =
        provider.products.cast<Product?>().firstWhere(
          (p) => p?.id == widget.product.id,
          orElse: () => null,
        ) ??
        widget.product;

    final List<Review>? reviews = provider.reviewsFor(product.id);
    final bool reviewsLoading = reviews == null;
    final canReview = provider.hasBoughtProduct(product.id);
    final cs = Theme.of(context).colorScheme;

    final Widget imgPlaceholder = Container(
      color: cs.secondary.withValues(alpha: 0.15),
      child: const Center(
        child: Icon(
          Icons.storefront_outlined,
          size: 72,
          color: AppColors.gray400,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'PetMarkt', showBack: true),
      bottomNavigationBar: _buildBottomBar(context, provider, product),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 260,
                  child: AppNetworkImage(
                    imageUrl: product.image,
                    placeholder: imgPlaceholder,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: () => provider.toggleWishlist(product),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.gray200),
                      ),
                      child: Icon(
                        product.isWishlisted
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: product.isWishlisted
                            ? AppColors.error300
                            : AppColors.gray400,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _chip(
                    product.categoryName,
                    AppColors.secondary50,
                    AppColors.secondary200,
                    AppColors.dark,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: AppTextStyles.sectionTitle.copyWith(
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${product.price.toStringAsFixed(2)} €',
                        style: AppTextStyles.sectionTitle.copyWith(
                          color: AppColors.primaryMain,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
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
                            size: 18,
                            color: AppColors.dark,
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${product.averageRating.toStringAsFixed(1)} (${product.reviewCount})',
                        style: AppTextStyles.smallSemibold.copyWith(
                          color: AppColors.gray500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        product.inStock
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        size: 16,
                        color: product.inStock
                            ? Colors.green
                            : AppColors.error300,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        product.inStock
                            ? 'Stock disponible: ${product.stock} unidades'
                            : 'Sin stock',
                        style: AppTextStyles.extraSmallSemibold.copyWith(
                          color: product.inStock
                              ? Colors.green
                              : AppColors.error300,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.gray200),
                  const SizedBox(height: 16),
                  Text(
                    'Descripción',
                    style: AppTextStyles.sectionInnerTitle.copyWith(
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.gray700,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Valoraciones',
                        style: AppTextStyles.sectionInnerTitle.copyWith(
                          color: AppColors.dark,
                        ),
                      ),
                      if (canReview)
                        TextButton.icon(
                          onPressed: () =>
                              _showReviewDialog(context, provider, product),
                          icon: const Icon(
                            Icons.rate_review_outlined,
                            size: 16,
                          ),
                          label: const Text('Escribir valoración'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primaryMain,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (reviewsLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: CircularProgressIndicator(
                          color: AppColors.primaryMain,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                  else if (reviews.isEmpty)
                    Text(
                      'Todavía no hay valoraciones.',
                      style: AppTextStyles.smallRegular.copyWith(
                        color: AppColors.gray400,
                      ),
                    )
                  else
                    ...reviews.map((r) => _ReviewTile(review: r)),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String l, Color bg, Color border, Color tc) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(l, style: AppTextStyles.extraSmallSemibold.copyWith(color: tc)),
  );

  Widget _buildBottomBar(
    BuildContext context,
    PetMarktProvider provider,
    Product product,
  ) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.gray200, width: 1)),
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.dark, width: 1.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _qtyBtn(Icons.remove, () {
                  if (_qty > 1) setState(() => _qty--);
                }),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '$_qty',
                    style: AppTextStyles.oneLinerSemibold.copyWith(
                      color: AppColors.dark,
                    ),
                  ),
                ),
                _qtyBtn(Icons.add, () {
                  if (_qty < product.stock) setState(() => _qty++);
                }),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: product.inStock
                  ? () async {
                      final ok = await provider.addToCart(
                        product,
                        quantity: _qty,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? '${product.name} (x$_qty) añadido a la cesta'
                                  : (provider.error ?? 'Error al añadir'),
                            ),
                            backgroundColor: ok ? null : AppColors.error300,
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
                    }
                  : null,
              icon: const Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.dark,
              ),
              label: Text(
                product.inStock ? 'Añadir a la cesta' : 'Sin stock',
                style: AppTextStyles.oneLinerSemibold.copyWith(
                  color: AppColors.dark,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: product.inStock
                    ? AppColors.secondary200
                    : AppColors.gray200,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: BorderSide(
                    color: product.inStock ? AppColors.dark : AppColors.gray300,
                    width: 1.2,
                  ),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Icon(icon, size: 16, color: AppColors.dark),
    ),
  );

  void _showReviewDialog(
    BuildContext context,
    PetMarktProvider provider,
    Product product,
  ) {
    int rating = 5;
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Escribir valoración'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (i) => GestureDetector(
                      onTap: () => setState(() => rating = i + 1),
                      child: Icon(
                        i < rating ? Icons.star : Icons.star_border,
                        color: AppColors.dark,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Título de la valoración',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Describe tu experiencia...',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await provider.addReview(
                  product.id,
                  title: titleCtrl.text.trim().isEmpty
                      ? 'Sin título'
                      : titleCtrl.text.trim(),
                  text: descCtrl.text.trim(),
                  rating: rating,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryMain,
              ),
              child: const Text(
                'Publicar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final Review review;
  const _ReviewTile({required this.review});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.gray50,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.gray200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: List.generate(
                5,
                (i) => Icon(
                  i < review.rating ? Icons.star : Icons.star_border,
                  size: 14,
                  color: AppColors.dark,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                  style: AppTextStyles.extraSmallSemibold.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
                Text(
                  review.userFullName,
                  style: AppTextStyles.extraSmallSemibold.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          review.reviewTitle,
          style: AppTextStyles.smallSemibold.copyWith(color: AppColors.dark),
        ),
        if (review.reviewText.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            review.reviewText,
            style: AppTextStyles.smallRegular.copyWith(
              color: AppColors.gray600,
            ),
          ),
        ],
      ],
    ),
  );
}
