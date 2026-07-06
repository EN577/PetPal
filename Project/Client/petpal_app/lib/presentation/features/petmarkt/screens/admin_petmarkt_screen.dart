import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/product_category_model.dart';
import 'package:petpal_app/data/models/product_model.dart';
import 'package:petpal_app/data/models/product_review_model.dart';
import 'package:petpal_app/presentation/features/petmarkt/providers/petmarkt_provider.dart';
import 'package:petpal_app/presentation/features/petmarkt/widgets/product_card.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_drawer.dart';
import 'package:petpal_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:petpal_app/presentation/widgets/common/image_picker_widget.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';
 

class AdminPetMarktScreen extends StatefulWidget {
  const AdminPetMarktScreen({super.key});
  @override
  State<AdminPetMarktScreen> createState() => _AdminPetMarktScreenState();
}

class _AdminPetMarktScreenState extends State<AdminPetMarktScreen> {
  @override
  void initState() {
    super.initState();
    final petMarktProvider = context.read<PetMarktProvider>();
    Future.microtask(() => petMarktProvider.loadProductsIfNeeded());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetMarktProvider>();
    final products = provider.filteredProducts;
    final Widget adminProductsBody;

    if (products.isEmpty) {
      adminProductsBody = const Center(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 60),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.storefront_outlined,
                              size: 56,
                              color: AppColors.gray300,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No hay productos.\nPulsa + para añadir.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
    } else {
      adminProductsBody = ListView.separated(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: products.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => ProductCard(
                        product: products[i],
                        isAdmin: true,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.adminPetmarktForm,
                          arguments: products[i],
                        ),
                        onWishlist: () {},
                        onAddToCart: () {},
                      ),
                    );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'PetMarkt'),
      drawer: const AppDrawer(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 4),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.pushNamed(context, AppRoutes.adminPetmarktForm),
        backgroundColor: AppColors.primary300,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: AppColors.dark, size: 30),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'Productos actuales',
                style: AppTextStyles.sectionTitle.copyWith(
                  color: AppColors.dark,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child:
                  provider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryMain,
                      ),
                    )
                  : adminProductsBody 
            ),
          ],
        ),
      ),
    );
  }
}

class AdminProductFormScreen extends StatefulWidget {
  final Product? product;
  const AdminProductFormScreen({super.key, this.product});
  @override
  State<AdminProductFormScreen> createState() => _AdminProductFormScreenState();
}

