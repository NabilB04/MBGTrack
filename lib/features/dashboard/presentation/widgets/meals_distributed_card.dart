// MBGTrack — MealsDistributedCard.
//
// Distribution counter card with rolling totals (today / WTD / MTD / YTD)
// and a 7-day sparkline. Mock data feeds the trend; Phase 5 will swap in
// the live `/aggregates/daily/...` projection.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/meals_distributed.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/dashboard_card.dart';

class MealsDistributedCard extends StatelessWidget {
  const MealsDistributedCard({super.key, required this.data, this.onTap});

  final MealsDistributed data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deltaColor = data.isUp ? AppColors.success : AppColors.danger;
    final deltaIcon = data.isUp ? Icons.trending_up : Icons.trending_down;
    final deltaLabel =
        '${data.isUp ? '+' : ''}${data.deltaVsYesterdayPct.toStringAsFixed(1)}%';

    return DashboardCard(
      title: 'Total Porsi Tersalurkan',
      subtitle: 'Dibanding kemarin',
      leading: const Icon(Icons.restaurant_menu, color: AppColors.primary, size: 22),
      trailing: DashboardChip(
        label: deltaLabel,
        icon: deltaIcon,
        color: deltaColor,
      ),
      onTap: onTap,
      semanticLabel:
          'Porsi hari ini ${_fmt(data.today)}. Perubahan $deltaLabel dibanding kemarin.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            _fmt(data.today),
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'porsi hari ini',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 56,
            child: _Sparkline(values: data.weeklyTrend, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: _RollingTile(label: 'Pekan', value: _fmt(data.weekToDate)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _RollingTile(label: 'Bulan', value: _fmt(data.monthToDate)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _RollingTile(label: 'Tahun', value: _fmt(data.yearToDate)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RollingTile extends StatelessWidget {
  const _RollingTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

class _Sparkline extends StatelessWidget {
  const _Sparkline({required this.values, required this.color});
  final List<int> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) {
      return const SizedBox.shrink();
    }
    return CustomPaint(
      painter: _SparklinePainter(values: values, color: color),
      size: Size.infinite,
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.values, required this.color});
  final List<int> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final minV = values.reduce((a, b) => a < b ? a : b);
    final span = (maxV - minV).clamp(1, 1 << 30);
    final dx = size.width / (values.length - 1);

    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = dx * i;
      final norm = (values[i] - minV) / span;
      final y = size.height - norm * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            color.withValues(alpha: 0.25),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

String _fmt(int v) {
  final s = v.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final fromEnd = s.length - i;
    if (i > 0 && fromEnd % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return buf.toString();
}
