import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens.dart';
import 'store_api.dart';

const supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://dsvtddkfgkszwjfhgavo.supabase.co',
);
const supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
  defaultValue: 'sb_publishable_Q3ajjZiPhk3ZFHmTyqnuyQ_S-f2JOcu',
);

class AjiomartThemeController extends ChangeNotifier {
  static const _preferenceKey = 'ajiomart_dark_mode';
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    _isDarkMode = preferences.getBool(_preferenceKey) ?? false;
  }

  Future<void> setDarkMode(bool enabled) async {
    if (_isDarkMode == enabled) return;
    _isDarkMode = enabled;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_preferenceKey, enabled);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeController = AjiomartThemeController();
  await themeController.load();
  await Supabase.initialize(
      url: supabaseUrl, publishableKey: supabasePublishableKey);
  final api = AjiStoreApi(Supabase.instance.client);
  runApp(AjiomartApp(api: api, themeController: themeController));
  unawaited(api.initialize());
}

class StoreScope extends InheritedNotifier<AjiStoreApi> {
  const StoreScope(
      {super.key,
      required super.notifier,
      required this.themeController,
      required super.child});

  final AjiomartThemeController themeController;

  static AjiStoreApi of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'StoreScope is missing above this widget.');
    return scope!.notifier!;
  }

  static AjiomartThemeController themeOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'StoreScope is missing above this widget.');
    return scope!.themeController;
  }

  @override
  bool updateShouldNotify(StoreScope oldWidget) =>
      notifier != oldWidget.notifier ||
      themeController != oldWidget.themeController;
}

class AjiomartApp extends StatelessWidget {
  const AjiomartApp(
      {super.key, required this.api, required this.themeController});

