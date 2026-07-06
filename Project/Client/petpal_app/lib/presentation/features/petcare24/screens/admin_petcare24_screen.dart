import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/doctor_model.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';
import 'package:petpal_app/presentation/features/petcare24/providers/petcare24_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_drawer.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';
import 'package:petpal_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:petpal_app/presentation/widgets/common/image_picker_widget.dart';
import 'package:provider/provider.dart';


class AdminPetCareScreen extends StatefulWidget {
  const AdminPetCareScreen({super.key});
  @override
  State<AdminPetCareScreen> createState() => _AdminPetCareScreenState();
}

class _AdminPetCareScreenState extends State<AdminPetCareScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    final petCareProvider = context.read<PetCareProvider>();
    Future.microtask(() {
      petCareProvider.loadAdminClinics();
      petCareProvider.loadAllDoctors();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetCareProvider>();
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'PetCare24'),
      drawer: const AppDrawer(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tab == 0
            ? _openClinicForm(context, provider, null)
            : _openDoctorForm(context, provider, null),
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
                    icon: Icons.local_hospital_outlined,
                    label: 'Hospitales',
                    activeBg: cs.secondaryContainer,
                    activeBorder: cs.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _tabBtn(
                    value: 1,
                    icon: Icons.person_outline,
                    label: 'Doctores',
                    activeBg: cs.primaryContainer,
                    activeBorder: cs.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                _tab == 0 ? 'Hospitales y Clínicas' : 'Doctores',
                style: AppTextStyles.sectionTitle.copyWith(
                  color: AppColors.dark,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _tab == 0
                  ? _buildHospitals(context, provider)
                  : _buildDoctors(context, provider),
            ),
          ],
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

  Widget _buildHospitals(BuildContext context, PetCareProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryMain),
      );
    }
    final list = provider.filteredClinics;
    if (list.isEmpty) return _empty('No hay clínicas.\nPulsa + para añadir.');
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _ClinicAdminCard(
        clinic: list[i],
        onTap: () => _openClinicForm(context, provider, list[i]),
      ),
    );
  }

  Widget _buildDoctors(BuildContext context, PetCareProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryMain),
      );
    }
    final doctors = provider.doctors;
    if (doctors.isEmpty) {
      return _empty('No hay doctores.\nPulsa + para añadir.');
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: doctors.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final clinicName =
            provider.filteredClinics
                .cast<VetClinic?>()
                .firstWhere(
                  (c) => c?.id == doctors[i].clinicId,
                  orElse: () => null,
                )
                ?.clinicName ??
            '';
        return _DoctorAdminCard(
          doctor: doctors[i],
          clinicName: clinicName,
          onTap: () => _openDoctorForm(context, provider, doctors[i]),
        );
      },
    );
  }

  void _openClinicForm(
    BuildContext ctx,
    PetCareProvider provider,
    VetClinic? clinic,
  ) {
    Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: AdminClinicFormScreen(clinic: clinic),
        ),
      ),
    );
  }

  void _openDoctorForm(
    BuildContext ctx,
    PetCareProvider provider,
    Doctor? doctor,
  ) {
    Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: AdminDoctorFormScreen(doctor: doctor),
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

class _ClinicAdminCard extends StatelessWidget {
  final VetClinic clinic;
  final VoidCallback onTap;
  const _ClinicAdminCard({required this.clinic, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2, right: 6, left: 2, top: 2),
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
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 90,
                child: AppNetworkImage(
                  imageUrl: clinic.coverImage,
                  placeholder: Container(
                    color: cs.secondary.withValues(alpha: 0.15),
                    child: const Center(
                      child: Icon(
                        Icons.local_hospital_outlined,
                        size: 32,
                        color: AppColors.dark,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        clinic.clinicName,
                        style: AppTextStyles.smallSemibold.copyWith(
                          color: AppColors.dark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      _row(
                        Icons.location_on_outlined,
                        '${clinic.address}, ${clinic.city}',
                      ),
                      const SizedBox(height: 2),
                      _row(Icons.phone_outlined, clinic.phoneNumber),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Icon(Icons.chevron_right, color: AppColors.gray400),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 12, color: AppColors.gray500),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          text,
          style: AppTextStyles.extraSmallSemibold.copyWith(
            color: AppColors.dark,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

class _DoctorAdminCard extends StatelessWidget {
  final Doctor doctor;
  final String clinicName;
  final VoidCallback onTap;
  const _DoctorAdminCard({
    required this.doctor,
    required this.clinicName,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2, right: 6, left: 2, top: 2),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: cs.primary.withValues(alpha: 0.18),
              offset: const Offset(4, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.person_outline,
                    size: 22,
                    color: AppColors.dark,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.fullName,
                      style: AppTextStyles.smallSemibold.copyWith(
                        color: AppColors.dark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (clinicName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.local_hospital_outlined,
                            size: 12,
                            color: AppColors.gray500,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              clinicName,
                              style: AppTextStyles.extraSmallSemibold.copyWith(
                                color: AppColors.gray600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.gray400),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminClinicFormScreen extends StatefulWidget {
  final VetClinic? clinic;
  const AdminClinicFormScreen({super.key, this.clinic});
  @override
  State<AdminClinicFormScreen> createState() => _AdminClinicFormScreenState();
}

class _AdminClinicFormScreenState extends State<AdminClinicFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl,
      _addressCtrl,
      _cityCtrl,
      _phoneCtrl,
      _emailCtrl;
  String? _previewUrl;
  bool get isEditing => widget.clinic != null;

  @override
  void initState() {
    super.initState();
    final c = widget.clinic;
    _nameCtrl = TextEditingController(text: c?.clinicName ?? '');
    _addressCtrl = TextEditingController(text: c?.address ?? '');
    _cityCtrl = TextEditingController(text: c?.city ?? '');
    _phoneCtrl = TextEditingController(text: c?.phoneNumber ?? '');
    _emailCtrl = TextEditingController(text: c?.email ?? '');
    _previewUrl = c?.coverImage;
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _addressCtrl,
      _cityCtrl,
      _phoneCtrl,
      _emailCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<PetCareProvider>();
    final clinic = VetClinic(
      id: widget.clinic?.id ?? '',
      clinicName: _nameCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      phoneNumber: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      coverImage: _previewUrl,
    );
    final ok = isEditing
        ? await provider.updateClinic(widget.clinic!.id, clinic)
        : await provider.createClinic(clinic);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Clínica actualizada' : 'Clínica añadida'),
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
        title: const Text('Eliminar clínica'),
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
              await context.read<PetCareProvider>().deleteClinic(
                widget.clinic!.id,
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
    context.watch<PetCareProvider>();
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PetPalAppBar(
        title: isEditing ? 'Editar Clínica' : 'Añadir Clínica',
        showBack: true,
      ),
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
                    _field('Nombre', _nameCtrl, 'Ej: Medivet Madrid'),
                    _field('Dirección', _addressCtrl, 'Calle...'),
                    _field('Ciudad', _cityCtrl, 'Ej: Madrid'),
                    _field(
                      'Teléfono',
                      _phoneCtrl,
                      '+34 910...',
                      keyboardType: TextInputType.phone,
                    ),
                    _field(
                      'Email',
                      _emailCtrl,
                      'info@clinica.es',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    _label('Imagen'),
                    ImagePickerWidget(
                      initialUrl: _previewUrl,
                      folder: 'clinics',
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
                        isEditing ? 'Guardar cambios' : 'Añadir clínica',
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
                          'Eliminar clínica',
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

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6, top: 6),
    child: Text(
      text,
      style: AppTextStyles.sectionInnerTitle.copyWith(color: AppColors.dark),
    ),
  );

  Widget _field(
    String label,
    TextEditingController ctrl,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        TextFormField(
          controller: ctrl,
          keyboardType: keyboardType,
          validator: (v) =>
              (v == null || v.isEmpty) ? 'Campo obligatorio' : null,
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

class AdminDoctorFormScreen extends StatefulWidget {
  final Doctor? doctor;
  const AdminDoctorFormScreen({super.key, this.doctor});
  @override
  State<AdminDoctorFormScreen> createState() => _AdminDoctorFormScreenState();
}

class _AdminDoctorFormScreenState extends State<AdminDoctorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl, _lastNameCtrl;
  String? _selectedClinicId;
  bool get isEditing => widget.doctor != null;

  @override
  void initState() {
    super.initState();
    _firstNameCtrl = TextEditingController(
      text: widget.doctor?.firstName ?? '',
    );
    _lastNameCtrl = TextEditingController(text: widget.doctor?.lastName ?? '');
    _selectedClinicId = widget.doctor?.clinicId;
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClinicId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una clínica'),
          backgroundColor: AppColors.error300,
        ),
      );
      return;
    }
    final provider = context.read<PetCareProvider>();
    final doctor = Doctor(
      id: widget.doctor?.id ?? '',
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      clinicId: _selectedClinicId!,
    );
    final ok = isEditing
        ? await provider.updateDoctor(widget.doctor!.id, doctor)
        : await provider.createDoctor(doctor);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Doctor actualizado' : 'Doctor añadido'),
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
        title: const Text('Eliminar doctor'),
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
              await context.read<PetCareProvider>().deleteDoctor(
                widget.doctor!.id,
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
    final provider = context.watch<PetCareProvider>();
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PetPalAppBar(
        title: isEditing ? 'Editar Doctor' : 'Añadir Doctor',
        showBack: true,
      ),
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
                    _field('Nombre', _firstNameCtrl, 'Ej: Carlos'),
                    _field('Apellido', _lastNameCtrl, 'Ej: García López'),
                    _label('Clínica asignada'),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.gray100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedClinicId,
                          isExpanded: true,
                          hint: Text(
                            'Seleccionar clínica',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.gray400,
                            ),
                          ),
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.dark,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          items: provider.filteredClinics
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(
                                    c.clinicName,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedClinicId = v),
                        ),
                      ),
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
                        isEditing ? 'Guardar cambios' : 'Añadir doctor',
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
                          'Eliminar doctor',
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

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6, top: 4),
    child: Text(
      text,
      style: AppTextStyles.sectionInnerTitle.copyWith(color: AppColors.dark),
    ),
  );

  Widget _field(String label, TextEditingController ctrl, String hint) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(label),
            TextFormField(
              controller: ctrl,
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Campo obligatorio' : null,
              style: AppTextStyles.body.copyWith(color: AppColors.dark),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.gray400,
                ),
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
