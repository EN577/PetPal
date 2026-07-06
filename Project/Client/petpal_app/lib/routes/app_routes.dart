import 'package:flutter/material.dart';
import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/data/models/caretaker_visit_model.dart';
import 'package:petpal_app/data/models/doctor_visit_model.dart';
import 'package:petpal_app/data/models/product_model.dart';
import 'package:petpal_app/data/models/article_model.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';
import 'package:petpal_app/presentation/features/account/screens/account_settings_screen.dart';
import 'package:petpal_app/presentation/features/account/screens/pet_detail_screen.dart';
import 'package:petpal_app/presentation/features/account/screens/pets_list_screen.dart';
import 'package:petpal_app/presentation/features/account/screens/reset_password_screen.dart';
import 'package:petpal_app/presentation/features/auth/screens/forgot_password_screen.dart';
import 'package:petpal_app/presentation/features/home/screens/about_screen.dart';
import 'package:petpal_app/presentation/features/home/screens/article_screen.dart';
import 'package:petpal_app/presentation/features/home/screens/home_screen.dart';
import 'package:petpal_app/presentation/features/petcare24/screens/admin_petcare24_screen.dart';
import 'package:petpal_app/presentation/features/petcare24/screens/petcare24_add_appointment_screen.dart';
import 'package:petpal_app/presentation/features/petcare24/screens/petcare24_appointment_screen.dart';
import 'package:petpal_app/presentation/features/petcare24/screens/petcare24_hospital_screen.dart';
import 'package:petpal_app/presentation/features/petcare24/screens/petcare24_main_screen.dart';
import 'package:petpal_app/presentation/features/petcare24/screens/petcare24_search_screen.dart';
import 'package:petpal_app/presentation/features/petmarkt/screens/admin_petmarkt_screen.dart';
import 'package:petpal_app/presentation/features/petmarkt/screens/petmarkt_cart_screen.dart';
import 'package:petpal_app/presentation/features/petmarkt/screens/petmarkt_confirm_screen.dart';
import 'package:petpal_app/presentation/features/petmarkt/screens/petmarkt_orders_screen.dart';
import 'package:petpal_app/presentation/features/petmarkt/screens/petmarkt_product_screen.dart';
import 'package:petpal_app/presentation/features/petmarkt/screens/petmarkt_screen.dart';
import 'package:petpal_app/presentation/features/petmarkt/screens/petmarkt_search_screen.dart';
import 'package:petpal_app/presentation/features/petmarkt/screens/petmarkt_wishlist_screen.dart';
import 'package:petpal_app/presentation/features/petpalpedia/screens/admin_article_form_screen.dart';
import 'package:petpal_app/presentation/features/petpalpedia/screens/admin_petpalpedia_screen.dart';
import 'package:petpal_app/presentation/features/petpalpedia/screens/petpalpedia_article_screen.dart';
import 'package:petpal_app/presentation/features/petpalpedia/screens/petpalpedia_screen.dart';
import 'package:petpal_app/presentation/features/pettopia/screens/admin_pettopia_screen.dart';
import 'package:petpal_app/presentation/features/pettopia/screens/pettopia_accommodation_screen.dart';
import 'package:petpal_app/presentation/features/pettopia/screens/pettopia_add_appointment_screen.dart';
import 'package:petpal_app/presentation/features/pettopia/screens/pettopia_appointment_screen.dart';
import 'package:petpal_app/presentation/features/pettopia/screens/pettopia_caretaker_screen.dart';
import 'package:petpal_app/presentation/features/pettopia/screens/pettopia_screen.dart';
import 'package:petpal_app/presentation/features/pettopia/screens/pettopia_search_screen.dart';
import 'package:petpal_app/presentation/features/settings/screens/app_settings_screen.dart';
import '../presentation/features/auth/screens/login_screen.dart';
import '../presentation/features/auth/screens/register1_screen.dart';
import '../presentation/features/auth/screens/register2_screen.dart';

