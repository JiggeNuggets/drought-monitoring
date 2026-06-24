import 'package:agrivision_farmer_mobile/models/farmer_profile.dart';
import 'package:agrivision_farmer_mobile/screens/auth/login_screen.dart';
import 'package:agrivision_farmer_mobile/state/app_state.dart';
import 'package:agrivision_farmer_mobile/theme/app_theme.dart';
import 'package:agrivision_farmer_mobile/widgets/design_system.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _locationController;
  late final TextEditingController _backendUrlController;
  bool _isEditingProfile = false;
  bool _isSavingProfile = false;
  bool _isSavingService = false;

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppState>();
    final profile = appState.profile;
    _nameController = TextEditingController(text: profile?.name ?? '');
    _phoneController = TextEditingController(text: profile?.phoneNumber ?? '');
    _emailController = TextEditingController(text: profile?.emailAddress ?? '');
    _locationController = TextEditingController(
      text: profile?.fieldLocation ?? '',
    );
    _backendUrlController = TextEditingController(text: appState.backendUrl);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _backendUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profile = appState.profile;

    return AppScaffold(
      title: 'Profile',
      body: [
        _ProfileHeader(
          profile: profile,
          isEditing: _isEditingProfile,
          onEdit: _startEditingProfile,
        ),
        const SizedBox(height: 16),
        ProfessionalCard(
          child: Form(
            key: _formKey,
            child: _isEditingProfile
                ? _EditableProfileFields(
                    nameController: _nameController,
                    phoneController: _phoneController,
                    emailController: _emailController,
                    locationController: _locationController,
                    isSaving: _isSavingProfile,
                    onCancel: _cancelEditingProfile,
                    onSave: _saveProfile,
                    requiredValidator: _required,
                    emailValidator: _email,
                  )
                : _ProfileInfo(profile: profile, onEdit: _startEditingProfile),
          ),
        ),
        const SizedBox(height: 16),
        ProfessionalCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Analysis Service Address',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Used when online analysis is available. Soil scans still work on this phone when it is unavailable.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.mutedText,
                ),
              ),
              const SizedBox(height: 14),
              _ServiceStatusPill(status: appState.backendStatus),
              const SizedBox(height: 14),
              TextFormField(
                controller: _backendUrlController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.router),
                  labelText: 'Service address',
                  helperText: 'Example: http://192.168.1.20:8001',
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 14),
              SecondaryButton(
                label: _isSavingService ? 'Checking...' : 'Save and Check',
                icon: Icons.sync,
                onPressed: _isSavingService ? null : _saveBackendUrl,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const ProfessionalCard(
          child: _OfflineStatus(),
        ),
        const SizedBox(height: 18),
        SecondaryButton(
          label: 'Logout',
          icon: Icons.logout,
          onPressed: _logout,
        ),
      ],
    );
  }

  void _startEditingProfile() {
    setState(() => _isEditingProfile = true);
  }

  void _cancelEditingProfile() {
    _resetProfileControllers(context.read<AppState>().profile);
    setState(() => _isEditingProfile = false);
  }

  void _resetProfileControllers(FarmerProfile? profile) {
    _nameController.text = profile?.name ?? '';
    _phoneController.text = profile?.phoneNumber ?? '';
    _emailController.text = profile?.emailAddress ?? '';
    _locationController.text = profile?.fieldLocation ?? '';
  }

  String? _required(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Please complete this field.';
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

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSavingProfile = true);
    final appState = context.read<AppState>();
    final currentPassword = appState.profile?.password ?? '';
    final saved = await appState.updateProfile(
      FarmerProfile(
        name: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        emailAddress: _emailController.text.trim(),
        fieldLocation: _locationController.text.trim(),
        password: currentPassword,
      ),
    );

    if (!mounted) {
      return;
    }
    setState(() {
      _isSavingProfile = false;
      if (saved) {
        _isEditingProfile = false;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Profile changes saved.'
              : 'Please complete your profile before saving.',
        ),
      ),
    );
  }

  Future<void> _saveBackendUrl() async {
    setState(() => _isSavingService = true);
    await context.read<AppState>().updateBackendUrl(_backendUrlController.text);
    if (!mounted) {
      return;
    }
    setState(() => _isSavingService = false);
  }

  Future<void> _logout() async {
    await context.read<AppState>().logout();
    if (!mounted) {
      return;
    }
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(LoginScreen.routeName, (route) => false);
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.profile,
    required this.isEditing,
    required this.onEdit,
  });

  final FarmerProfile? profile;
  final bool isEditing;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(
      backgroundColor: AppTheme.forestDark,
      borderColor: AppTheme.forestDark,
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 34),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile?.name ?? 'Farmer',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile?.fieldLocation ?? 'Field location',
                  style: const TextStyle(color: Color(0xFFE8F4EA)),
                ),
              ],
            ),
          ),
          if (!isEditing)
            IconButton(
              tooltip: 'Edit profile',
              onPressed: onEdit,
              color: Colors.white,
              icon: const Icon(Icons.edit),
            ),
        ],
      ),
    );
  }
}