class _AdminProductFormScreenState extends State<AdminProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;
  String? _selectedCategoryId;
  String? _previewImageUrl;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _priceCtrl = TextEditingController(
      text: p != null ? p.price.toStringAsFixed(2) : '',
    );
    _stockCtrl = TextEditingController(text: p != null ? '${p.stock}' : '0');
    _selectedCategoryId = p?.categoryId;
    _previewImageUrl = p?.image;
    if (isEditing) {
      final petMarktProvider = context.read<PetMarktProvider>();
      Future.microtask(() => petMarktProvider.loadReviews(widget.product!.id),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una categoría'),
          backgroundColor: AppColors.error300,
        ),
      );
      return;
    }
    final provider = context.read<PetMarktProvider>();
    final price = double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0;
    final stock = int.tryParse(_stockCtrl.text.trim()) ?? 0;

    final newProduct = Product(
      id: widget.product?.id ?? '',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: price,
      stock: stock,
      categoryId: _selectedCategoryId!,
      categoryName:
          provider.categories
              .cast<ProductCategory?>()
              .firstWhere(
                (c) => c?.id == _selectedCategoryId,
                orElse: () => null,
              )
              ?.name ??
          '',
      image: _previewImageUrl,
      averageRating: widget.product?.averageRating ?? 0,
      reviewCount: widget.product?.reviewCount ?? 0,
      isWishlisted: widget.product?.isWishlisted ?? false,
    );

    final ok = isEditing
        ? await provider.updateProductById(widget.product!.id, newProduct)
        : await provider.createProduct(newProduct);

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing ? 'Producto actualizado' : 'Producto añadido',
          ),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Error al guardar'),
          backgroundColor: AppColors.error300,
        ),
      );
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: const Text('¿Seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              navigator.pop();
              await context.read<PetMarktProvider>().deleteProduct(
                widget.product!.id,
              );
              navigator.pop();
            },
            child: const Text(
              'Eliminar',
              style: TextStyle(color: AppColors.error300),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetMarktProvider>();
    final List<Review>? reviews = isEditing
        ? provider.reviewsFor(widget.product!.id)
        : <Review>[];
    final bool reviewsLoading = isEditing && reviews == null;
    const String obligatoryField = 'Campo obligatorio';

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PetPalAppBar(
        title: isEditing ? 'Editar Producto' : 'Añadir Producto',
        showBack: true,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('Nombre del producto'),
                _buildField(
                  controller: _nameCtrl,
                  hint: 'Ej: Pienso Premium Adulto',
                  validator: (v) =>
                      (v == null || v.isEmpty) ? obligatoryField : null,
                ),
                const SizedBox(height: 16),
                _buildLabel('Categoría'),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.gray100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCategoryId,
                      isExpanded: true,
                      hint: Text(
                        'Seleccionar categoría',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.gray400,
                        ),
                      ),
                      style: AppTextStyles.body.copyWith(color: AppColors.dark),
                      borderRadius: BorderRadius.circular(12),
                      items: provider.categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCategoryId = v),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildLabel('Precio (€)'),
                _buildField(
                  controller: _priceCtrl,
                  hint: '0.00',
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return obligatoryField;
                    if (double.tryParse(v.replaceAll(',', '.')) == null) {
                      return 'Precio inválido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildLabel('Stock'),
                _buildField(
                  controller: _stockCtrl,
                  hint: '0',
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return obligatoryField;
                    if (int.tryParse(v.trim()) == null) return 'Número entero';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildLabel('Descripción'),
                _buildField(
                  controller: _descCtrl,
                  hint: 'Describe el producto...',
                  maxLines: 4,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? obligatoryField : null,
                ),
                const SizedBox(height: 16),
                _buildLabel('Imagen'),
                ImagePickerWidget(
                  initialUrl: _previewImageUrl,
                  folder: 'products',
                  placeholder: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 36,
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.6),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Añadir imagen',
                        style: AppTextStyles.smallSemibold.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'URL o galería',
                        style: AppTextStyles.smallRegular.copyWith(
                          color: AppColors.gray400,
                        ),
                      ),
                    ],
                  ),
                  onChanged: (url) => setState(() => _previewImageUrl = url),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryMain,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      isEditing ? 'Guardar cambios' : 'Añadir producto',
                      style: AppTextStyles.oneLinerSemibold.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
                if (isEditing) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _confirmDelete,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(
                          color: AppColors.error300,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Eliminar producto',
                        style: AppTextStyles.oneLinerSemibold.copyWith(
                          color: AppColors.error300,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Valoraciones',
                    style: AppTextStyles.sectionInnerTitle.copyWith(
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (reviewsLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: CircularProgressIndicator(
                          color: AppColors.primaryMain,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                  else if (reviews == null || reviews.isEmpty)
                    Text(
                      'Este producto no tiene valoraciones todavía.',
                      style: AppTextStyles.smallRegular.copyWith(
                        color: AppColors.gray400,
                      ),
                    )
                  else
                    ...reviews.map(
                      (r) => _AdminReviewTile(
                        review: r,
                        productId: widget.product!.id,
                      ),
                    ),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: AppTextStyles.sectionInnerTitle.copyWith(color: AppColors.dark),
    ),
  );

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    maxLines: maxLines,
    keyboardType: keyboardType,
    validator: validator,
    style: AppTextStyles.body.copyWith(color: AppColors.dark),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.body.copyWith(color: AppColors.gray400),
      filled: true,
      fillColor: AppColors.gray100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryMain, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error300, width: 1.2),
      ),
    ),
  );
}

class _AdminReviewTile extends StatelessWidget {
  final Review review;
  final String productId;
  const _AdminReviewTile({required this.review, required this.productId});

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
            Row(
              children: [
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
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _confirmDelete(context),
                  child: const Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: AppColors.error300,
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

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar valoración'),
        content: const Text('¿Seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<PetMarktProvider>().deleteReview(
                review.id,
                productId,
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error300),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
