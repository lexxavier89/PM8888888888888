import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'providers/app_state.dart';
import 'l10n/app_localizations.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/signin_screen.dart';
import 'screens/auth/email_verification_screen.dart';
import 'screens/auth/account_created_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/budgets/budgets_screen.dart';
import 'screens/wallets/wallets_screen.dart';
import 'screens/transactions/transactions_screen.dart';
import 'screens/analytics/analytics_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/settings/personal_info_screen.dart';
import 'screens/settings/security_screen.dart';
import 'screens/settings/notification_screen.dart';
import 'screens/settings/preferences_screen.dart';
import 'screens/settings/data_storage_screen.dart';
import 'screens/auth/two_factor_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppState(),
      child: const StashApp(),
    ),
  );
}

class StashApp extends StatelessWidget {
  const StashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return MaterialApp(
          title: 'Stash',
          debugShowCheckedModeBanner: false,
          locale: appState.currentLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF4A9B8E),
              primary: const Color(0xFF4A9B8E),
            ),
            useMaterial3: true,
            fontFamily: 'Inter',
          ),
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/welcome': (context) => const WelcomeScreen(),
            '/signup': (context) => const SignUpScreen(),
            '/signin': (context) => const SignInScreen(),
            '/email-verification': (context) => const EmailVerificationScreen(),
            '/account-created': (context) => const AccountCreatedScreen(),
            '/home': (context) => const HomeScreen(),
            '/budgets': (context) => const BudgetsScreen(),
            '/wallets': (context) => const WalletsScreen(),
            '/transactions': (context) => const TransactionsScreen(),
            '/analytics': (context) => const AnalyticsScreen(),
            '/settings': (context) => const SettingsScreen(),
            '/personal-info': (context) => const PersonalInfoScreen(),
            '/security': (context) => const SecurityScreen(),
            '/notification': (context) => const NotificationScreen(),
            '/preferences': (context) => const PreferencesScreen(),
            '/data-storage': (context) => const DataStorageScreen(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/two-factor') {
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (context) => TwoFactorScreen(
                  email: args['email'] as String,
                  password: args['password'] as String,
                ),
              );
            }
            return null;
          },
        );
      },
    );
  }
}
