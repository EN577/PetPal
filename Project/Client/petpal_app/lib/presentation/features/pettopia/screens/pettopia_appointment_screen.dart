import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/data/models/caretaker_visit_model.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/presentation/features/pettopia/providers/pettopia_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';
import 'package:provider/provider.dart';


class PetTopiaAppointmentScreen extends StatelessWidget {
  final CaretakerVisit visit;
  const PetTopiaAppointmentScreen({super.key, required this.visit});
  static const String cancelAppointment = 'Cancelar cita';
  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';

  String _statusLabel(String s) {
    switch (s.toUpperCase()) {
      case 'PENDING':
        return 'Pendiente';
      case 'COMPLETED':
        return 'Completada';
      case 'CANCELLED':
        return 'Cancelada';
      case 'SCHEDULED':
        return 'Programada';
      default:
        return s;
    }
  }

  int _calcAge(DateTime birth) {
    final today = DateTime.now();
    int age = today.year - birth.year;
    if (today.month < birth.month ||
        (today.month == birth.month && today.day < birth.day)) {
      age--;
    }
    return age;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetTopiaProvider>();
    final cs = Theme.of(context).colorScheme;
    final Caretaker? caretaker = provider.getCaretakerForVisit(visit);
    final bool isAcc = caretaker?.isAccommodation ?? false;
    final PetModel? pet = provider.userPets.cast<PetModel?>().firstWhere(
      (p) => p!.id == visit.petId,
      orElse: () => null,
    );

    final Widget heroBg = Container(
      width: double.infinity,
      height: 200,
      color: isAcc ? cs.secondaryContainer : AppColors.primary100,
      child: Center(
        child: Icon(
          isAcc ? Icons.house_outlined : Icons.person_outline,
          size: 72,
          color: AppColors.dark.withValues(alpha: 0.35),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Detalle de cita', showBack: true),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              height: 200,
              child: AppNetworkImage(
                imageUrl: caretaker?.image,
                placeholder: heroBg,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visit.caretakerFullName,
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: AppColors.dark,
                    ),
                  ),
                  if (visit.caretakerTitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      visit.caretakerTitle,
                      style: AppTextStyles.smallSemibold.copyWith(
                        color: AppColors.gray600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.gray200),
                  const SizedBox(height: 12),
                  _row('Fecha entrada:', _fmt(visit.startDate)),
                  _row('Fecha salida:', _fmt(visit.endDate)),
                  _row(
                    'Duración:',
                    '${visit.endDate.difference(visit.startDate).inDays} días',
                  ),
                  _row('Estado:', _statusLabel(visit.status)),
                  const SizedBox(height: 20),
                  if (pet != null) ...[
                    Text(
                      'Mascota',
                      style: AppTextStyles.sectionInnerTitle.copyWith(
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _PetCard(
                      pet: pet,
                      calcAge: _calcAge,
                      isAccommodation: isAcc,
                    ),
                  ],
                  if (visit.isUpcoming &&
                      visit.status.toUpperCase() != 'CANCELLED') ...[
                    const SizedBox(height: 24),
                    SafeArea(
                      top: false,
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => _confirmCancel(context, provider),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(
                              color: AppColors.error300,
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            cancelAppointment,
                            style: AppTextStyles.oneLinerSemibold.copyWith(
                              color: AppColors.error300,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: RichText(
      text: TextSpan(
        style: AppTextStyles.body.copyWith(color: AppColors.dark),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: value),
        ],
      ),
    ),
  );

  void _confirmCancel(BuildContext context, PetTopiaProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(cancelAppointment),
        content: const Text('¿Seguro que quieres cancelar esta cita?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Volver'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok = await provider.cancelVisit(visit.id);
              if (context.mounted && ok) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Cita cancelada')));
                Navigator.pop(context);
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error300),
            child: const Text(cancelAppointment),
          ),
        ],
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  final PetModel pet;
  final int Function(DateTime) calcAge;
  final bool isAccommodation;
  const _PetCard({
    required this.pet,
    required this.calcAge,
    required this.isAccommodation,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final age = pet.dateOfBirth != null ? calcAge(pet.dateOfBirth!) : null;
    final cardColor = isAccommodation
        ? cs.secondaryContainer
        : cs.primaryContainer;
    final shadowColor = isAccommodation
        ? cs.secondary.withValues(alpha: 0.22)
        : cs.primary.withValues(alpha: 0.18);
    final leftBgColor = isAccommodation
        ? cs.secondary.withValues(alpha: 0.15)
        : cs.primary.withValues(alpha: 0.12);

    final Widget petPlaceholder = Container(
      color: leftBgColor,
      child: const Center(
        child: Icon(Icons.pets, size: 32, color: AppColors.dark),
      ),
    );

    return Container(
      height: 80,
      margin: const EdgeInsets.only(bottom: 4, right: 6, left: 2, top: 2),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            offset: const Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 80,
            child: AppNetworkImage(
              imageUrl: pet.image,
              placeholder: petPlaceholder,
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
                    pet.name,
                    style: AppTextStyles.smallSemibold.copyWith(
                      color: AppColors.dark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (pet.animalTypeName != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      pet.animalTypeName!,
                      style: AppTextStyles.extraSmallSemibold.copyWith(
                        color: AppColors.dark,
                      ),
                    ),
                  ],
                  if (age != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      '$age años',
                      style: AppTextStyles.extraSmallSemibold.copyWith(
                        color: AppColors.gray600,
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
}
