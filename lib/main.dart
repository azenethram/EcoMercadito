
// LIBRERÍAS PRINCIPALES.
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// IMPORTACIÓN DE LAS PANTALLAS ANTERIORES.
import 'screens/welcome_screen.dart';
import 'screens/home_screen.dart';
import 'screens/stores_screen.dart';
import 'screens/products_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/profile_screen.dart';

// IMPORTACIÓN DE LAS NUEVAS PANTALLAS.
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/no_connection_screen.dart';
import 'screens/no_results_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/confirm_order_screen.dart';
import 'screens/address_selection_screen.dart';

// COLORES PRINCIPALES DE ECOMERCADITO.
class AppColors {
  static const verde = Color(0xFF398653);
  static const verdeOscuro = Color(0xFF245C3A);
  static const fondo = Color(0xFFF5F8F4);
  static const blanco = Colors.white;
  static const texto = Color(0xFF263746);
  static const verdeClaro = Color(0xFFC5FBEF);
  static const turquesa = Color(0xFF40E8B5);
  static const acento = Color(0xFF48A99D);
}

// FUNCIÓN PRINCIPAL: INICIALIZA SUPABASE.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://kbsmhtssguihrkpwcrgh.supabase.co',
    publishableKey: 'sb_publishable_l0u8Cu8IONBJG9_wRBqmiw_qlbvq8IA',
  );

  runApp(const EcoMercaditoApp());
}

// CLASE PRINCIPAL DE LA APLICACIÓN.
class EcoMercaditoApp extends StatelessWidget {
  const EcoMercaditoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoMercadito',
      debugShowCheckedModeBanner: false,

      // CONFIGURACIÓN GENERAL DEL TEMA.
      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.verde,
          primary: AppColors.verde,
          secondary: AppColors.acento,
          surface: AppColors.blanco,
        ),

        scaffoldBackgroundColor: AppColors.fondo,

        // ESTILO DE LOS TEXTOS.
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            color: AppColors.texto,
            fontWeight: FontWeight.bold,
          ),
          headlineMedium: TextStyle(
            color: AppColors.texto,
            fontWeight: FontWeight.bold,
          ),
          titleLarge: TextStyle(
            color: AppColors.texto,
            fontWeight: FontWeight.bold,
          ),
          titleMedium: TextStyle(
            color: AppColors.texto,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            color: AppColors.texto,
          ),
          bodyMedium: TextStyle(
            color: AppColors.texto,
          ),
        ),

        // BARRA SUPERIOR.
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.blanco,
          foregroundColor: AppColors.verdeOscuro,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: AppColors.verdeOscuro,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        // TARJETAS.
        cardTheme: CardThemeData(
          color: AppColors.blanco,
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.06),
          surfaceTintColor: Colors.transparent,
          margin: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),

        // BOTONES PRINCIPALES.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.verde,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(48, 50),
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 14,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // BOTONES SECUNDARIOS.
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.verde,
            side: const BorderSide(
              color: AppColors.verde,
              width: 1.3,
            ),
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),

        // CAMPOS DE TEXTO.
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.blanco,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFE2EAE3),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.verde,
              width: 1.6,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Colors.redAccent,
            ),
          ),
          labelStyle: const TextStyle(
            color: AppColors.texto,
          ),
          hintStyle: const TextStyle(
            color: Colors.grey,
          ),
        ),

        // ICONOS.
        iconTheme: const IconThemeData(
          color: AppColors.verde,
        ),

        // BARRA DE NAVEGACIÓN INFERIOR.
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.blanco,
          indicatorColor: AppColors.verdeClaro,
          elevation: 3,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // NOTIFICACIONES.
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.verdeOscuro,
          contentTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        // DIVISORES.
        dividerTheme: const DividerThemeData(
          color: Color(0xFFE5EBE5),
          thickness: 1,
          space: 24,
        ),

        // FLECHAS Y BOTONES DE ICONOS.
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: AppColors.verdeOscuro,
          ),
        ),
      ),

      // PRIMERA PANTALLA: SPLASH.
      home: const SplashScreen(),

      // RUTAS DE NAVEGACIÓN.
      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/home': (context) => const HomeScreen(),
        '/stores': (context) => const StoresScreen(),
        '/products': (context) => const ProductsScreen(),
        '/cart': (context) => const CartScreen(),
        '/orders': (context) => const OrdersScreen(),
        '/profile': (context) => const ProfileScreen(),

        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        '/no-connection': (context) => const NoConnectionScreen(),
        '/no-results': (context) => const NoResultsScreen(),

        '/payment': (context) => const PaymentScreen(),
        '/addresses': (context) => const AddressSelectionScreen(),
        '/confirm-order': (context) => const ConfirmOrderScreen(),
      },
    );
  }
}
