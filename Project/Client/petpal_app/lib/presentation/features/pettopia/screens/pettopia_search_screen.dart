import 'package:flutter/material.dart';
import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/presentation/features/pettopia/providers/pettopia_provider.dart';
import 'package:provider/provider.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/routes/app_routes.dart';
import '../widgets/accommodation_card.dart';
import '../widgets/caretaker_card.dart';


enum PetTopiaSearchType { accommodation, caretaker }

class PetTopiaSearchScreen extends StatelessWidget {
  final PetTopiaSearchType searchType;
  const PetTopiaSearchScreen({super.key, required this.searchType});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetTopiaProvider>();
    final isAcc = searchType == PetTopiaSearchType.accommodation;

    final List<Caretaker> results =
        isAcc ? provider.filteredAccommodations : provider.filteredCaretakers;
    final cities =
        isAcc ? provider.accommodationCities : provider.caretakerCities;
    final selectedCity = isAcc
        ? provider.selectedAccommodationCity
        : provider.selectedCaretakerCity;

    final Widget resultsBody;

    if (provider.isLoading) {
      resultsBody = const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primaryMain));
    } else if (results.isEmpty) {
      resultsBody = Center(
                        child: Text('No se encontraron resultados',
                            style: AppTextStyles.smallRegular
                                .copyWith(color: AppColors.gray400)));
    } else {
      resultsBody = ListView.separated(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: results.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (_, i) => isAcc
                            ? AccommodationCard(
                                accommodation: results[i],
                                onTap: () => Navigator.pushNamed(context,
                                    AppRoutes.pettopiaAccommodation,
                                    arguments: results[i]),
                                onFavorite: () => provider
                                    .toggleAccommodationFavorite(results[i]),
                              )
                            : CaretakerCard(
                                caretaker: results[i],
                                onTap: () => Navigator.pushNamed(context,
                                    AppRoutes.pettopiaCaretaker,
                                    arguments: results[i]),
                                onFavorite: () => provider
                                    .toggleCaretakerFavorite(results[i]),
                              ),
                      );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PetPalAppBar(
        title: isAcc ? 'Buscar Alojamiento' : 'Buscar Cuidador',
        showBack: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  autofocus: true,
                  onChanged: isAcc
                      ? provider.setAccommodationSearch
                      : provider.setCaretakerSearch,
                  decoration: InputDecoration(
                    hintText:
                        isAcc ? 'Nombre o dirección...' : 'Nombre o zona...',
                    hintStyle:
                        AppTextStyles.body.copyWith(color: AppColors.gray500),
                    filled: true,
                    fillColor: AppColors.white,
                    prefixIcon: const Icon(Icons.search, color: AppColors.dark),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                            color: AppColors.dark, width: 1.5)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                            color: AppColors.dark, width: 1.5)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                            color: AppColors.primaryMain, width: 2)),
                  ),
                ),
                const SizedBox(height: 10),
                if (cities.isNotEmpty) ...[
                  Text('Ciudad',
                      style: AppTextStyles.extraSmallSemibold
                          .copyWith(color: AppColors.dark, fontSize: 11)),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: cities.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final city = i == 0 ? '' : cities[i - 1];
                        final label = i == 0 ? 'Todas' : city;
                        final isSelected = selectedCity == city;
                        return GestureDetector(
                          onTap: () => isAcc
                              ? provider.setAccommodationCity(city)
                              : provider.setCaretakerCity(city),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryMain
                                  : AppColors.white,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryMain
                                    : AppColors.gray300,
                                width: 1.2,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(label,
                                style:
                                    AppTextStyles.extraSmallSemibold.copyWith(
                                  color: isSelected
                                      ? AppColors.white
                                      : AppColors.gray600,
                                )),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  '${results.length} resultado${results.length != 1 ? 's' : ''}',
                  style: AppTextStyles.smallSemibold
                      .copyWith(color: AppColors.gray500),
                ),
              ],
            ),
          ),
          Expanded(
            child: resultsBody
          ),
        ],
      ),
    );
  }
}
