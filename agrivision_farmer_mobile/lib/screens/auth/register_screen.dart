import 'package:agrivision_farmer_mobile/models/farmer_profile.dart';
import 'package:agrivision_farmer_mobile/screens/auth/login_screen.dart';
import 'package:agrivision_farmer_mobile/screens/shell_screen.dart';
import 'package:agrivision_farmer_mobile/state/app_state.dart';
import 'package:agrivision_farmer_mobile/theme/app_theme.dart';
import 'package:agrivision_farmer_mobile/widgets/design_system.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  static const routeName = '/register';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _locationController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = context.watch<AppState>().errorMessage;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
          children: [
            const _RegisterHeader(),
            const SizedBox(height: 24),
            if (error != null) ...[
              _RegisterError(message: error),
              const SizedBox(height: 16),
            ],
            ProfessionalCard(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FormGroupTitle(
                      icon: Icons.lock,
                      title: 'Account Details',
                      caption: 'Use these details when logging in.',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: Icon(Icons.mail),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: _email,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                      ),
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if ((value ?? '').length < 6) {
                          return 'Use at least 6 characters for your password.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmPasswordController,
                      decoration: InputDecoration(
                        labelText: 'Confirm password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _obscureConfirmPassword
                              ? 'Show password'
                              : 'Hide password',
                          onPressed: () => setState(
                            () => _obscureConfirmPassword =
                                !_obscureConfirmPassword,
                          ),
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                      ),
                      obscureText: _obscureConfirmPassword,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if ((value ?? '').isEmpty) {
                          return 'Please type your password again.';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    _FormGroupTitle(
                      icon: Icons.person,
                      title: 'Farmer Details',
                      caption: 'Saved locally for your scan records.',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Farmer name',
                        prefixIcon: Icon(Icons.person),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          _required(value, 'Please enter your name.'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        prefixIcon: Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          _required(value, 'Please enter your phone number.'),
                    ),
                    const SizedBox(height: 24),
                    _FormGroupTitle(
                      icon: Icons.place,
                      title: 'Field Details',
                      caption: 'Shown on your dashboard and scan history.',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Field or barangay location',
                        prefixIcon: Icon(Icons.place),
                      ),
                      textInputAction: TextInputAction.done,
                      validator: (value) => _required(
                        value,
                        'Please enter your field or barangay location.',
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Create Account',
                      onPressed: _register,
                      isLoading: _isSubmitting,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () {
                      context.read<AppState>().clearError();
                      Navigator.of(
                        context,
                      ).pushReplacementNamed(LoginScreen.routeName);
                    },
              child: const Text('Already have an account? Login'),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value, String message) {
    if ((value ?? '').trim().isEmpty) {
      return message;
    }
    return null;
  }

  String? _email(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!FarmerProfile.isValidEmail(text)) {
      return 'Enter a valid email address, like farmer@example.com.';
    }
    return null;
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);
    final profile = FarmerProfile(
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      emailAddress: _emailController.text.trim(),
      fieldLocation: _locationController.text.trim(),
      password: _passwordController.text,
    );
    final success = await context.read<AppState>().register(profile);
    if (!mounted) {
      return;
    }
    setState(() => _isSubmitting = false);
    if (!success) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(ShellScreen.routeName);
  }
}

class _RegisterHeader extends StatelessWidget {
  const _RegisterHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppTheme.forest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.eco, size: 34, color: Colors.white),
        ),
        const SizedBox(height: 18),
        Text(
          'Create farmer account',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Register once, then scan visible soil condition from your field.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppTheme.mutedText,
          ),
        ),
      ],
    );
  }
}

class _FormGroupTitle extends StatelessWidget {
  const _FormGroupTitle({
    required this.icon,
    required this.title,
    required this.caption,
  });

  final IconData icon;
  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.forest),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 3),
              Text(
                caption,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RegisterError extends StatelessWidget {
  const _RegisterError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4E0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dry.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppTheme.dry),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
