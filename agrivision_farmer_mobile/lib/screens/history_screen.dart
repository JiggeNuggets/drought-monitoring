import 'dart:io';

import 'package:agrivision_farmer_mobile/models/analysis_result.dart';
import 'package:agrivision_farmer_mobile/screens/result_screen.dart';
import 'package:agrivision_farmer_mobile/state/app_state.dart';
import 'package:agrivision_farmer_mobile/theme/app_theme.dart';
import 'package:agrivision_farmer_mobile/widgets/design_system.dart';
import 'package:agrivision_farmer_mobile/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.select((AppState state) => state.history);
    final entries = _buildHistoryEntries(history);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan History'),
        actions: [
          if (history.isNotEmpty)
            TextButton.icon(
              onPressed: () => _confirmClearHistory(context),
              icon: const Icon(Icons.delete_sweep, size: 18),
              label: const Text('Clear'),
            ),
        ],
      ),
      body: history.isEmpty
          ? const EmptyState(
              icon: Icons.history,
              title: 'No saved scans yet',
              message:
                  'Completed soil analyses will appear here with date and time.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                if (entry.date != null) {
                  return Padding(
                    padding: EdgeInsets.only(
                      left: 4,
                      top: index == 0 ? 0 : 18,
                      bottom: 10,
                    ),
                    child: Text(
                      _dateHeading(entry.date!),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HistoryItem(
                    result: entry.result!,
                    onDelete: () => _confirmDeleteScan(context, entry.result!),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _confirmDeleteScan(
    BuildContext context,
    AnalysisResult result,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete this scan?'),
          content: const Text(
            'This removes the scan from local history on this phone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }
    await context.read<AppState>().deleteHistoryResult(result);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Scan removed from history.')));
  }

  Future<void> _confirmClearHistory(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear scan history?'),
          content: const Text(
            'This removes all saved scans from local history on this phone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear All'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }
    await context.read<AppState>().clearScanHistory();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Scan history cleared.')));
  }

  List<_HistoryEntry> _buildHistoryEntries(List<AnalysisResult> history) {
    final sorted = [...history]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final entries = <_HistoryEntry>[];
    DateTime? activeDate;

    for (final result in sorted) {
      final local = result.timestamp.toLocal();
      final date = DateTime(local.year, local.month, local.day);
      if (activeDate != date) {
        activeDate = date;
        entries.add(_HistoryEntry.date(date));
      }
      entries.add(_HistoryEntry.result(result));
    }

    return entries;
  }

  String _dateHeading(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) {
      return 'Today';
    }
    if (date == yesterday) {
      return 'Yesterday';
    }
    return DateFormat('MMM d, yyyy').format(date);
  }
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({required this.result, required this.onDelete});

  final AnalysisResult result;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ResultScreen(result: result)),
        );
      },
      child: ProfessionalCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 82,
                    height: 82,
                    child: _HistoryImage(result: result),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.schedule, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            DateFormat(
                              'h:mm a',
                            ).format(result.timestamp.toLocal()),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ConditionBadge(
                            condition: result.condition,
                            compact: true,
                          ),
                          RiskBadge(condition: result.condition, compact: true),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${result.confidencePercent}% confidence',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      tooltip: 'Delete scan',
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.softSurface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.actionPriority,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    result.recommendation,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryEntry {
  const _HistoryEntry._({this.date, this.result});

  final DateTime? date;
  final AnalysisResult? result;

  factory _HistoryEntry.date(DateTime date) => _HistoryEntry._(date: date);

  factory _HistoryEntry.result(AnalysisResult result) =>
      _HistoryEntry._(result: result);
}

class _HistoryImage extends StatelessWidget {
  const _HistoryImage({required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    final localFile = File(result.imagePath);
    final imageUrl = result.imageUrl;
    final cacheSize = (82 * MediaQuery.devicePixelRatioOf(context)).round();

    if (localFile.existsSync()) {
      return Image.file(
        localFile,
        fit: BoxFit.cover,
        cacheWidth: cacheSize,
        cacheHeight: cacheSize,
      );
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        cacheWidth: cacheSize,
        cacheHeight: cacheSize,
      );
    }

    return Container(
      color: const Color(0xFFF5EBDD),
      child: const Icon(Icons.image_not_supported),
    );
  }
}
