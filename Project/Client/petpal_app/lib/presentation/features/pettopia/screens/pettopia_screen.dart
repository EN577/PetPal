import 'package:flutter/material.dart';
import 'package:petpal_app/presentation/features/pettopia/providers/pettopia_provider.dart';
import 'package:petpal_app/presentation/features/pettopia/widgets/accommodation_card.dart';
import 'package:petpal_app/presentation/features/pettopia/widgets/caretaker_card.dart';
import 'package:petpal_app/presentation/features/pettopia/widgets/pettopia_appointment_card.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_drawer.dart';
import 'package:petpal_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';


enum PetTopiaTab { appointments, favorites, history }

class PetTopiaScreen extends StatefulWidget {
  const PetTopiaScreen({super.key});
  @override
  State<PetTopiaScreen> createState() => _PetTopiaScreenState();
}

class _PetTopiaScreenState extends State<PetTopiaScreen> {
  PetTopiaTab _current = PetTopiaTab.appointments;

  @override
  void initState() {
    super.initState();
    final petTopiaProvider = context.read<PetTopiaProvider>();
    Future.microtask(() {
      if (petTopiaProvider.upcoming.isEmpty && !petTopiaProvider.isLoading) {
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
      floatingActionButton: _current == PetTopiaTab.appointments
          ? FloatingActionButton(
              onPressed: () => Navigator.pushNamed(
                  context, AppRoutes.pettopiaAddAppointment),
              backgroundColor: AppColors.primary300,
              elevation: 0,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, color: AppColors.dark, size: 30),
            )
          : null,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            Row(children: [
              Expanded(child: _searchBtn(
                icon: Icons.house_outlined, label: 'Alojamiento',
                color: cs.secondaryContainer, borderColor: cs.secondary,
                onTap: () => Navigator.pushNamed(
                    context, AppRoutes.pettopiaSearchAccommodation),
              )),
              const SizedBox(width: 12),
              Expanded(child: _searchBtn(
                icon: Icons.person_outline, label: 'Cuidador',
                color: cs.primaryContainer, borderColor: cs.primary,
                onTap: () => Navigator.pushNamed(
                    context, AppRoutes.pettopiaSearchCaretaker),
              )),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _tab(Icons.calendar_today, PetTopiaTab.appointments)),
              const SizedBox(width: 12),
              Expanded(child: _tab(Icons.star_border, PetTopiaTab.favorites)),
              const SizedBox(width: 12),
              Expanded(child: _tab(Icons.access_time, PetTopiaTab.history)),
            ]),
            const SizedBox(height: 20),
            Center(child: Text(_tabTitle(),
                style: AppTextStyles.sectionTitle.copyWith(color: AppColors.dark))),
            const SizedBox(height: 16),
            Expanded(child: _buildContent(context, provider)),
          ],
        ),
      ),
    );
  }

  String _tabTitle() {
    switch (_current) {
      case PetTopiaTab.appointments: return 'Citas programadas';
      case PetTopiaTab.favorites:    return 'Lista de favoritos';
      case PetTopiaTab.history:      return 'Historial';
    }
  }

  Widget _buildContent(BuildContext context, PetTopiaProvider provider) {
    if (_current == PetTopiaTab.appointments) {
      if (provider.isLoading) {
        return const Center(child: CircularProgressIndicator(
            color: AppColors.primaryMain));
      }
      final list = provider.upcoming;
      if (list.isEmpty) return _empty('No tienes citas programadas');
      return ListView.separated(
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final visit = list[i];
          final caretaker = provider.getCaretakerForVisit(visit);
          return PetTopiaAppointmentCard(
            visit: visit,
            caretaker: caretaker,
            onTap: () => Navigator.pushNamed(
                context, AppRoutes.pettopiaAppointment,
                arguments: visit),
          );
        },
      );
    }

    if (_current == PetTopiaTab.favorites) {
      final accList = provider.favoriteAccommodations;
      final crtList = provider.favoriteCaretakers;
      if (accList.isEmpty && crtList.isEmpty) {
        return _empty('No tienes ningún favorito guardado');
      }
      return ListView(children: [
        if (accList.isNotEmpty) ...[
          Text('Alojamientos',
              style: AppTextStyles.sectionInnerTitle.copyWith(color: AppColors.dark)),
          const SizedBox(height: 8),
          ...accList.map((a) => AccommodationCard(
                accommodation: a,
                onTap: () => Navigator.pushNamed(
                    context, AppRoutes.pettopiaAccommodation, arguments: a),
                onFavorite: () => provider.toggleAccommodationFavorite(a),
              )),
          const SizedBox(height: 16),
        ],
        if (crtList.isNotEmpty) ...[
          Text('Cuidadores',
              style: AppTextStyles.sectionInnerTitle.copyWith(color: AppColors.dark)),
          const SizedBox(height: 8),
          ...crtList.map((c) => CaretakerCard(
                caretaker: c,
                onTap: () => Navigator.pushNamed(
                    context, AppRoutes.pettopiaCaretaker, arguments: c),
                onFavorite: () => provider.toggleCaretakerFavorite(c),
              )),
        ],
      ]);
    }

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator(
          color: AppColors.primaryMain));
    }
    final list = provider.history;
    if (list.isEmpty) return _empty('No hay citas pasadas');
    return ListView.separated(
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final visit = list[i];
        final caretaker = provider.getCaretakerForVisit(visit);
        return PetTopiaAppointmentCard(
          visit: visit,
          caretaker: caretaker,
          onTap: () => Navigator.pushNamed(
              context, AppRoutes.pettopiaAppointment,
              arguments: visit),
        );
      },
    );
  }

  Widget _searchBtn({
    required IconData icon, required String label,
    required Color color, required Color borderColor, required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: color, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: AppColors.dark, size: 20),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.smallSemibold.copyWith(color: AppColors.dark)),
      ]),
    ),
  );

  Widget _tab(IconData icon, PetTopiaTab tab) {
    final isActive = _current == tab;
    return GestureDetector(
      onTap: () => setState(() => _current = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.secondary200 : AppColors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isActive ? AppColors.secondary200 : AppColors.gray200,
            width: 1.5,
          ),
        ),
        child: Icon(icon, color: AppColors.dark, size: 26),
      ),
    );
  }

  Widget _empty(String text) => Center(
    child: Padding(
      padding: const EdgeInsets.only(bottom: 60),
      child: Text(text,
          style: AppTextStyles.smallRegular.copyWith(color: AppColors.gray500),
          textAlign: TextAlign.center),
    ),
  );
}
