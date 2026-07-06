import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/data/models/caretaker_visit_model.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';


class PetTopiaAppointmentCard extends StatelessWidget {
  final CaretakerVisit visit;
  final VoidCallback onTap;
  final Caretaker? caretaker;

  const PetTopiaAppointmentCard({
    super.key,
    required this.visit,
    required this.onTap,
    this.caretaker,
  });

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isAcc = caretaker?.isAccommodation ?? false;

    final cardColor = isAcc ? cs.secondaryContainer : cs.primaryContainer;
    final shadowColor = isAcc
        ? cs.secondary.withValues(alpha: 0.22)
        : cs.primary.withValues(alpha: 0.18);
    final leftBgColor = isAcc
        ? cs.secondary.withValues(alpha: 0.15)
        : cs.primary.withValues(alpha: 0.12);
    final defaultIcon = isAcc ? Icons.house_outlined : Icons.person_outline;

    final Widget imgPlaceholder = Container(
      color: leftBgColor,
      child: Center(child: Icon(defaultIcon, size: 34, color: AppColors.dark)),
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        margin: const EdgeInsets.only(bottom: 6, right: 6, left: 2, top: 2),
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
                imageUrl: caretaker?.image,
                placeholder: imgPlaceholder,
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
                      visit.caretakerFullName,
                      style: AppTextStyles.oneLinerSemibold.copyWith(
                        color: AppColors.dark,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    _row('Servicio:', visit.caretakerTitle),
                    _row('Entrada:', _fmt(visit.startDate)),
                    _row('Salida:', _fmt(visit.endDate)),
                    _row('Mascota:', visit.petName),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 1),
    child: RichText(
      text: TextSpan(
        style: AppTextStyles.smallRegular.copyWith(color: AppColors.dark),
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
}