class _ProfileInfo extends StatelessWidget {
  const _ProfileInfo({required this.profile, required this.onEdit});

  final FarmerProfile? profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Farmer Details',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profile'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        InfoRow(
          icon: Icons.person,
          label: 'Name',
          value: profile?.name ?? 'Not set',
        ),
        const SizedBox(height: 16),
        InfoRow(
          icon: Icons.phone,
          label: 'Phone',
          value: profile?.phoneNumber ?? 'Not set',
        ),
        const SizedBox(height: 16),
        InfoRow(
          icon: Icons.mail,
          label: 'Email',
          value: profile?.emailAddress ?? 'Not set',
        ),
        const SizedBox(height: 16),
        InfoRow(
          icon: Icons.place,
          label: 'Field Location',
          value: profile?.fieldLocation ?? 'Not set',
        ),
      ],
    );
  }
}

class _EditableProfileFields extends StatelessWidget {
  const _EditableProfileFields({
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.locationController,
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
    required this.requiredValidator,
    required this.emailValidator,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController locationController;
  final bool isSaving;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final String? Function(String?) requiredValidator;
  final String? Function(String?) emailValidator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Edit Farmer Details', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Update the details saved for soil scans.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.mutedText,
          ),
        ),
        const SizedBox(height: 16),
        _ProfileTextField(
          controller: nameController,
          label: 'Farmer name',
          icon: Icons.person,
          keyboardType: TextInputType.name,
          validator: requiredValidator,
        ),
        const SizedBox(height: 12),
        _ProfileTextField(
          controller: phoneController,
          label: 'Phone number',
          icon: Icons.phone,
          keyboardType: TextInputType.phone,
          validator: requiredValidator,
        ),
        const SizedBox(height: 12),
        _ProfileTextField(
          controller: emailController,
          label: 'Email address',
          icon: Icons.mail,
          keyboardType: TextInputType.emailAddress,
          validator: emailValidator,
        ),
        const SizedBox(height: 12),
        _ProfileTextField(
          controller: locationController,
          label: 'Field location',
          icon: Icons.place,
          validator: requiredValidator,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: 'Cancel',
                onPressed: isSaving ? null : onCancel,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: isSaving ? 'Saving...' : 'Save Changes',
                onPressed: isSaving ? null : onSave,
                isLoading: isSaving,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileTextField extends StatelessWidget {
  const _ProfileTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
      ),
    );
  }
}

class _OfflineStatus extends StatelessWidget {
  const _OfflineStatus();

  @override
  Widget build(BuildContext context) {
    return InfoRow(
      icon: Icons.offline_bolt,
      label: 'Offline AI Status',
      value: 'Ready for soil scans on this phone',
    );
  }
}

class _ServiceStatusPill extends StatelessWidget {
  const _ServiceStatusPill({required this.status});

  final BackendStatus status;

  @override
  Widget build(BuildContext context) {
    final isOnline = status == BackendStatus.online;
    final isChecking = status == BackendStatus.checking;
    final color = isOnline
        ? AppTheme.forest
        : isChecking
        ? Colors.amber.shade800
        : Colors.redAccent;
    final label = isOnline
        ? 'Online analysis ready'
        : isChecking
        ? 'Checking online analysis'
        : 'Online analysis unavailable. Offline AI is ready.';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            isOnline ? Icons.check_circle : Icons.error_outline,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
