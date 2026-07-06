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

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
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
                      Image.asset('assets/images/logo.png', height: 220),
                      const SizedBox(height: 18),
                      Text(
                        'Iniciar Sesión',
                        style: Theme.of(context).textTheme.displayLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Te espera un gran mundo animal dentro',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      AuthTextField(
                        label: 'Correo electrónico',
                        hint: 'Escribe tu email',
                        controller: provider.emailController,
                        validator: provider.validateEmail,
                      ),
                      const SizedBox(height: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Contraseña',
                                  style: Theme.of(context).textTheme.titleMedium),
                              TextButton(
                                onPressed: () => Navigator.pushNamed(
                                    context, AppRoutes.forgotPassword),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  'He olvidado mi contraseña',
                                  style: AppTextStyles.extraSmallSemibold.copyWith(
                                      color: Theme.of(context).colorScheme.primary),
                                ),
                              ),
                            ],
                          ),
                          AuthTextField(
                            label: '',
                            hint: 'Escribe tu contraseña',
                            controller: provider.passwordController,
                            obscure: true,
                            enableVisibilityToggle: true,
                            validator: provider.validatePassword,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Checkbox(
                            value: provider.rememberMe,
                            onChanged: provider.toggleRemember,
                          ),
                          Text('Recordar',
                              style: Theme.of(context).textTheme.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: provider.isLoading
                            ? null
                            : () async {
                                FocusScope.of(context).unfocus();
                                if (_formKey.currentState!.validate()) {
                                  final success = await provider.login();
                                  if (!context.mounted) return;
                                  if (success) {
                                    context.read<PetPalPediaProvider>().loadAll();
                                    context.read<PetsProvider>().loadPets();
                                    Navigator.pushNamedAndRemoveUntil(
                                      context, AppRoutes.home, (route) => false,
                                    );
                                  } else if (provider.errorMessage != null) {
                                    _showError(context, provider.errorMessage!);
                                  }
                                }
                              },
                        child: const Text('Iniciar sesión'),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.register1),
                        child: Text(
                          '¿No tienes cuenta? Regístrate',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.about),
                        child: Text(
                          'Sobre PetPal',
                          style: AppTextStyles.extraSmallSemibold
                              .copyWith(decoration: TextDecoration.underline),
                        ),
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
