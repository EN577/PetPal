import 'package:flutter/material.dart';
import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/presentation/features/pettopia/providers/pettopia_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:provider/provider.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';


class PetTopiaAddAppointmentScreen extends StatefulWidget {
  final Caretaker? preselectedAccommodation;
  final Caretaker? preselectedCaretaker;

  const PetTopiaAddAppointmentScreen({
    super.key,
    this.preselectedAccommodation,
    this.preselectedCaretaker,
  });

  @override
  State<PetTopiaAddAppointmentScreen> createState() =>
      _PetTopiaAddAppointmentScreenState();
}

class _PetTopiaAddAppointmentScreenState
    extends State<PetTopiaAddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();

  int _type = 0;
  Caretaker? _selectedAccommodation;
  Caretaker? _selectedCaretaker;
  PetModel? _selectedPet;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    if (widget.preselectedAccommodation != null) {
      _type = 0;
      _selectedAccommodation = widget.preselectedAccommodation;
    } else if (widget.preselectedCaretaker != null) {
      _type = 1;
      _selectedCaretaker = widget.preselectedCaretaker;
    }
    _init();
  }

  Future<void> _init() async {
    final provider = context.read<PetTopiaProvider>();
    if (provider.filteredCaretakers.isEmpty && !provider.isLoading) {
      await provider.loadAll();
    }
    if (mounted) setState(() => _initializing = false);
  }

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final initial = isStart
        ? now
        : (_startDate ?? now).add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate != null && !_endDate!.isAfter(picked)) _endDate = null;
      } else {
        _endDate = picked;
      }
    });
  }

  String _fmtDate(DateTime? d) =>
      d == null ? 'Seleccionar' : '${d.day}/${d.month}/${d.year}';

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
        Expanded(child: Text(msg,
            style: AppTextStyles.smallSemibold.copyWith(color: AppColors.dark))),
      ]),
      duration: const Duration(seconds: 4),
    ));
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      _showError('Selecciona fechas de entrada y salida');
      return;
    }
    if (_selectedPet == null) {
      _showError('Selecciona una mascota');
      return;
    }

    final provider = context.read<PetTopiaProvider>();
    final selected = _type == 0 ? _selectedAccommodation : _selectedCaretaker;
    if (selected == null) {
      _showError(_type == 0 ? 'Selecciona un alojamiento' : 'Selecciona un cuidador');
      return;
    }

    final confirmed = await _showConfirmDialog(selected);
    if (confirmed != true || !mounted) return;

    final ok = await provider.bookVisit(
      caretakerId: selected.id,
      petId: _selectedPet!.id,
      startDate: _startDate!,
      endDate: _endDate!,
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

  Future<bool?> _showConfirmDialog(Caretaker selected) => showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Confirmar reserva'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _dRow(_type == 0 ? 'Alojamiento:' : 'Cuidador:', selected.fullName),
              _dRow('Mascota:', _selectedPet!.name),
              _dRow('Entrada:', _fmtDate(_startDate)),
              _dRow('Salida:', _fmtDate(_endDate)),
            ],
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

  Widget _dRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: RichText(text: TextSpan(
      style: AppTextStyles.smallRegular.copyWith(color: AppColors.dark),
      children: [
        TextSpan(text: '$label ',
            style: const TextStyle(fontWeight: FontWeight.w700)),
        TextSpan(text: value),
      ],
    )),
  );

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetTopiaProvider>();
    final cs = Theme.of(context).colorScheme;

    if (_initializing) {
      return const Scaffold(
        backgroundColor: AppColors.white,
        appBar: PetPalAppBar(title: 'Añadir cita', showBack: true),
        body: Center(
            child: CircularProgressIndicator(color: AppColors.primaryMain)),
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
              _label('Tipo de reserva'),
              Row(children: [
                Expanded(child: _typeBtn(
                    0, Icons.house_outlined, 'Alojamiento',
                    cs.secondaryContainer, cs.secondary)),
                const SizedBox(width: 12),
                Expanded(child: _typeBtn(
                    1, Icons.person_outline, 'Cuidador',
                    cs.primaryContainer, cs.primary)),
              ]),
              const SizedBox(height: 16),
              _label(_type == 0 ? 'Alojamiento' : 'Cuidador'),
              _dropdown(
                value: _type == 0 ? _selectedAccommodation : _selectedCaretaker,
                hint: _type == 0 ? 'Seleccionar alojamiento' : 'Seleccionar cuidador',
                items: (_type == 0
                    ? provider.filteredAccommodations
                    : provider.filteredCaretakers)
                    .map((c) => DropdownMenuItem<Caretaker>(
                        value: c, child: Text(c.fullName)))
                    .toList(),
                onChanged: (v) => setState(() {
                  if (_type == 0) {
                    _selectedAccommodation = v;
                  } else {
                    _selectedCaretaker = v;
                  }
                }),
                validator: (v) => v == null ? 'Selecciona una opción' : null,
              ),
              const SizedBox(height: 16),
              _label('Mascota'),
              _dropdown(
                value: _selectedPet,
                hint: 'Seleccionar mascota',
                items: provider.userPets
                    .map((p) => DropdownMenuItem<PetModel>(
                        value: p, child: Text(p.name)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedPet = v),
                validator: (v) => v == null ? 'Selecciona una mascota' : null,
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _datePicker(
                    'Fecha entrada', _startDate, () => _pickDate(true))),
                const SizedBox(width: 12),
                Expanded(child: _datePicker(
                    'Fecha salida', _endDate, () => _pickDate(false))),
              ]),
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
                  child: Text('Confirmar reserva',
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

  Widget _typeBtn(int value, IconData icon, String label,
      Color bg, Color border) {
    final isActive = _type == value;
    return GestureDetector(
      onTap: () => setState(() {
        _type = value;
        if (value == 0) {
          _selectedCaretaker = null;
        } else {
          _selectedAccommodation = null;
        }
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isActive ? bg : AppColors.white,
          border: Border.all(color: isActive ? border : AppColors.gray300, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          Icon(icon, color: isActive ? AppColors.dark : AppColors.gray500, size: 22),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.smallSemibold.copyWith(
              color: isActive ? AppColors.dark : AppColors.gray600)),
        ]),
      ),
    );
  }

  Widget _dropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    required String? Function(T?) validator,
  }) {
    return FormField<T>(
      initialValue: value,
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
              child: DropdownButton<T>(
                value: value,
                isExpanded: true,
                hint: Text(hint,
                    style: AppTextStyles.body.copyWith(color: AppColors.gray400)),
                style: AppTextStyles.body.copyWith(color: AppColors.dark),
                borderRadius: BorderRadius.circular(12),
                items: items,
                onChanged: (v) {
                  onChanged(v);
                  state.didChange(v);
                },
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

  Widget _datePicker(String label, DateTime? date, VoidCallback onTap) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label(label),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.gray100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 14, color: AppColors.gray500),
              const SizedBox(width: 6),
              Text(_fmtDate(date),
                  style: AppTextStyles.smallSemibold.copyWith(
                    color: date == null ? AppColors.gray400 : AppColors.dark,
                  )),
            ]),
          ),
        ),
      ]);

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text,
        style: AppTextStyles.sectionInnerTitle.copyWith(color: AppColors.dark)),
  );
}
