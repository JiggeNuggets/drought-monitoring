import 'dart:io';

import 'package:agrivision_farmer_mobile/models/analysis_result.dart';
import 'package:agrivision_farmer_mobile/theme/app_theme.dart';
import 'package:agrivision_farmer_mobile/widgets/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({required this.result, super.key});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Soil Result',
      body: [
        _ResultHero(result: result),
        const SizedBox(height: 16),
        _PrimaryGuidanceCard(
          icon: Icons.task_alt,
          title: 'Recommendation',
          body: result.recommendation,
          color: result.condition.color,
        ),
        const SizedBox(height: 12),
        _PrimaryGuidanceCard(
          icon: Icons.lightbulb,
          title: 'Insight',
          body: result.insight,
          color: AppTheme.forest,
          subtle: true,
        ),
        const SizedBox(height: 16),
        _SupportGrid(result: result),
        const SizedBox(height: 12),
        _NoteCard(
          icon: Icons.analytics,
          title: 'Confidence Note',
          body: result.confidenceNote,
        ),
        const SizedBox(height: 12),
        _NoteCard(
          icon: Icons.info_outline,
          title: 'Limitation Note',
          body: result.limitationNote,
        ),
      ],
    );
  }
}

class _ResultHero extends StatelessWidget {
  const _ResultHero({required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: 1.12, child: _ResultImage(result: result)),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Soil Condition',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      result.condition.label,
                      style: TextStyle(
                        color: result.condition.color,
                        fontSize: 46,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
              RiskBadge(condition: result.condition),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ResultMetricCard(
                  label: 'Confidence',
                  value: '${result.confidencePercent}%',
                  color: result.condition.color,
                  icon: Icons.speed,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ResultMetricCard(
                  label: 'Action',
                  value: result.actionPriority,
                  color: AppTheme.forest,
                  icon: Icons.priority_high,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.schedule, size: 18, color: AppTheme.mutedText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  DateFormat(
                    'MMM d, yyyy - h:mm a',
                  ).format(result.timestamp.toLocal()),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (result.fieldLocation.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.place, size: 18, color: AppTheme.mutedText),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    result.fieldLocation,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultImage extends StatelessWidget {
  const _ResultImage({required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    final localFile = File(result.imagePath);
    final imageUrl = result.imageUrl;
    final imageWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: localFile.existsSync()
          ? Image.file(localFile, fit: BoxFit.cover, cacheWidth: imageWidth)
          : imageUrl != null && imageUrl.isNotEmpty
          ? Image.network(imageUrl, fit: BoxFit.cover, cacheWidth: imageWidth)
          : Container(
              color: const Color(0xFFF5EBDD),
              child: const Icon(Icons.image_not_supported, size: 48),
            ),
    );
  }
}

class _PrimaryGuidanceCard extends StatelessWidget {
  const _PrimaryGuidanceCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
    this.subtle = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(
      backgroundColor: subtle ? AppTheme.surface : color.withValues(alpha: 0.08),
      borderColor: subtle ? AppTheme.border : color.withValues(alpha: 0.22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: subtle ? FontWeight.w500 : FontWeight.w700,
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

class _SupportGrid extends StatelessWidget {
  const _SupportGrid({required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SupportRow(
          icon: Icons.shield_outlined,
          label: 'Risk Level',
          value: result.riskLevel,
        ),
        const SizedBox(height: 10),
        _SupportRow(
          icon: Icons.event_repeat,
          label: 'Next Scan Suggestion',
          value: result.nextScanSuggestion,
        ),
      ],
    );
  }
}

class _SupportRow extends StatelessWidget {
  const _SupportRow({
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.forest),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 5),
                Text(value, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(
      padding: const EdgeInsets.all(16),
      backgroundColor: AppTheme.softSurface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.forest),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(body, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
