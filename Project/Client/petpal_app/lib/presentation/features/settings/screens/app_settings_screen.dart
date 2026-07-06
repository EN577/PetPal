import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/petmarkt/providers/petmarkt_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/hover_card_button.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';


class AppSettingsScreen extends StatefulWidget {
  final bool isAdmin;
  const AppSettingsScreen({super.key, this.isAdmin = false});
  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  @override
  void initState() {
    super.initState();
    final petMarktProvider = context.read<PetMarktProvider>();
    Future.microtask(() {
      if (petMarktProvider.paymentMethods.isEmpty) {
        petMarktProvider.refreshPaymentMethods();
      }
    });
  }

  Future<void> _confirmDeleteOne(
    PetMarktProvider provider,
    String id,
    String label,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar método de pago'),
        content: Text('¿Eliminar "$label"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error300),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final success = await provider.deletePaymentMethod(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Método de pago eliminado'
                  : (provider.error ?? 'Error al eliminar'),
            ),
            backgroundColor: success ? null : AppColors.error300,
          ),
        );
      }
    }
  }

  Future<void> _confirmDeleteAll(PetMarktProvider provider) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar todos los métodos de pago'),
        content: const Text(
          '¿Seguro? Se eliminarán todos los métodos guardados. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error300),
            child: const Text('Eliminar todos'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final success = await provider.deleteAllPaymentMethods();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Métodos de pago eliminados'
                  : (provider.error ?? 'Error al eliminar'),
            ),
            backgroundColor: success ? null : AppColors.error300,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetMarktProvider>();
    final methods = provider.paymentMethods;

    return Scaffold(
      appBar: const PetPalAppBar(title: 'Aplicación', showBack: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            HoverCardButton(
              icon: Icons.person_outline,
              text: 'Configurar cuenta',
              onTap: () => Navigator.pushNamed(context, AppRoutes.account),
            ),
            const SizedBox(height: 16),
            _sectionCard(
              context,
              title: 'Métodos de pago guardados',
              trailing: methods.isNotEmpty
                  ? TextButton.icon(
                      onPressed: () => _confirmDeleteAll(provider),
                      icon: const Icon(
                        Icons.delete_sweep_outlined,
                        size: 16,
                        color: AppColors.error300,
                      ),
                      label: Text(
                        'Eliminar todos',
                        style: AppTextStyles.extraSmallSemibold.copyWith(
                          color: AppColors.error300,
                        ),
                      ),
                    )
                  : null,
              child: methods.isEmpty
                  ? Text(
                      'No tienes métodos de pago guardados.\n'
                      'Se guardan al hacer un pedido marcando "Guardar para futuras compras".',
                      style: AppTextStyles.smallRegular.copyWith(
                        color: AppColors.gray500,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...methods.map(
                          (m) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.gray200),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  m.type.toUpperCase() == 'PAYPAL'
                                      ? Icons.account_balance_wallet_outlined
                                      : Icons.credit_card,
                                  size: 20,
                                  color: AppColors.gray500,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    m.displayLabel,
                                    style: AppTextStyles.smallSemibold.copyWith(
                                      color: AppColors.dark,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _confirmDeleteOne(
                                    provider,
                                    m.id,
                                    m.displayLabel,
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.only(left: 8),
                                    child: Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: AppColors.error300,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Los métodos de pago se guardan al realizar pedidos.',
                          style: AppTextStyles.extraSmallSemibold.copyWith(
                            color: AppColors.gray400,
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            _sectionCard(
              context,
              title: 'Preferencias',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Checkbox(value: false, onChanged: (_) {}),
                      Text(
                        'Tema oscuro',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    hint: const Text('Tipo notificaciones'),
                    items: ['Todas', 'Solo importantes']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (_) {},
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.gray100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.isAdmin) ...[
              const SizedBox(height: 16),
              _sectionCard(
                context,
                title: 'Modo Admin',
                child: Row(
                  children: [
                    Checkbox(value: false, onChanged: (_) {}),
                    Text(
                      'Habilitar modo Administrador',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionCard(
    BuildContext context, {
    required String title,
    required Widget child,
    Widget? trailing,
  }) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.secondary50,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            if (trailing != null) trailing,
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}
