import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/animal_models.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/presentation/features/account/providers/pets_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';
import 'package:petpal_app/presentation/widgets/common/image_picker_widget.dart';
import 'package:provider/provider.dart';


class PetDetailScreen extends StatefulWidget {
  const PetDetailScreen({super.key});

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  DateTime? _dateOfBirth;
  PetModel? _pet;
  bool _isInit = false;
  String? _imageUrl;
  List<AnimalKingdom> _kingdoms = [];
  List<AnimalType> _animalTypes = [];
  List<Breed> _breeds = [];
  String? _selectedKingdomId;
  String? _selectedTypeId;
  String? _selectedBreedId;
  bool _initializing = true;
  bool _loadingTypes = false;
  bool _loadingBreeds = false;
  static const String newPet = 'Nueva mascota';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      _pet = ModalRoute.of(context)?.settings.arguments as PetModel?;
      _nameCtrl = TextEditingController(text: _pet?.name ?? '');
      _dateOfBirth = _pet?.dateOfBirth;
      _selectedBreedId = _pet?.breedId;
      _imageUrl = _pet?.image;
      _isInit = true;
      _loadInitialData();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final provider = context.read<PetsProvider>();
    try {
      final kingdoms = await provider.repository.getKingdoms();
      if (!mounted) return;
      if (_pet?.breedId != null && kingdoms.isNotEmpty) {
        await _preloadForEdit(provider, kingdoms);
      } else {
        setState(() {
          _kingdoms = kingdoms;
          _initializing = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _initializing = false);
    }
  }

  Future<void> _preloadForEdit(
    PetsProvider provider,
    List<AnimalKingdom> kingdoms,
  ) async {
    try {
      final allTypes = await provider.repository.getAnimalTypes();
      for (final type in allTypes) {
        final breeds = await provider.repository.getBreeds(
          animalTypeId: type.id,
        );
        if (breeds.any((b) => b.id == _pet!.breedId)) {
          final kingdom = kingdoms.cast<AnimalKingdom?>().firstWhere(
            (k) => k?.id == type.kingdomId,
            orElse: () => null,
          );
          if (kingdom != null) {
            final typesForKingdom = await provider.repository.getAnimalTypes(
              kingdomId: kingdom.id,
            );
            if (mounted) {
              setState(() {
                _kingdoms = kingdoms;
                _selectedKingdomId = kingdom.id;
                _animalTypes = typesForKingdom;
                _selectedTypeId = type.id;
                _breeds = breeds;
                _initializing = false;
              });
            }
          }
          return;
        }
      }
      if (mounted) {
        setState(() {
          _kingdoms = kingdoms;
          _initializing = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _initializing = false);
    }
  }

  Future<void> _onKingdomChanged(String? kingdomId) async {
    setState(() {
      _selectedKingdomId = kingdomId;
      _selectedTypeId = null;
      _selectedBreedId = null;
      _animalTypes = [];
      _breeds = [];
      _loadingTypes = true;
    });
    if (kingdomId == null) {
      setState(() => _loadingTypes = false);
      return;
    }
    try {
      final types = await context
          .read<PetsProvider>()
          .repository
          .getAnimalTypes(kingdomId: kingdomId);
      if (mounted) {
        setState(() {
          _animalTypes = types;
          _loadingTypes = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingTypes = false);
    }
  }

  Future<void> _onTypeChanged(String? typeId) async {
    setState(() {
      _selectedTypeId = typeId;
      _selectedBreedId = null;
      _breeds = [];
      _loadingBreeds = true;
    });
    if (typeId == null) {
      setState(() => _loadingBreeds = false);
      return;
    }
    try {
      final breeds = await context.read<PetsProvider>().repository.getBreeds(
        animalTypeId: typeId,
      );
      if (mounted) {
        setState(() {
          _breeds = breeds;
          _loadingBreeds = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingBreeds = false);
    }
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? now.subtract(const Duration(days: 365)),
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  void _showError(String message) {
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
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.error300,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.smallSemibold.copyWith(
                  color: AppColors.dark,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<PetsProvider>();
    final pet = PetModel(
      id: _pet?.id ?? '',
      name: _nameCtrl.text.trim(),
      dateOfBirth: _dateOfBirth,
      breedId: _selectedBreedId,
      image: _imageUrl,
    );
    bool ok;
    if (_pet == null) {
      ok = await provider.createPet(pet);
    } else {
      ok = await provider.updatePet(_pet!.id, pet);
    }
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _pet == null
                ? 'Mascota añadida correctamente'
                : 'Cambios guardados correctamente',
          ),
        ),
      );
      Navigator.pop(context);
    } else {
      final raw = provider.error ?? '';
      if (raw.contains('401') || raw.contains('403')) {
        _showError('Sesión expirada. Vuelve a iniciar sesión.');
      } else if (raw.contains('SocketException') ||
          raw.contains('Connection')) {
        _showError('Sin conexión con el servidor.');
      } else {
        _showError('No se pudo guardar la mascota. Inténtalo de nuevo.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetsProvider>();
    final isCreating = _pet == null;
    final cs = Theme.of(context).colorScheme;

    if (_initializing) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: PetPalAppBar(
          title: isCreating ? newPet : 'Editar mascota',
          showBack: true,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primaryMain),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PetPalAppBar(
        title: isCreating ? newPet : 'Editar mascota',
        showBack: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _showPetImageSheet(cs),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        AppNetworkImage(
                          imageUrl: _imageUrl,
                          width: 80,
                          height: 80,
                          placeholder: const Center(
                            child: Icon(
                              Icons.pets,
                              size: 36,
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryMain,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _nameCtrl.text.isEmpty ? newPet : _nameCtrl.text,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Text(
                    'Nombre',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameCtrl,
                    onChanged: (_) => setState(() {}),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Campo obligatorio' : null,
                    decoration: _inputDeco('Nombre de la mascota'),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Fecha de nacimiento',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gray100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: AppColors.gray500,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _dateOfBirth != null
                                ? _fmtDate(_dateOfBirth!)
                                : 'Seleccionar fecha',
                            style: AppTextStyles.smallSemibold.copyWith(
                              color: _dateOfBirth != null
                                  ? AppColors.dark
                                  : AppColors.gray400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Reino animal',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  _dropdown<AnimalKingdom>(
                    value: _kingdoms.cast<AnimalKingdom?>().firstWhere(
                      (k) => k?.id == _selectedKingdomId,
                      orElse: () => null,
                    ),
                    hint: 'Seleccionar reino',
                    items: _kingdoms,
                    label: (k) => k.kingdomName,
                    onChanged: (k) => _onKingdomChanged(k?.id),
                  ),
                  const SizedBox(height: 16),
                  if (_selectedKingdomId != null) ...[
                    Text(
                      'Tipo de animal',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    _loadingTypes
                        ? _spinner()
                        : _dropdown<AnimalType>(
                            value: _animalTypes.cast<AnimalType?>().firstWhere(
                              (t) => t?.id == _selectedTypeId,
                              orElse: () => null,
                            ),
                            hint: 'Seleccionar tipo',
                            items: _animalTypes,
                            label: (t) => t.typeName,
                            onChanged: (t) => _onTypeChanged(t?.id),
                          ),
                    const SizedBox(height: 16),
                  ],
                  if (_selectedTypeId != null) ...[
                    Text(
                      'Raza',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    _loadingBreeds
                        ? _spinner()
                        : _dropdown<Breed>(
                            value: _breeds.cast<Breed?>().firstWhere(
                              (b) => b?.id == _selectedBreedId,
                              orElse: () => null,
                            ),
                            hint: 'Seleccionar raza',
                            items: _breeds,
                            label: (b) => b.breedName,
                            onChanged: (b) =>
                                setState(() => _selectedBreedId = b?.id),
                          ),
                    const SizedBox(height: 16),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(
                          color: AppColors.gray400,
                          width: 1.2,
                        ),
                      ),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: provider.isLoading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryMain,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        isCreating ? 'Añadir mascota' : 'Guardar cambios',
                        style: AppTextStyles.smallSemibold.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPetImageSheet(ColorScheme cs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom:
              MediaQuery.of(context).viewInsets.bottom +
              MediaQuery.of(context).viewPadding.bottom +
              16,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gray300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Foto de la mascota',
              style: AppTextStyles.sectionInnerTitle.copyWith(
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 16),
            ImagePickerWidget(
              initialUrl: _imageUrl,
              folder: 'pets',
              height: 160,
              galleryHintIcon: Icons.pets,
              placeholder: const Center(
                child: Icon(Icons.pets, size: 48, color: AppColors.gray300),
              ),
              onChanged: (url) {
                setState(() => _imageUrl = url);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _spinner() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 14),
    child: Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          color: AppColors.primaryMain,
          strokeWidth: 2,
        ),
      ),
    ),
  );

  Widget _dropdown<T>({
    required T? value,
    required String hint,
    required List<T> items,
    required String Function(T) label,
    required void Function(T?) onChanged,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: AppColors.gray100,
      borderRadius: BorderRadius.circular(12),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        hint: Text(
          hint,
          style: AppTextStyles.body.copyWith(color: AppColors.gray400),
        ),
        style: AppTextStyles.body.copyWith(color: AppColors.dark),
        borderRadius: BorderRadius.circular(12),
        items: items
            .map(
              (item) =>
                  DropdownMenuItem<T>(value: item, child: Text(label(item))),
            )
            .toList(),
        onChanged: onChanged,
      ),
    ),
  );

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: AppTextStyles.body.copyWith(color: AppColors.gray400),
    filled: true,
    fillColor: AppColors.gray100,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primaryMain, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error300, width: 1.2),
    ),
  );
}
