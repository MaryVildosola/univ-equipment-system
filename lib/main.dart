import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'config/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/borrower/borrower_main_screen.dart';
import 'screens/custodian/custodian_main_screen.dart';
import 'state/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final authProvider = AuthProvider();
  await authProvider.checkInitialAuth();

  runApp(UnivEquipApp(authProvider: authProvider));
}

class UnivEquipApp extends StatefulWidget {
  final AuthProvider authProvider;

  const UnivEquipApp({
    super.key,
    required this.authProvider,
  });

  @override
  State<UnivEquipApp> createState() => _UnivEquipAppState();
}

class _UnivEquipAppState extends State<UnivEquipApp> {
  @override
  void initState() {
    super.initState();
    widget.authProvider.addListener(_onAuthStateChanged);
  }

  @override
  void dispose() {
    widget.authProvider.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  void _onAuthStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'University Equipment Management System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _buildHomeWidget(),
    );
  }

  Widget _buildHomeWidget() {
    final auth = widget.authProvider;

    switch (auth.status) {
      case AuthStatus.initial:
      case AuthStatus.authenticating:
        // If we already have a current user, don't flash a splash screen during background refresh
        if (auth.currentUser != null) {
          return _routeForRole(auth);
        }
        return const SplashScreen();

      case AuthStatus.authenticated:
        return _routeForRole(auth);

      case AuthStatus.unauthenticated:
        return LoginScreen(
          authProvider: auth,
          onLoginSuccess: () {
            setState(() {});
          },
        );
    }
  }

  Widget _routeForRole(AuthProvider auth) {
    if (auth.isCustodianOrAdmin) {
      return CustodianMainScreen(
        authProvider: auth,
        onLogout: () {
          setState(() {});
        },
      );
    } else {
      return BorrowerMainScreen(
        authProvider: auth,
        onLogout: () {
          setState(() {});
        },
      );
    }
  }
}

/// App Splash Screen while verifying session
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.meshGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  size: 56,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'UNiQuip',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Equipment Inventory & Reservation',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 36),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
