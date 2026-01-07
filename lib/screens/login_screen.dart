import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_buttons.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_input_field.dart';
import 'create_account_screen.dart';
import 'package:provider/provider.dart'; // Added import for Provider
import '../services/auth_service.dart'; // Added import for AuthService

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await Provider.of<AuthService>(context, listen: false).login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      // Navigation is handled by AuthWrapper in main.dart
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Login Failed: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGuestLogin() async {
    setState(() => _isLoading = true);
    try {
      await Provider.of<AuthService>(context, listen: false).signInGuest();
      // Navigation handled by wrapper
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Guest Login Failed: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back Button
                    GestureDetector(
                      onTap: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                      child: const Icon(Icons.arrow_back, size: 28),
                    ),
                    const SizedBox(height: 32),

                    // Header
                    const Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryText,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Welcome back! Please enter your details.',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.primaryText,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Form
                    AuthInputField(
                      label: 'Username/Email',
                      hint: 'Enter username or email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),
                    AuthInputField(
                      label: 'Password',
                      hint: 'Enter password',
                      obscureText: true,
                      controller: _passwordController,
                    ),
                    const SizedBox(height: 40),

                    // Buttons
                    if (_isLoading)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      PrimaryButton(text: 'Log In', onPressed: _handleLogin),
                      const SizedBox(height: 16),
                      SecondaryButton(
                        text: 'Log In as Guest',
                        onPressed: _handleGuestLogin,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Sticky Footer
            AuthFooter(
              text: 'Don’t have an account?',
              actionText: 'Sign up',
              onActionTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateAccountScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
