import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/presentation/features/pettopia/providers/pettopia_provider.dart';
import 'package:petpal_app/presentation/features/pettopia/widgets/accommodation_card.dart';
import 'package:petpal_app/presentation/features/pettopia/widgets/caretaker_card.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_drawer.dart';
import 'package:petpal_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:petpal_app/presentation/widgets/common/image_picker_widget.dart';
import 'package:provider/provider.dart';


class AdminPetTopiaScreen extends StatefulWidget {
  const AdminPetTopiaScreen({super.key});
  @override
  State<AdminPetTopiaScreen> createState() => _AdminPetTopiaScreenState();
}

class _AdminPetTopiaScreenState extends State<AdminPetTopiaScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    final petTopiaProvider = context.read<PetTopiaProvider>();
    Future.microtask(() {
      if (petTopiaProvider.caretakers.isEmpty && !petTopiaProvider.isLoading) {
        petTopiaProvider.loadAll();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetTopiaProvider>();
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'PetTopía'),
      drawer: const AppDrawer(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 3),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, provider, null),
        backgroundColor: AppColors.primary300,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: AppColors.dark, size: 30),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _tabBtn(
                    value: 0,
                    icon: Icons.house_outlined,
                    label: 'Alojamientos',
                    activeBg: cs.secondaryContainer,
                    activeBorder: cs.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _tabBtn(
                    value: 1,
                    icon: Icons.person_outline,
                    label: 'Cuidadores',
                    activeBg: cs.primaryContainer,
                    activeBorder: cs.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                _tab == 0 ? 'Alojamientos' : 'Cuidadores',
                style: AppTextStyles.sectionTitle.copyWith(
                  color: AppColors.dark,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _tab == 0
                  ? _buildList(context, provider, isAcc: true)
                  : _buildList(context, provider, isAcc: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    PetTopiaProvider provider, {
    required bool isAcc,
  }) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryMain),
      );
    }
    final list = isAcc ? provider.accommodations : provider.caretakers;
    if (list.isEmpty) {
      return _empty(
        isAcc
            ? 'No hay alojamientos.\nPulsa + para añadir.'
            : 'No hay cuidadores.\nPulsa + para añadir.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => isAcc
          ? AccommodationCard(
              accommodation: list[i],
              onTap: () => _openForm(context, provider, list[i]),
            )
          : CaretakerCard(
              caretaker: list[i],
              onTap: () => _openForm(context, provider, list[i]),
            ),
    );
  }

  void _openForm(
    BuildContext context,
    PetTopiaProvider provider,
    Caretaker? item,
  ) {
    final defaultTypeId = _tab == 0
        ? kTypeAccommodationId.toString()
        : kTypePersonId.toString();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: AdminCaretakerFormScreen(
            caretaker: item,
            defaultTypeId: defaultTypeId,
          ),
        ),
      ),
    );
  }

  Widget _tabBtn({
    required int value,
    required IconData icon,
    required String label,
    required Color activeBg,
    required Color activeBorder,
  }) {
    final isActive = _tab == value;
    return GestureDetector(
      onTap: () => setState(() => _tab = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? activeBg : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? activeBorder : AppColors.gray300,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.dark, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.smallSemibold.copyWith(
                color: AppColors.dark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(String text) => Center(
    child: Padding(
      padding: const EdgeInsets.only(bottom: 60),
      child: Text(
        text,
        style: AppTextStyles.smallRegular.copyWith(color: AppColors.gray500),
        textAlign: TextAlign.center,
      ),
    ),
  );
}

class AdminCaretakerFormScreen extends StatefulWidget {
  final Caretaker? caretaker;
  final String defaultTypeId;
  const AdminCaretakerFormScreen({
    super.key,
    this.caretaker,
    required this.defaultTypeId,
  });
  @override
  State<AdminCaretakerFormScreen> createState() => _AdminCaretakerFormState();
}

class _AdminCaretakerFormState extends State<AdminCaretakerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl,
      _lastNameCtrl,
      _titleCtrl,
      _addressCtrl,
      _phoneCtrl,
      _emailCtrl,
      _descCtrl;
  late String _typeId;
  String? _previewUrl;

  bool get isEditing => widget.caretaker != null;
  bool get isAccommodation => _typeId == kTypeAccommodationId.toString();

  @override
  void initState() {
    super.initState();
    final c = widget.caretaker;
    _firstNameCtrl = TextEditingController(text: c?.firstName ?? '');
    _lastNameCtrl = TextEditingController(text: c?.lastName ?? '');
    _titleCtrl = TextEditingController(text: c?.caretakerTitle ?? '');
    _addressCtrl = TextEditingController(text: c?.address ?? '');
    _phoneCtrl = TextEditingController(text: c?.phoneNumber ?? '');
    _emailCtrl = TextEditingController(text: c?.email ?? '');
    _descCtrl = TextEditingController(text: c?.description ?? '');
    _typeId = c?.typeId.isNotEmpty == true ? c!.typeId : widget.defaultTypeId;
    _previewUrl = c?.image;
  }

  @override
  void dispose() {
    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _titleCtrl,
      _addressCtrl,
      _phoneCtrl,
      _emailCtrl,
      _descCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<PetTopiaProvider>();
    final caretaker = Caretaker(
      id: widget.caretaker?.id ?? '',
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      caretakerTitle: _titleCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      phoneNumber: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      typeId: _typeId,
      typeName: '',
      image: _previewUrl,
    );
    final ok = isEditing
        ? await provider.updateCaretaker(widget.caretaker!.id, caretaker)
        : await provider.createCaretaker(caretaker);
    if (!mounted) return;
    if (ok) {
      final String typeText = isAccommodation ? 'Alojamiento' : 'Cuidador';
      final String actionText = isEditing ? 'actualizado' : 'añadido';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$typeText $actionText'),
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
        title: Text('Eliminar ${isAccommodation ? 'alojamiento' : 'cuidador'}'),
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
              await context.read<PetTopiaProvider>().deleteCaretaker(
                widget.caretaker!.id,
              );
              navigator.pop();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error300),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetTopiaProvider>();
    final String typeText = isAccommodation ? 'Alojamiento' : 'Cuidador';
    final String actionText = isEditing ? 'Editar' : 'Añadir';
    final title = ('$actionText $typeText');
    final String buttonText = isEditing 
        ? 'Guardar cambios' 
        : 'Añadir ${isAccommodation ? 'alojamiento' : 'cuidador'}';
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PetPalAppBar(title: title, showBack: true),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isEditing) ...[
                      _label('Tipo'),
                      Row(
                        children: [
                          Expanded(
                            child: _typeBtn(
                              kTypeAccommodationId.toString(),
                              Icons.house_outlined,
                              'Alojamiento',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _typeBtn(
                              kTypePersonId.toString(),
                              Icons.person_outline,
                              'Cuidador',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    _field(
                      'Nombre',
                      _firstNameCtrl,
                      isAccommodation ? 'Ej: Piti' : 'Ej: Laura',
                    ),
                    _field(
                      isAccommodation ? 'Establecimiento' : 'Apellido',
                      _lastNameCtrl,
                      isAccommodation
                          ? 'Ej: Hotel Mascotas...'
                          : 'Ej: Martínez',
                    ),
                    _field(
                      'Título / Especialidad',
                      _titleCtrl,
                      isAccommodation
                          ? 'Ej: Luxury Pet Hotel'
                          : 'Ej: Full-Time Pet Sitter',
                    ),
                    _field(
                      'Dirección',
                      _addressCtrl,
                      'Ej: Gran Vía 100, Madrid',
                    ),
                    _field(
                      'Teléfono',
                      _phoneCtrl,
                      '+34 6XX XXX XXX',
                      keyboardType: TextInputType.phone,
                    ),
                    _field(
                      'Email',
                      _emailCtrl,
                      isAccommodation ? 'info@hotel.es' : 'cuidador@email.es',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    _field(
                      'Descripción',
                      _descCtrl,
                      isAccommodation
                          ? 'Describe el alojamiento...'
                          : 'Describe al cuidador...',
                      maxLines: 4,
                      required: false,
                    ),
                    _label('Imagen'),
                    ImagePickerWidget(
                      initialUrl: _previewUrl,
                      folder: 'caretakers',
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
                        ],
                      ),
                      onChanged: (url) => setState(() => _previewUrl = url),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: provider.isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryMain,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        buttonText,
                        style: AppTextStyles.oneLinerSemibold.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                  if (isEditing) ...[
                    const SizedBox(height: 10),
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
                          'Eliminar ${isAccommodation ? 'alojamiento' : 'cuidador'}',
                          style: AppTextStyles.oneLinerSemibold.copyWith(
                            color: AppColors.error300,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeBtn(String value, IconData icon, String label) {
    final isActive = _typeId == value;
    final cs = Theme.of(context).colorScheme;
    final Color backgroundColor;
    final Color borderColor;

    if (isActive) {
      if (value == kTypeAccommodationId.toString()) {
        backgroundColor = cs.secondaryContainer;
        borderColor = cs.secondary;
      } else {
        backgroundColor = cs.primaryContainer;
        borderColor = cs.primary;
      }
    } else {
      backgroundColor = AppColors.white;
      borderColor = AppColors.gray300;
    } 
    return GestureDetector(
      onTap: () => setState(() => _typeId = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: AppColors.dark),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.smallSemibold.copyWith(
                color: AppColors.dark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6, top: 4),
    child: Text(
      text,
      style: AppTextStyles.sectionInnerTitle.copyWith(color: AppColors.dark),
    ),
  );

  Widget _field(
    String label,
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool required = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: required
              ? (v) => (v == null || v.isEmpty) ? 'Campo obligatorio' : null
              : null,
          style: AppTextStyles.body.copyWith(color: AppColors.dark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.body.copyWith(color: AppColors.gray400),
            filled: true,
            fillColor: AppColors.gray100,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primaryMain,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
