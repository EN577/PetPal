import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/account/widgets/settings_button_card.dart';
import 'package:petpal_app/presentation/features/auth/providers/auth_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';
import 'package:petpal_app/presentation/widgets/common/image_picker_widget.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';


class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameCtrl;
  late TextEditingController _lastNameCtrl;
  late TextEditingController _emailCtrl;
  String? _profileImageUrl;
  bool _showAvatarPicker = false;
  static const String obligatoryField = 'Campo obligatorio';

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _firstNameCtrl = TextEditingController(text: user?.firstName ?? '');
    _lastNameCtrl  = TextEditingController(text: user?.lastName ?? '');
    _emailCtrl     = TextEditingController(text: user?.email ?? '');
    _profileImageUrl = user?.image;
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    final firstName  = _firstNameCtrl.text.trim();
    final lastName  = _lastNameCtrl.text.trim();
    final email  = _emailCtrl.text.trim();
    final image = _profileImageUrl;

    final noChange = firstName == user.firstName &&
        lastName == user.lastName &&
        email == user.email &&
        image == user.image;

    if (noChange) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No has realizado ningún cambio')));
      return;
    }

    final ok = await auth.updateProfile(
      firstName: firstName != user.firstName ? firstName : null,
      lastName:  lastName != user.lastName  ? lastName : null,
      email:     email != user.email     ? email : null,
      image:     image != user.image    ? image : null,
    );

    if (!mounted) return;
    if (ok) {
      setState(() => _showAvatarPicker = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cambios guardados correctamente')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.errorMessage ?? 'Error al guardar'),
        backgroundColor: AppColors.error300,
      ));
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              navigator.pop;
              await context.read<AuthProvider>().logout();
              navigator.pushNamedAndRemoveUntil(
                AppRoutes.login, (route) => false
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error300),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final isAdmin = auth.isAdmin;
    final displayName = user?.fullName ?? 'Usuario';
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: const PetPalAppBar(title: 'Cuenta', showBack: true),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                Center(
                  child: GestureDetector(
                    onTap: () => setState(
                        () => _showAvatarPicker = !_showAvatarPicker),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: cs.primaryContainer,
                          child: ClipOval(
                            child: _profileImageUrl != null &&
                                    _profileImageUrl!.isNotEmpty
                                ? AppNetworkImage(
                                    imageUrl: _profileImageUrl,
                                    width: 96, height: 96,
                                    placeholder: _avatarInitial(
                                        displayName, cs),
                                  )
                                : _avatarInitial(displayName, cs),
                          ),
                        ),
                        Positioned(
                          bottom: 0, right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: AppColors.primaryMain,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: AppColors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showAvatarPicker) ...[
                  const SizedBox(height: 16),
                  ImagePickerWidget(
                    initialUrl: _profileImageUrl,
                    folder: 'users',
                    height: 120,
                    galleryHintIcon: Icons.person_outline,
                    placeholder: _avatarInitial(displayName, cs),
                    onChanged: (url) => setState(() => _profileImageUrl = url),
                  ),
                ],
                const SizedBox(height: 8),
                Text(displayName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge),
                if (isAdmin) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primaryMain.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('Administrador',
                          style: AppTextStyles.extraSmallSemibold
                              .copyWith(color: AppColors.primaryMain)),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondary50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Datos Personales',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 16),
                        Text('Nombre',
                            style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _firstNameCtrl,
                          validator: (v) => (v == null || v.isEmpty)
                              ? obligatoryField : null,
                          decoration: InputDecoration(
                              hintText: 'Tu nombre',
                              fillColor: Theme.of(context).colorScheme.surface),
                        ),
                        const SizedBox(height: 12),
                        Text('Apellidos',
                            style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _lastNameCtrl,
                          validator: (v) => (v == null || v.isEmpty)
                              ? obligatoryField : null,
                          decoration: InputDecoration(
                              hintText: 'Tus apellidos',
                              fillColor: Theme.of(context).colorScheme.surface),
                        ),
                        const SizedBox(height: 12),
                        Text('Email',
                            style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) return obligatoryField;
                            if (!v.contains('@')) return 'Email no válido';
                            return null;
                          },
                          decoration: InputDecoration(
                              hintText: 'tu@email.com',
                              fillColor: Theme.of(context).colorScheme.surface),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              onPressed: () => Navigator.pushNamed(
                                  context, AppRoutes.resetPassword),
                              child: const Text('Cambiar contraseña'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: auth.isLoading ? null : _saveChanges,
                              child: const Text('Guardar'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SettingsOptionCard(
                  icon: Icons.pets,
                  text: 'Gestionar Mascotas',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.pets),
                ),
                SettingsOptionCard(
                  icon: Icons.logout,
                  text: 'Cerrar Sesión',
                  textColor: AppColors.error300,
                  iconColor: AppColors.error300,
                  onTap: _confirmLogout,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatarInitial(String displayName, ColorScheme cs) => SizedBox(
    width: 96, height: 96,
    child: Center(child: Text(
      displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
      style: AppTextStyles.sectionTitle.copyWith(
          color: AppColors.primaryMain, fontSize: 36),
    )),
  );
}
