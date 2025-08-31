import 'package:expenses/screens/categorie_management_screen.dart';
import 'package:flutter/material.dart';

// Import your screens here
import 'screens/create_account.dart';
import 'screens/expenses_home.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF),
          secondary: Color(0xFF00B8D4),
          onPrimary: Colors.black87,
          background: Color(0xFF121212),
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 22,
            letterSpacing: 1.1,
          ),
          iconTheme: IconThemeData(color: Color(0xFF00E5FF)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00E5FF),
            foregroundColor: Colors.black87,
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.05,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 6,
            shadowColor: const Color(0xFF00B8D4).withOpacity(0.7),
            minimumSize: const Size.fromHeight(50),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/create': (context) => const CreateAccountScreen(),
        // Removed '/categories' from here as username and categoryType are required
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/expenses') {
          final username = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => ExpensesScreen(username: username),
          );
        } else if (settings.name == '/dashboard') {
          final username = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => DashboardScreen(username: username),
          );
        } else if (settings.name == '/categories') {
          final args = settings.arguments as Map<String, dynamic>;
          final username = args['username'] as String;
          final categoryType = args['categoryType'] as String;

          return MaterialPageRoute(
            builder: (context) => CategoryManagementScreen(
              username: username,
              categoryType: categoryType,
            ),
          );
        }
        return null;
      },
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color accentStart = const Color(0xFF00B8D4);
    final Color accentEnd = const Color(0xFF00E5FF);

    return Scaffold(
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [accentStart, accentEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: const Text(
            "Welcome",
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 28,
              letterSpacing: 1.2,
              color: Colors.white,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildGradientButton(
                context: context,
                text: "Log In",
                onPressed: () => Navigator.pushNamed(context, '/login'),
                gradientStart: accentStart,
                gradientEnd: accentEnd,
              ),
              const SizedBox(height: 28),
              _buildGradientButton(
                context: context,
                text: "Create Account",
                onPressed: () => Navigator.pushNamed(context, '/create'),
                gradientStart: accentStart,
                gradientEnd: accentEnd,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGradientButton({
    required BuildContext context,
    required String text,
    required VoidCallback onPressed,
    required Color gradientStart,
    required Color gradientEnd,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: gradientEnd.withOpacity(0.6),
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          padding: EdgeInsets.zero,
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [gradientStart, gradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: gradientEnd.withOpacity(0.4),
                offset: const Offset(0, 8),
                blurRadius: 16,
              ),
            ],
          ),
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
