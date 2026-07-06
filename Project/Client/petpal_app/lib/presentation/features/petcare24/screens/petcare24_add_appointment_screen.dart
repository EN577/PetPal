import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/doctor_model.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';
import 'package:petpal_app/presentation/features/petcare24/providers/petcare24_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:provider/provider.dart';

class PetCareAddAppointmentScreen extends StatefulWidget {
  final VetClinic? preselectedClinic;
  const PetCareAddAppointmentScreen({super.key, this.preselectedClinic});

  @override
  State<PetCareAddAppointmentScreen> createState() =>
      _PetCareAddAppointmentScreenState();
}

class _PetCareAddAppointmentScreenState
    extends State<PetCareAddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _observationCtrl = TextEditingController();

  VetClinic? _selectedClinic;
  Doctor? _selectedDoctor;
  PetModel? _selectedPet;
  DateTime? _date;
  TimeOfDay? _time;

  bool _loadingDoctors = false;
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    _selectedClinic = widget.preselectedClinic;
    _init();
  }

  Future<void> _init() async {
    final provider = context.read<PetCareProvider>();
    if (provider.filteredClinics.isEmpty) {
      await provider.loadAll();
    }

    if (_selectedClinic != null) {
      setState(() => _loadingDoctors = true);
      await provider.loadDoctors(_selectedClinic!.id);
      setState(() => _loadingDoctors = false);
    }
    if (mounted) setState(() => _initializing = false);
  }

  @override
  void dispose() {
    _observationCtrl.dispose();
    super.dispose();
  }

  Future<void> _onClinicChanged(VetClinic? clinic) async {
    setState(() {
      _selectedClinic = clinic;
      _selectedDoctor = null;
      _loadingDoctors = true;
    });
    if (clinic != null) {
      await context.read<PetCareProvider>().loadDoctors(clinic.id);
    }
    setState(() => _loadingDoctors = false);
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 10, minute: 0));
    if (!mounted) return;
    setState(() { _date = date; _time = time; });
  }

  String _fmtDateTime() {
    if (_date == null) return 'Seleccionar';
    final t = _time ?? const TimeOfDay(hour: 10, minute: 0);
    return '${_date!.day}/${_date!.month}/${_date!.year}  '
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  DateTime? get _combinedDateTime {
    if (_date == null) return null;
    final t = _time ?? const TimeOfDay(hour: 10, minute: 0);
    return DateTime(_date!.year, _date!.month, _date!.day, t.hour, t.minute);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.error300, width: 1.2),
      ),
      content: Row(children: [
        const Icon(Icons.warning_amber_rounded,
            color: AppColors.error300, size: 22),
        const SizedBox(width: 10),
        Expanded(
            child: Text(msg,
                style: AppTextStyles.smallSemibold
                    .copyWith(color: AppColors.dark))),
      ]),
      duration: const Duration(seconds: 4),
    ));
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_combinedDateTime == null) {
      _showError('Selecciona fecha y hora de la cita');
      return;
    }
    if (_selectedDoctor == null) {
      _showError('Selecciona un doctor');
      return;
    }

    final provider = context.read<PetCareProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar cita'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _dRow('Hospital:', _selectedClinic?.clinicName ?? ''),
              _dRow('Doctor:', _selectedDoctor!.fullName),
              _dRow('Mascota:', _selectedPet?.name ?? '-'),
              _dRow('Fecha:', _fmtDateTime()),
              if (_observationCtrl.text.isNotEmpty)
                _dRow('Observación:', _observationCtrl.text),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryMain),
            child: const Text('Confirmar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final ok = await provider.bookVisit(
      doctorId: _selectedDoctor!.id,
      petId: _selectedPet?.id ?? '',
      visitDateTime: _combinedDateTime!,
      observation: _observationCtrl.text.trim(),
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cita reservada correctamente')));
      Navigator.pop(context);
    } else {
      _showError(provider.error ?? 'No se pudo reservar la cita');
    }
  }

  Widget _dRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: RichText(
      text: TextSpan(
        style: AppTextStyles.smallRegular.copyWith(color: AppColors.dark),
        children: [
          TextSpan(
              text: '$label ',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          TextSpan(text: value),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetCareProvider>();
    final String doctorDropdownHint = _selectedClinic == null
                          ? 'Primero selecciona un hospital'
                          : 'Seleccionar doctor';

    if (_initializing) {
      return const Scaffold(
        backgroundColor: AppColors.white,
        appBar: PetPalAppBar(title: 'Añadir cita', showBack: true),
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.primaryMain,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Añadir cita', showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Hospital / Clínica'),
              _dropdown(
                value: _selectedClinic,
                hint: 'Seleccionar hospital',
                items: provider.filteredClinics
                    .map((c) =>
                        DropdownMenuItem(value: c, child: Text(c.clinicName)))
                    .toList(),
                onChanged: (v) => _onClinicChanged(v as VetClinic?),
                validator: (v) =>
                    v == null ? 'Selecciona un hospital' : null,
              ),
              const SizedBox(height: 16),
              _label('Doctor'),
              _loadingDoctors
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: CircularProgressIndicator(
                            color: AppColors.primaryMain, strokeWidth: 2),
                      ),
                    )
                  : _dropdown(
                      value: _selectedDoctor,
                      hint: doctorDropdownHint,
                      items: provider.doctors
                          .map((d) => DropdownMenuItem(
                              value: d, child: Text(d.fullName)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedDoctor = v as Doctor?),
                      validator: (v) =>
                          v == null ? 'Selecciona un doctor' : null,
                    ),
              const SizedBox(height: 16),
              _label('Mascota'),
              _dropdown(
                value: _selectedPet,
                hint: 'Seleccionar mascota',
                items: provider.userPets
                    .map((p) =>
                        DropdownMenuItem(value: p, child: Text(p.name)))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _selectedPet = v as PetModel?),
                validator: (v) =>
                    v == null ? 'Selecciona una mascota' : null,
              ),
              const SizedBox(height: 16),
              _label('Fecha y hora'),
              GestureDetector(
                onTap: _pickDateTime,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.gray100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 16, color: AppColors.gray500),
                    const SizedBox(width: 8),
                    Text(
                      _fmtDateTime(),
                      style: AppTextStyles.smallSemibold.copyWith(
                        color: _date == null
                            ? AppColors.gray400
                            : AppColors.dark,
                      ),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              _label('Observaciones'),
              TextFormField(
                controller: _observationCtrl,
                maxLines: 3,
                style: AppTextStyles.body.copyWith(color: AppColors.dark),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Campo obligatorio' : null,
                decoration: InputDecoration(
                  hintText: 'Motivo de la visita, síntomas...',
                  hintStyle:
                      AppTextStyles.body.copyWith(color: AppColors.gray400),
                  filled: true,
                  fillColor: AppColors.gray100,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppColors.primaryMain, width: 1.5)),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: provider.isLoading ? null : _confirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryMain,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: Text('Confirmar cita',
                      style: AppTextStyles.oneLinerSemibold
                          .copyWith(color: AppColors.white)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text,
        style: AppTextStyles.sectionInnerTitle.copyWith(color: AppColors.dark)),
  );

  Widget _dropdown({
    required dynamic value,
    required String hint,
    required List<DropdownMenuItem> items,
    required void Function(dynamic) onChanged,
    required String? Function(dynamic) validator,
  }) {
    return FormField(
      validator: validator,
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.gray100,
              borderRadius: BorderRadius.circular(12),
              border: state.hasError
                  ? Border.all(color: AppColors.error300, width: 1.2)
                  : null,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton(
                value: value,
                isExpanded: true,
                hint: Text(hint,
                    style: AppTextStyles.body
                        .copyWith(color: AppColors.gray400)),
                style: AppTextStyles.body.copyWith(color: AppColors.dark),
                borderRadius: BorderRadius.circular(12),
                items: items,
                onChanged: (v) { onChanged(v); state.didChange(v); },
              ),
            ),
          ),
          if (state.hasError)
            Padding(
              padding: const EdgeInsets.only(left: 14, top: 4),
              child: Text(state.errorText!,
                  style: const TextStyle(
                      color: AppColors.error300, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}
