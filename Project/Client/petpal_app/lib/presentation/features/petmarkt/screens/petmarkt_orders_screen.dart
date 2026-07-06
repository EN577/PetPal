import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/order_model.dart';
import 'package:petpal_app/presentation/features/petmarkt/providers/petmarkt_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:provider/provider.dart';


class PetMarktOrdersScreen extends StatelessWidget {
  const PetMarktOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetMarktProvider>();
    final orders = provider.orders;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Mis Pedidos', showBack: true),
      body: orders.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    size: 56,
                    color: AppColors.gray300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Todavía no tienes pedidos',
                    style: AppTextStyles.smallRegular.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _OrderCard(
                order: orders[i],
                userOrderNumber: orders.length - i,
              ),
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final int userOrderNumber;

  const _OrderCard({required this.order, required this.userOrderNumber});

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'DELIVERED':
        return Colors.green;
      case 'SHIPPED':
        return Colors.orange;
      case 'PROCESSING':
        return AppColors.primaryMain;
      case 'CANCELLED':
        return AppColors.error300;
      default:
        return AppColors.gray500;
    }
  }

  String _paymentTypeLabel(String type) {
    switch (type.toUpperCase()) {
      case 'CREDIT_CARD':
        return 'Tarjeta de crédito';
      case 'PAYPAL':
        return 'PayPal';
      case 'ONE_TIME':
        return 'Pago único';
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PetMarktProvider>();
    final cs = Theme.of(context).colorScheme;
    final d = order.createdAt;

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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pedido #$userOrderNumber',
                    style: AppTextStyles.smallSemibold.copyWith(
                      color: AppColors.dark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  status: order.statusLabel,
                  color: _statusColor(order.deliveryStatus),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${d.day}/${d.month}/${d.year}',
              style: AppTextStyles.extraSmallSemibold.copyWith(
                color: AppColors.gray500,
              ),
            ),
            const SizedBox(height: 8),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '• ${item.productName} x${item.quantity}',
                  style: AppTextStyles.smallRegular.copyWith(
                    color: AppColors.gray600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _paymentTypeLabel(order.paymentType),
                  style: AppTextStyles.extraSmallSemibold.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
                Text(
                  '${order.totalPrice.toStringAsFixed(2)} €',
                  style: AppTextStyles.smallSemibold.copyWith(
                    color: AppColors.primaryMain,
                  ),
                ),
              ],
            ),
            if (order.deliveryStatus.toUpperCase() == 'DELIVERED')
              ...order.items
                  .where((i) => provider.hasBoughtProduct(i.productId))
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _ActionChip(
                        icon: Icons.star_border,
                        label: 'Valorar: ${item.productName}',
                        color: AppColors.primaryMain,
                        onTap: () => _showRatingDialog(
                          context,
                          provider,
                          item.productId,
                          item.productName,
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  void _showRatingDialog(
    BuildContext context,
    PetMarktProvider provider,
    String productId,
    String productName,
  ) {
    int rating = 5;
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Valorar: $productName'),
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
                final ok = await provider.addReview(
                  productId,
                  title: titleCtrl.text.trim().isEmpty
                      ? 'Sin título'
                      : titleCtrl.text.trim(),
                  text: descCtrl.text.trim(),
                  rating: rating,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? 'Valoración publicada'
                            : (provider.error ?? 'Error al publicar'),
                      ),
                      backgroundColor: ok ? null : AppColors.error300,
                    ),
                  );
                }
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

class _StatusChip extends StatelessWidget {
  final String status;
  final Color color;
  const _StatusChip({required this.status, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color, width: 1),
    ),
    child: Text(
      status,
      style: AppTextStyles.extraSmallSemibold.copyWith(color: color),
    ),
  );
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.extraSmallSemibold.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ),
  );
}