class AppRoutes {

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const login            = '/';
  static const register1        = '/register1';
  static const register2        = '/register2';
  static const forgotPassword   = '/forgot-password';
  static const verificationCode = '/verification-code';
  static const resetPassword    = '/reset-password';

  // ── General / Home ────────────────────────────────────────────────────────
  static const home             = '/home';
  static const article          = '/article';
  static const about            = '/about';
  static const appSettings      = '/app-settings';

  // ── Account ────────────────────────────────────────────────────────────────
  static const account          = '/account';
  static const pets             = '/pets';
  static const petDetail        = '/pet-detail';

  // ── PetCare24 — User ─────────────────────────────────────────────────────────────
  static const petcare24               = '/petcare24';
  static const petcare24Search         = '/petcare24/search';
  static const petcare24Hospital       = '/petcare24/hospital';
  static const petcare24Appointment    = '/petcare24/appointment';
  static const petcare24AddAppointment = '/petcare24/add-appointment';

  // ── PetCare24 — Admin ───────────────────────────────────────────────────
  static const adminPetcare24     = '/admin/petcare24';
  static const adminPetcare24Form = '/admin/petcare24/form';

  // ── PetPalPedia — User ─────────────────────────────────────────────────
  static const petpalpedia        = '/petpalpedia';
  static const petpalpediaArticle = '/petpalpedia/article';

  // ── PetPalPedia — Admin ───────────────────────────────────────────────────
  static const adminPetpalpedia     = '/admin/petpalpedia';
  static const adminPetpalpediaForm = '/admin/petpalpedia/form';

  // ── PetMarkt — User ────────────────────────────────────────────────────
  static const petmarkt         = '/petmarkt';
  static const petmarktProduct  = '/petmarkt/product';
  static const petmarktCart     = '/petmarkt/cart';
  static const petmarktConfirm  = '/petmarkt/confirm';
  static const petmarktOrders   = '/petmarkt/orders';
  static const petmarktWishlist = '/petmarkt/wishlist';
  static const petmarktSearch   = '/petmarkt/search';

  // ── PetMarkt — Admin ──────────────────────────────────────────────────────
  static const adminPetmarkt     = '/admin/petmarkt';
  static const adminPetmarktForm = '/admin/petmarkt/form';

  // ── PetTopía — User ──────────────────────────────────────────────────────────────
  static const pettopia                    = '/pettopia';
  static const pettopiaSearchAccommodation = '/pettopia/search/accomodation';
  static const pettopiaSearchCaretaker     = '/pettopia/search/caretaker';
  static const pettopiaAccommodation       = '/pettopia/accomodation';
  static const pettopiaCaretaker           = '/pettopia/caretaker';
  static const pettopiaAppointment         = '/pettopia/appointment';
  static const pettopiaAddAppointment      = '/pettopia/add-appointment';

  // ── PetTopía — Admin ──────────────────────────────────────────────────────────────
  static const adminPettopia    = '/admin/pettopia';

