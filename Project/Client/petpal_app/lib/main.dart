import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:petpal_app/core/utils/session_manager.dart';
import 'package:petpal_app/data/datasource/sources/gnews_remote.dart';
import 'package:petpal_app/data/datasource/sources/petcare24_remote.dart';
import 'package:petpal_app/data/datasource/sources/petmarkt_remote.dart';
import 'package:petpal_app/data/datasource/sources/pettopia_remote.dart';
import 'package:petpal_app/data/datasource/sources/user_remote.dart';
import 'package:petpal_app/data/repository/user_repository.dart';
import 'package:petpal_app/presentation/features/account/providers/pets_provider.dart';
import 'package:petpal_app/presentation/features/auth/providers/auth_provider.dart';
import 'package:petpal_app/presentation/features/home/providers/news_provider.dart';
import 'package:petpal_app/presentation/features/petcare24/providers/petcare24_provider.dart';
import 'package:petpal_app/presentation/features/petmarkt/providers/petmarkt_provider.dart';
import 'package:petpal_app/presentation/features/petpalpedia/providers/petpalpedia_provider.dart';
import 'package:petpal_app/presentation/features/pettopia/providers/pettopia_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_loader.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final session = SessionManager();
  final remoteDataSource = UserRemoteDataSource();
  final userRepository = UserRepository(remoteDataSource: remoteDataSource);
  final authProvider = AuthProvider(repository: userRepository);
  final petsProvider = PetsProvider(repository: userRepository);
  final petPalPediaProvider = PetPalPediaProvider(repository: userRepository);

  String initialRoute = AppRoutes.login;
  final bool hasSavedSession = await session.hasSession();
  if (hasSavedSession) {
    final result = await session.tryRefreshOnStartup();

    if (result == RefreshResult.tokenExpired) {
      initialRoute = AppRoutes.login;
    } else {
      initialRoute = AppRoutes.home;

      if (result == RefreshResult.refreshed) {
        await Future.wait([
          authProvider.loadUserIfLoggedIn(),
          petsProvider.loadPets(),
          petPalPediaProvider.loadAll(),
        ]);
      } else {
        authProvider.loadUserIfLoggedIn();
      }
    }
  }


  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: petsProvider),
        ChangeNotifierProvider.value(value: petPalPediaProvider),
        ChangeNotifierProvider(create: (_) => PetCareProvider(remote: PetCare24RemoteDataSource(), petsProvider: petsProvider)),
        ChangeNotifierProvider(create: (_) => PetMarktProvider(remote: PetMarktRemoteDataSource(), petsProvider: petsProvider)),
        ChangeNotifierProvider(create: (_) => PetTopiaProvider(remote: PetTopiaRemoteDataSource(), petsProvider: petsProvider)),
        ChangeNotifierProvider(create: (_) => NewsProvider(remote: GNewsRemoteDataSource())),
      ],
      child: MainApp(initialRoute: initialRoute),
    ),
  );
}

class MainApp extends StatelessWidget {
  final String initialRoute;
  const MainApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: initialRoute,
      routes: AppRoutes.routes,
      builder: (context, child) => _SplashWrapper(child: child!),
    );
  }
}

class _SplashWrapper extends StatefulWidget {
  final Widget child;
  const _SplashWrapper({required this.child});

  @override
  State<_SplashWrapper> createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<_SplashWrapper> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        AppLoader(isVisible: _showSplash),
      ],
    );
  }
}
