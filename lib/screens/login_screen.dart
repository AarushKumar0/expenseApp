import 'package:expenses/screens/create_account.dart';
import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final user = await DatabaseHelper.instance.getAccount(usernameController.text.trim());
      if (user.password == passwordController.text) {
        setState(() => _loading = false);
        Navigator.pushReplacementNamed(context, '/expenses', arguments: user.username);
      } else {
        setState(() {
          _loading = false;
          _error = "Incorrect password.";
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _error = "Account not found.";
      });
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  final Color backgroundColor = const Color(0xFF121026);
  final Color cyanAccent = const Color(0xFF00E5FF);
  final Color deepPurpleAccent = const Color(0xFF673AB7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Neon glowing lock icon
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: deepPurpleAccent.withOpacity(0.8),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Icon(Icons.lock_outline, size: 80, color: deepPurpleAccent),
              ),
              const SizedBox(height: 20),

              // Welcome text with glow
              Text(
                'Welcome Back',
                style: TextStyle(
                  color: cyanAccent,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: cyanAccent.withOpacity(0.7),
                      blurRadius: 12,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Card container with form
              Card(
                color: const Color(0xFF1B1A2E),
                elevation: 16,
                shadowColor: deepPurpleAccent.withOpacity(0.7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Username input
                        TextFormField(
                          controller: usernameController,
                          style: TextStyle(color: cyanAccent, fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            labelText: 'Username',
                            labelStyle: TextStyle(color: cyanAccent),
                            prefixIcon: Icon(Icons.person_outline, color: cyanAccent),
                            filled: true,
                            fillColor: const Color(0xFF252547),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: deepPurpleAccent, width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: cyanAccent, width: 3),
                            ),
                          ),
                          validator: (val) => val == null || val.isEmpty ? 'Enter username' : null,
                        ),

                        const SizedBox(height: 20),

                        // Password input
                        TextFormField(
                          controller: passwordController,
                          obscureText: true,
                          style: TextStyle(color: cyanAccent, fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: TextStyle(color: cyanAccent),
                            prefixIcon: Icon(Icons.lock_outline, color: cyanAccent),
                            filled: true,
                            fillColor: const Color(0xFF252547),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: deepPurpleAccent, width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: cyanAccent, width: 3),
                            ),
                          ),
                          validator: (val) => val == null || val.isEmpty ? 'Enter password' : null,
                        ),

                        const SizedBox(height: 26),

                        // Animated error message
                        if (_error != null)
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              _error!,
                              key: ValueKey(_error),
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),

                        if (_error != null) const SizedBox(height: 12),

                        // Login button or loading spinner
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: _loading
                              ? Center(
                                  child: CircularProgressIndicator(
                                    color: deepPurpleAccent,
                                  ),
                                )
                              : ElevatedButton(
                                  onPressed: _login,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    backgroundColor: deepPurpleAccent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    shadowColor: deepPurpleAccent.withOpacity(0.7),
                                    elevation: 10,
                                  ),
                                  child: const Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          color: Colors.deepPurpleAccent,
                                          blurRadius: 6,
                                          offset: Offset(0, 0),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                        ),

                        const SizedBox(height: 14),

                        // Sign up text button
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacementNamed(context, '/create');
                          },
                          child: Text(
                            "Don't have an account? Sign up",
                            style: TextStyle(
                              color: cyanAccent,
                              fontWeight: FontWeight.w600,
                              shadows: [
                                Shadow(
                                  color: cyanAccent,
                                  blurRadius: 4,
                                  offset: Offset(0, 0),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