  final AjiStoreApi api;
  final AjiomartThemeController themeController;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: themeController,
        builder: (context, _) => StoreScope(
          notifier: api,
          themeController: themeController,
          child: MaterialApp(
            title: 'Ajiomart',
            debugShowCheckedModeBanner: false,
            theme: _buildTheme(Brightness.light),
            darkTheme: _buildTheme(Brightness.dark),
            themeMode: themeController.themeMode,
            home: const ShopShell(),
            onGenerateRoute: (settings) {
              late final Widget page;
              switch (settings.name) {
                case '/product':
                  page = ProductDetailScreen(
                      productId: settings.arguments as String);
                case '/auth':
                  page = const AuthScreen();
                case '/checkout':
                  page = const CheckoutScreen();
                case '/orders':
                  page = const OrderHistoryScreen();
                case '/admin':
                  page = const AdminScreen();
                case '/privacy':
                  page = const PrivacyScreen();
                case '/shop':
                  page = const ShopShell(initialTab: 1);
                case '/wishlist':
                  page = const ShopShell(initialTab: 2);
                case '/cart':
                  page = const ShopShell(initialTab: 3);
                case '/account':
                  page = const ShopShell(initialTab: 4);
                default:
                  page = const ShopShell();
              }
              return MaterialPageRoute<void>(
                  builder: (_) => page, settings: settings);
            },
            builder: (context, child) {
              final scheme = Theme.of(context).colorScheme;
              final isDark = scheme.brightness == Brightness.dark;
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarBrightness:
                      isDark ? Brightness.dark : Brightness.light,
                  statusBarIconBrightness:
                      isDark ? Brightness.light : Brightness.dark,
                  systemNavigationBarColor: scheme.surface,
                  systemNavigationBarIconBrightness:
                      isDark ? Brightness.light : Brightness.dark,
                  systemNavigationBarDividerColor: scheme.outlineVariant,
                ),
                child: StoreScope(
                  notifier: api,
                  themeController: themeController,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      child ?? const SizedBox.shrink(),
                      const _StartupLoadingGate(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
}

ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  const lightWine = Color(0xFF8D344B);
  const darkWine = Color(0xFFE9A0B0);
  final scheme = ColorScheme.fromSeed(
    seedColor: isDark ? darkWine : lightWine,
    brightness: brightness,
    surface: isDark ? const Color(0xFF1B1719) : const Color(0xFFFCF9F6),
  ).copyWith(
    primary: isDark ? darkWine : lightWine,
    onPrimary: isDark ? const Color(0xFF32141D) : Colors.white,
    secondary: isDark ? const Color(0xFFE5BBC5) : lightWine,
    onSecondary: isDark ? const Color(0xFF32141D) : Colors.white,
    surface: isDark ? const Color(0xFF1B1719) : const Color(0xFFFCF9F6),
    onSurface: isDark ? const Color(0xFFF4EEF0) : const Color(0xFF271C1D),
    onSurfaceVariant:
        isDark ? const Color(0xFFC8B9BE) : const Color(0xFF76696A),
    outline: isDark ? const Color(0xFF8D7A80) : const Color(0xFFB7A9A4),
    outlineVariant: isDark ? const Color(0xFF514349) : const Color(0xFFEAE1DC),
    surfaceContainerLowest:
        isDark ? const Color(0xFF141113) : const Color(0xFFFFFFFF),
    surfaceContainerLow:
        isDark ? const Color(0xFF211C1E) : const Color(0xFFFFFFFF),
    surfaceContainer:
        isDark ? const Color(0xFF282225) : const Color(0xFFF7F1ED),
    surfaceContainerHigh:
        isDark ? const Color(0xFF30292D) : const Color(0xFFF1E9E5),
    secondaryContainer:
        isDark ? const Color(0xFF482A33) : const Color(0xFFF0DDE2),
    onSecondaryContainer:
        isDark ? const Color(0xFFFFDDE4) : const Color(0xFF431D29),
    error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardTheme(
      color: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: scheme.surfaceContainer,
    ),
    dialogTheme: DialogTheme(
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
          color: scheme.onSurface, fontSize: 20, fontWeight: FontWeight.w700),
      contentTextStyle:
          TextStyle(color: scheme.onSurfaceVariant, fontSize: 14, height: 1.5),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHigh,
      hintStyle: TextStyle(color: scheme.onSurfaceVariant),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size(0, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.primary,
        minimumSize: const Size(0, 48),
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary)),
    chipTheme: ChipThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      selectedColor: scheme.secondaryContainer,
      side: BorderSide(color: scheme.outlineVariant),
      labelStyle: TextStyle(color: scheme.onSurface),
      secondaryLabelStyle: TextStyle(color: scheme.onSecondaryContainer),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Color(0xFF342B2F),
      contentTextStyle: TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w700,
          height: 1.1,
          color: scheme.onSurface,
          letterSpacing: -1.1),
      headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          height: 1.12,
          color: scheme.onSurface,
          letterSpacing: -0.5),
      titleLarge: TextStyle(
          fontSize: 19, fontWeight: FontWeight.w700, color: scheme.onSurface),
      bodyMedium:
          TextStyle(fontSize: 14, height: 1.5, color: scheme.onSurfaceVariant),
    ),
  );
}

class _StartupLoadingGate extends StatelessWidget {
  const _StartupLoadingGate();

  @override
  Widget build(BuildContext context) {
    final api = StoreScope.of(context);
    return api.initializationComplete
        ? const SizedBox.shrink()
        : const Positioned.fill(child: _StartupLoadingScreen());
  }
}

class _StartupLoadingScreen extends StatefulWidget {
  const _StartupLoadingScreen();

  @override
  State<_StartupLoadingScreen> createState() => _StartupLoadingScreenState();
}

class _StartupLoadingScreenState extends State<_StartupLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _logoScale = Tween<double>(begin: .96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -.15),
                radius: .9,
                colors: [scheme.surfaceContainerLow, scheme.surface],
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 116,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: scheme.primary,
                        backgroundColor: scheme.secondaryContainer,
                      ),
                      ScaleTransition(
                        scale: _logoScale,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(17),
                          child: Image.asset(
                            'assets/images/ajiomart-logo.png',
                            width: 76,
                            height: 76,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  'AJIOMART',
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 3.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Getting your store ready',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: 136,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      color: scheme.primary,
                      backgroundColor: scheme.secondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 30,
            child: Text(
              'CURATED FOR YOUR EVERYDAY',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
