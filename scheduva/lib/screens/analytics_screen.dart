import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../providers/favourites_documents_provider.dart';
import '../providers/task_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final taskProvider = context.watch<TaskProvider>();
    final favProvider = context.watch<FavouritesDocumentsProvider>();

    final savedCount = favProvider.favouriteIds.length;
    final completedCount = taskProvider.completedCount;
    final pendingCount = taskProvider.pendingCount;
    final overdueCount = taskProvider.overdueCount;
    final upcoming = taskProvider.upcomingDeadlines;

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // KPI Grid
          Row(
            children: [
              _MetricCard(
                label: 'Saved Schemes',
                value: '$savedCount',
                icon: Icons.favorite_outline,
                color: AppColors.error,
              ),
              const SizedBox(width: 10),
              _MetricCard(
                label: 'Completed Tasks',
                value: '$completedCount',
                icon: Icons.check_circle_outline,
                color: AppColors.success,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _MetricCard(
                label: 'Pending Tasks',
                value: '$pendingCount',
                icon: Icons.pending_actions_outlined,
                color: AppColors.lightBlue,
              ),
              const SizedBox(width: 10),
              _MetricCard(
                label: 'Upcoming Deadlines',
                value: '${upcoming.length}',
                icon: Icons.event_outlined,
                color: AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Bar Chart Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Activity Overview',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.navyBlue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _BarChartPainter(
                        bars: [
                          _BarData('Saved', savedCount, AppColors.error),
                          _BarData('Done', completedCount, AppColors.success),
                          _BarData('Pending', pendingCount, AppColors.lightBlue),
                          _BarData('Overdue', overdueCount, AppColors.warning),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Progress Indicators Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Completion Progress',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.navyBlue,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _ProgressRow(
                    label: 'Tasks Completed',
                    percent: taskProvider.completionPercentage,
                    value: taskProvider.completionRate,
                    color: AppColors.navyBlue,
                  ),
                  const SizedBox(height: 14),
                  _ProgressRow(
                    label: 'Documents Ready',
                    percent: favProvider.documentCompletionPercentage,
                    value: favProvider.documentCompletionRate,
                    color: AppColors.lightBlue,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Upcoming Deadlines List
          Text(
            'Upcoming Deadlines',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No upcoming task deadlines right now.'),
              ),
            )
          else
            ...upcoming.map(
              (task) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.skyBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.schedule_rounded,
                      color: AppColors.navyBlue,
                      size: 20,
                    ),
                  ),
                  title: Text(task.name, style: theme.textTheme.titleSmall),
                  trailing: Text(
                    DateFormat('dd MMM yyyy').format(task.dueDate),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.lightBlue,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyBlue,
                      ),
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.percent,
    required this.value,
    required this.color,
  });

  final String label;
  final int percent;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.slateText,
              ),
            ),
            Text(
              '$percent%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: AppColors.skyBlue,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _BarData {
  const _BarData(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({required this.bars});

  final List<_BarData> bars;

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = bars.fold<int>(
      1,
      (prev, b) => b.value > prev ? b.value : prev,
    );
    const labelHeight = 24.0;
    const topPadding = 22.0;
    final chartHeight = size.height - labelHeight - topPadding;
    final slotWidth = size.width / bars.length;
    final barWidth = slotWidth * 0.48;

    final axisPaint = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(0, size.height - labelHeight),
      Offset(size.width, size.height - labelHeight),
      axisPaint,
    );

    for (var i = 0; i < bars.length; i++) {
      final bar = bars[i];
      final barHeight = (bar.value / maxVal) * chartHeight;
      final left = i * slotWidth + (slotWidth - barWidth) / 2;
      final top = size.height - labelHeight - barHeight;

      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      canvas.drawRRect(rect, Paint()..color = bar.color);

      // Value text
      final valuePainter = TextPainter(
        text: TextSpan(
          text: '${bar.value}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.navyBlue,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      valuePainter.paint(
        canvas,
        Offset(left + (barWidth - valuePainter.width) / 2, top - 18),
      );

      // Label text
      final labelPainter = TextPainter(
        text: TextSpan(
          text: bar.label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.mutedText,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      labelPainter.paint(
        canvas,
        Offset(
          left + (barWidth - labelPainter.width) / 2,
          size.height - labelHeight + 6,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.bars != bars;
}
