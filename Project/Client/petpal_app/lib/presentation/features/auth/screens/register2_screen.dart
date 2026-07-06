import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/account/providers/pets_provider.dart';
import 'package:petpal_app/presentation/features/petpalpedia/providers/petpalpedia_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_loader.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_text_field.dart';

class Register2Screen extends StatelessWidget {
  Register2Screen({super.key});
  final _formKey = GlobalKey<FormState>();

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.error300, width: 1.2),
        ),
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.error300, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.smallSemibold.copyWith(color: AppColors.dark),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      Image.asset('assets/images/logo.png', height: 160),
                      const SizedBox(height: 16),
                      Text(
                        'Continuemos con el registro',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Regístrate para disfrutar de todo el mundo animal',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      AuthTextField(
                        label: 'Contraseña',
                        hint: 'Escribe tu contraseña',
                        controller: provider.passwordController,
                        obscure: true,
                        enableVisibilityToggle: true,
                        validator: provider.validatePassword,
                      ),
                      const SizedBox(height: 16),
                      AuthTextField(
                        label: 'Repite tu contraseña',
                        hint: 'Vuelve a escribir tu contraseña',
                        controller: provider.confirmPasswordController,
                        obscure: true,
                        enableVisibilityToggle: true,
                        validator: provider.validateConfirmPassword,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: provider.isLoading
                            ? null
                            : () async {
                                FocusScope.of(context).unfocus();
                                if (_formKey.currentState!.validate()) {
                                  final success = await provider.register();
                                  if (!context.mounted) return;
                                  if (success) {
                                    context.read<PetPalPediaProvider>().loadAll();
                                    context.read<PetsProvider>().loadPets();
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      AppRoutes.home,
                                      (route) => false,
                                    );
                                  } else if (provider.errorMessage != null) {
                                    _showError(context, provider.errorMessage!);
                                  }
                                }
                              },
                        child: const Text('Registrarse'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: provider.isLoading
                            ? null
                            : () => Navigator.pop(context),
                        child: const Text('Volver'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AppLoader(isVisible: provider.isLoading),
        ],
      ),
    );
  }
}
