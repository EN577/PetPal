import 'package:flutter/material.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_text_field.dart';

class Register1Screen extends StatelessWidget {
  Register1Screen({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuthProvider>();
    
    return Scaffold(
      body: Center(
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
                  Text('Registre su cuenta',style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,),
                  const SizedBox(height: 8,),
                  Text('Regístrate para disfrutar de todo el mundo animal',style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,),
                  const SizedBox(height: 24),
                  AuthTextField(
                    label: 'Nombre',
                    hint: 'Escribe tu nombre',
                    controller: provider.nameController,
                    validator: provider.validateNameOrLastName,
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    label: 'Apellidos',
                    hint: 'Escribe tus apellidos',
                    controller: provider.lastNameController,
                    validator: provider.validateNameOrLastName,
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    label: 'Correo electrónico',
                    hint: 'Escribe tu email',
                    controller: provider.emailController,
                    validator: provider.validateEmail,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        Navigator.pushNamed(context, AppRoutes.register2);
                      }
                    },
                    child: const Text('Continuar'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Volver'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}