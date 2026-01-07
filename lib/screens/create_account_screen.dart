import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_buttons.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_input_field.dart';
import 'login_screen.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? selectedGender;
  bool _isLoading = false;

  Future<void> _handleSignUp() async {
    if (_usernameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _ageController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        selectedGender == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final int? age = int.tryParse(_ageController.text);
    if (age == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a valid age')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await Provider.of<AuthService>(context, listen: false).signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        username: _usernameController.text.trim(),
        age: age,
        gender: selectedGender!,
      );
      // Navigation handled by wrapper
      if (mounted) {
        // Optionally pop if pushed, or just wait for wrapper replacement
        // Since we are likely replacing or coming from Login, the Wrapper will just show Home.
        // However, if we PUSHED here, we might want to pop until first.
        // But main.dart wrapper handles the "Home" vs "Login" switching at the root.
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Sign Up Failed: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGuestLogin() async {
    setState(() => _isLoading = true);
    try {
      await Provider.of<AuthService>(context, listen: false).signInGuest();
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
        bottom: false, // Let the footer handle the bottom safe area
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
                        // TODO: Implement back functionality
                        Navigator.maybePop(context);
                      },
                      child: const Icon(Icons.arrow_back, size: 28),
                    ),
                    const SizedBox(height: 32),

                    // Header
                    const Text(
                      'Create your Account',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryText,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Start meeting new people safely.',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.primaryText,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Form
                    AuthInputField(
                      label: 'Username',
                      hint: 'Username',
                      controller: _usernameController,
                    ),
                    const SizedBox(height: 20),
                    AuthInputField(
                      label: 'Email Address',
                      hint: 'Enter email address',
                      keyboardType: TextInputType.emailAddress,
                      controller: _emailController,
                    ),
                    const SizedBox(height: 20),

                    // Row: Age & Gender
                    Row(
                      children: [
                        Expanded(
                          child: AuthInputField(
                            label: 'Age',
                            hint: 'Enter age',
                            keyboardType: TextInputType.number,
                            controller: _ageController,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Gender',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.primaryText,
                                ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                value: selectedGender,
                                icon: const Icon(Icons.keyboard_arrow_down),
                                decoration: const InputDecoration(
                                  hintText: 'Select Gender',
                                  hintStyle: TextStyle(color: Colors.grey),
                                ),
                                items: ['Male', 'Female', 'Non-binary', 'Other']
                                    .map(
                                      (gender) => DropdownMenuItem(
                                        value: gender,
                                        child: Text(gender),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    selectedGender = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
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
                      PrimaryButton(
                        text: 'Create account',
                        onPressed: _handleSignUp,
                      ),
                      const SizedBox(height: 16),
                      SecondaryButton(
                        text: 'Sign in as Guest',
                        onPressed: _handleGuestLogin,
                      ),
                    ],
                    const SizedBox(
                      height: 40,
                    ), // Spacing before footer if content is long
                  ],
                ),
              ),
            ),
            // Sticky Footer
            AuthFooter(
              text: 'Already have account?',
              actionText: 'Login',
              onActionTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
