import 'dart:io';

import 'package:agrivision_farmer_mobile/models/analysis_result.dart';
import 'package:agrivision_farmer_mobile/screens/result_screen.dart';
import 'package:agrivision_farmer_mobile/services/soil_image_validator.dart';
import 'package:agrivision_farmer_mobile/state/app_state.dart';
import 'package:agrivision_farmer_mobile/theme/app_theme.dart';
import 'package:agrivision_farmer_mobile/widgets/design_system.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  String? _localError;
  String? _invalidScanTitle;
  String? _invalidScanMessage;

  @override
  Widget build(BuildContext context) {
    final isAnalyzing = context.select((AppState state) => state.isAnalyzing);
    final errorMessage = context.select((AppState state) => state.errorMessage);
    final backendStatus = context.select(
      (AppState state) => state.backendStatus,
    );
    final offlineAiAvailable = context.select(
      (AppState state) => state.offlineAiAvailable,
    );

    return AppScaffold(
      title: 'Scan Soil',
      body: [
        const PageHeader(
          icon: Icons.document_scanner,
          title: 'Scan visible soil',
          subtitle:
              'Take a clear close-up photo of the soil surface for condition and drought risk guidance.',
        ),
        const SizedBox(height: 16),
        const _InstructionCard(),
        const SizedBox(height: 16),
        _ScanModeStatus(
          backendStatus: backendStatus,
          offlineAiAvailable: offlineAiAvailable,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _PickSourceButton(
                icon: Icons.photo_camera,
                title: 'Camera',
                subtitle: 'Take photo',
                onPressed: isAnalyzing
                    ? null
                    : () => _pickImage(ImageSource.camera),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PickSourceButton(
                icon: Icons.photo_library,
                title: 'Gallery',
                subtitle: 'Choose image',
                onPressed: isAnalyzing
                    ? null
                    : () => _pickImage(ImageSource.gallery),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _ImagePreview(image: _selectedImage),
        const SizedBox(height: 16),
        if (_localError != null || errorMessage != null) ...[
          _InlineError(message: _localError ?? errorMessage ?? ''),
          const SizedBox(height: 16),
        ],
        if (_invalidScanTitle != null && _invalidScanMessage != null) ...[
          _InvalidScanCard(
            title: _invalidScanTitle!,
            message: _invalidScanMessage!,
            onRetake: isAnalyzing
                ? null
                : () => _pickImage(ImageSource.camera),
            onChooseAnother: isAnalyzing
                ? null
                : () => _pickImage(ImageSource.gallery),
          ),
          const SizedBox(height: 16),
        ],
        PrimaryButton(
          label: isAnalyzing
              ? 'Analyzing Soil Condition...'
              : 'Analyze Soil Condition',
          icon: Icons.search,
          onPressed: _selectedImage == null || isAnalyzing ? null : _analyze,
          isLoading: isAnalyzing,
        ),
      ],
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() {
      _localError = null;
      _invalidScanTitle = null;
      _invalidScanMessage = null;
    });
    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 1600,
      );
      if (image == null) {
        return;
      }
      setState(() => _selectedImage = image);
    } catch (_) {
      setState(() {
        _localError =
            'Unable to open ${source == ImageSource.camera ? 'camera' : 'gallery'}. Please check app permissions.';
      });
    }
  }

  Future<void> _analyze() async {
    final image = _selectedImage;
    if (image == null) {
      return;
    }

    AnalysisResult result;
    try {
      result = await context.read<AppState>().analyzePhoto(image);
    } on SoilImageValidationException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _localError = null;
        _invalidScanTitle = error.title;
        _invalidScanMessage = error.message;
      });
      return;
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _localError = error.toString());
      return;
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ResultScreen(result: result)),
    );
  }
}

class _InstructionCard extends StatelessWidget {
  const _InstructionCard();

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(
      backgroundColor: AppTheme.softSurface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.forest.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.grass, color: AppTheme.forest),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Photo guide', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                const Text(
                  'Capture only the soil surface. Avoid screens, hands, plants-only images, tools, floors, roads, or random objects.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4E0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dry.withValues(alpha: 0.24)),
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

class _InvalidScanCard extends StatelessWidget {
  const _InvalidScanCard({
    required this.title,
    required this.message,
    required this.onRetake,
    required this.onChooseAnother,
  });

  final String title;
  final String message;
  final VoidCallback? onRetake;
  final VoidCallback? onChooseAnother;

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE4E0),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.warning_amber,
                  color: Color(0xFFB42318),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(message),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Retake Photo',
                  icon: Icons.photo_camera,
                  onPressed: onRetake,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SecondaryButton(
                  label: 'Choose Another Image',
                  icon: Icons.photo_library,
                  onPressed: onChooseAnother,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScanModeStatus extends StatelessWidget {
  const _ScanModeStatus({
    required this.backendStatus,
    required this.offlineAiAvailable,
  });

  final BackendStatus backendStatus;
  final bool offlineAiAvailable;

  @override
  Widget build(BuildContext context) {
    final serviceOnline = backendStatus == BackendStatus.online;
    final color = serviceOnline ? AppTheme.forest : Colors.amber.shade900;
    final title = serviceOnline
        ? 'Analysis service online'
        : 'Offline AI scan available';
    final message = serviceOnline
        ? 'Scans can use the analysis service. Offline AI is also ready if the service becomes unavailable.'
        : offlineAiAvailable
        ? 'Online sync unavailable. Soil scans can still run on this phone and save to local history.'
        : 'Online sync unavailable. Check the analysis service address before scanning.';

    return ProfessionalCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            serviceOnline ? Icons.cloud_done : Icons.offline_bolt,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(message),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickSourceButton extends StatelessWidget {
  const _PickSourceButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(
      padding: const EdgeInsets.all(16),
      onTap: onPressed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.forest.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppTheme.forest),
          ),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.image});

  final XFile? image;

  @override
  Widget build(BuildContext context) {
    final cacheWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round();

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE7DDCF)),
        ),
        clipBehavior: Clip.antiAlias,
        child: image == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image_search, size: 54, color: AppTheme.forest),
                  SizedBox(height: 12),
                  Text(
                    'Photo preview',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28),
                    child: Text(
                      'Choose camera or gallery to begin.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              )
            : Image.file(
                File(image!.path),
                fit: BoxFit.cover,
                cacheWidth: cacheWidth,
              ),
      ),
    );
  }
}