  // ── Route Table ────────────────────────────────────────────────────────
  static Map<String, WidgetBuilder> routes = {

    // Auth
    login:            (_) => LoginScreen(),
    register1:        (_) => Register1Screen(),
    register2:        (_) => Register2Screen(),
    forgotPassword:   (_) => const ForgotPasswordScreen(),
    resetPassword:    (_) => const ResetPasswordScreen(),

    // General
    home:             (_) => const HomeScreen(),
    article:          (_) => const ArticleScreen(),
    about:            (_) => const AboutScreen(),
    appSettings:      (_) => const AppSettingsScreen(),

    // Account
    account:          (_) => const AccountSettingsScreen(),
    pets:             (_) => const PetsListScreen(),
    petDetail:        (_) => const PetDetailScreen(),

    // PetCare24 — User
    petcare24:        (_) => const PetCareScreen(),
    petcare24Search:  (_) => const PetCareSearchScreen(),
    petcare24Hospital: (ctx) {
    final clinic = ModalRoute.of(ctx)!.settings.arguments as VetClinic;
    return PetCareHospitalScreen(clinic: clinic);
    },
    petcare24Appointment: (ctx) {
    final visit = ModalRoute.of(ctx)!.settings.arguments as DoctorVisit;
    return PetCareAppointmentScreen(visit: visit);
    },
    petcare24AddAppointment: (ctx) {
    final arg = ModalRoute.of(ctx)?.settings.arguments;
    return PetCareAddAppointmentScreen(
      preselectedClinic: arg is VetClinic ? arg : null,
    );
    },

    // PetCare24 — Admin
    adminPetcare24: (_) => const AdminPetCareScreen(),
    adminPetcare24Form: (ctx) {
    final clinic = ModalRoute.of(ctx)?.settings.arguments as VetClinic?;
    return AdminClinicFormScreen(clinic: clinic);
    },

    // PetPalPedia — User
    petpalpedia:      (_) => const PetPalPediaScreen(),
    petpalpediaArticle: (ctx) {
      final article = ModalRoute.of(ctx)!.settings.arguments as Article;
      return PetPalPediaArticleScreen(article: article);
    },

    // PetPalPedia — Admin
    adminPetpalpedia:     (_) => const AdminPetPalPediaScreen(),
    adminPetpalpediaForm: (ctx) {
      final article = ModalRoute.of(ctx)?.settings.arguments as Article?;
      return AdminArticleFormScreen(article: article);
    },

    // PetMarkt — User
    petmarkt:         (_) => const PetMarktScreen(),
    petmarktCart:     (_) => const PetMarktCartScreen(),
    petmarktConfirm:  (_) => const PetMarktConfirmScreen(),
    petmarktOrders:   (_) => const PetMarktOrdersScreen(),
    petmarktWishlist: (_) => const PetMarktWishlistScreen(),
    petmarktSearch:   (_) => const PetMarktSearchScreen(),
    petmarktProduct: (ctx) {
      final product = ModalRoute.of(ctx)!.settings.arguments as Product;
      return PetMarktProductScreen(product: product);
    },

    // PetMarkt — Admin
    adminPetmarkt:     (_) => const AdminPetMarktScreen(),
    adminPetmarktForm: (ctx) {
      final product = ModalRoute.of(ctx)?.settings.arguments as Product?;
      return AdminProductFormScreen(product: product);
    },

    // PetTopía — User
    pettopia:                    (_) => const PetTopiaScreen(),
    pettopiaSearchAccommodation: (_) => const PetTopiaSearchScreen(
    searchType: PetTopiaSearchType.accommodation,
    ),
    pettopiaSearchCaretaker: (_) => const PetTopiaSearchScreen(
    searchType: PetTopiaSearchType.caretaker,
    ),
    pettopiaAccommodation: (ctx) {
    final c = ModalRoute.of(ctx)!.settings.arguments as Caretaker;
    return PetTopiaAccommodationScreen(accommodation: c);
    },
    pettopiaCaretaker: (ctx) {
    final c = ModalRoute.of(ctx)!.settings.arguments as Caretaker;
    return PetTopiaCaretakerScreen(caretaker: c);
    },
    pettopiaAppointment: (ctx) {
    final visit = ModalRoute.of(ctx)!.settings.arguments as CaretakerVisit;
    return PetTopiaAppointmentScreen(visit: visit);
    },
    pettopiaAddAppointment: (ctx) {
    final arg = ModalRoute.of(ctx)?.settings.arguments;
    Caretaker? preAcc;
    Caretaker? preCrt;
    if (arg is Caretaker) {
      if (arg.isAccommodation) {
        preAcc = arg;
        } else {
        preCrt = arg;
        }
      }
      return PetTopiaAddAppointmentScreen(
        preselectedAccommodation: preAcc,
        preselectedCaretaker: preCrt,
      );
    },

    // PetTopia — Admin
    adminPettopia:    (_) => const AdminPetTopiaScreen(),
  };
}
