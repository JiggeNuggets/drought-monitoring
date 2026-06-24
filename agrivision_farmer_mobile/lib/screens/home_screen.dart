import 'package:agrivision_farmer_mobile/models/analysis_result.dart';
import 'package:agrivision_farmer_mobile/models/soil_condition.dart';
import 'package:agrivision_farmer_mobile/screens/result_screen.dart';
import 'package:agrivision_farmer_mobile/state/app_state.dart';
import 'package:agrivision_farmer_mobile/theme/app_theme.dart';
import 'package:agrivision_farmer_mobile/widgets/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.onScanPressed, super.key});

  final VoidCallback onScanPressed;

  @override
  Widget build(BuildContext context) {
    final profileName = context.select((AppState state) => state.profile?.name);
    final fieldLocation = context.select(
      (AppState state) => state.profile?.fieldLocation,
    );
    final history = context.select((AppState state) => state.history);
    final backendStatus = context.select(
      (AppState state) => state.backendStatus,
    );
    final latest = history.isEmpty ? null : history.first;

    final recent = history.take(3).toList();

    return AppScaffold(
      title: 'Home',
      body: [
        _DashboardHero(
          profileName: profileName ?? 'Farmer',
          fieldLocation: fieldLocation ?? 'Field location not set',
          latest: latest,
          onScanPressed: onScanPressed,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.photo_camera,
                label: 'Total scans',
                value: history.length.toString(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricTile(
                icon: backendStatus == BackendStatus.online
                    ? Icons.cloud_done
                    : Icons.offline_bolt,
                label: 'Analysis',
                value: backendStatus == BackendStatus.online
                    ? 'Ready'
                    : 'Offline AI',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (latest == null)
          ProfessionalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.grass, color: AppTheme.forest, size: 34),
                const SizedBox(height: 12),
                Text('No scan yet', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Take a close soil photo to see condition, confidence, and a practical recommendation.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.mutedText,
                  ),
                ),
              ],
            ),
          )
        else
          _LatestRecommendation(result: latest),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent scans',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (recent.isEmpty)
          Text(
            'Your latest field observations will appear here.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.mutedText,
            ),
          )
        else
          ...recent.map(
            (result) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RecentScanTile(result: result),
            ),
          ),
      ],
    );
  }
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({
    required this.profileName,
    required this.fieldLocation,
    required this.latest,
    required this.onScanPressed,
  });

  final String profileName;
  final String fieldLocation;
  final AnalysisResult? latest;
  final VoidCallback onScanPressed;

  @override
  Widget build(BuildContext context) {
    final result = latest;
    final conditionColor = result?.condition.color ?? Colors.white;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.forestDark,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, $profileName',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.place,
                          size: 18,
                          color: Color(0xFFE8F4EA),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            fieldLocation,
                            style: const TextStyle(
                              color: Color(0xFFE8F4EA),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.eco, color: Colors.white, size: 32),
            ],
          ),
          const SizedBox(height: 24),
          if (result == null)
            const Text(
              'Scan soil to start your field condition record.',
              style: TextStyle(color: Colors.white, fontSize: 18, height: 1.3),
            )
          else ...[
            Text(
              result.condition.label,
              style: TextStyle(
                color: conditionColor == Colors.white
                    ? Colors.white
                    : result.condition.backgroundColor,
                fontSize: 46,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${result.confidencePercent}% confidence - ${_shortRisk(result)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: onScanPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.forestDark,
            ),
            icon: const Icon(Icons.camera_alt),
            label: const Text('Scan Soil'),
          ),
        ],
      ),
    );
  }

  String _shortRisk(AnalysisResult result) {
    switch (result.condition) {
      case SoilCondition.dry:
        return 'High Risk';
      case SoilCondition.moderate:
        return 'Moderate Risk';
      case SoilCondition.wet:
        return 'Low Risk';
    }
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.forest),
          const SizedBox(height: 12),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _LatestRecommendation extends StatelessWidget {
  const _LatestRecommendation({required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recommendation',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              RiskBadge(condition: result.condition, compact: true),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            result.recommendation,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.softSurface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.event_repeat, color: AppTheme.forest),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    result.nextScanSuggestion,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentScanTile extends StatelessWidget {
  const _RecentScanTile({required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(
      padding: const EdgeInsets.all(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ResultScreen(result: result)),
        );
      },
      child: Row(
        children: [
          Container(
            width: 10,
            height: 58,
            decoration: BoxDecoration(
              color: result.condition.color,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.condition.label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: result.condition.color,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('MMM d, h:mm a').format(result.timestamp.toLocal()),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${result.confidencePercent}%',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
