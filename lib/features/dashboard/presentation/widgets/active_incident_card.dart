// MBGTrack — ActiveIncidentCard.
//
// Surfaces the worst open incident in scope with severity, category,
// title, description preview, and an open-count badge for context.
// Tap navigates to the incident detail page (Phase 6); the card itself
// stays read-only so the home page never enters a stale write path.

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';
import 'package:mbgtrack/features/dashboard/domain/entities/active_incident.dart';
import 'package:mbgtrack/features/dashboard/presentation/widgets/dashboard_card.dart';

class ActiveIncidentCard extends StatelessWidget {
  const ActiveIncidentCard({super.key, required this.incident, this.onTap});

  final ActiveIncident incident;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = _toneFor(incident.severity);

    return DashboardCard(
      title: 'Insiden Aktif',
      subtitle: incident.scopeLabel,
      leading: Icon(_severityIcon(incident.severity), color: tone.color, size: 22),
      trailing: DashboardChip(
        label: '${incident.openCount} terbuka',
        icon: Icons.flag_outlined,
        color: tone.color,
      ),
      accentColor: tone.color,
      onTap: onTap,
      semanticLabel:
          'Insiden ${tone.label}: ${incident.title}. ${incident.openCount} terbuka.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              DashboardChip(
                label: tone.label,
                color: tone.color,
              ),
              const SizedBox(width: AppSpacing.sm),
              DashboardChip(
                label: _categoryLabel(incident.category),
                color: AppColors.info,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            incident.title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            incident.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Icon(
                Icons.schedule,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                _timeAgo(incident.openedAt, DateTime.now()),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (incident.assigneeName != null) ...<Widget>[
                const SizedBox(width: AppSpacing.md),
                Icon(
                  Icons.person_outline,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    incident.assigneeName!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Tone {
  const _Tone({required this.label, required this.color});
  final String label;
  final Color color;
}

_Tone _toneFor(IncidentSeverity severity) {
  switch (severity) {
    case IncidentSeverity.info:
      return const _Tone(label: 'Info', color: AppColors.info);
    case IncidentSeverity.warning:
      return const _Tone(label: 'Perhatian', color: AppColors.warning);
    case IncidentSeverity.major:
      return const _Tone(label: 'Mayor', color: AppColors.danger);
    case IncidentSeverity.critical:
      return const _Tone(label: 'Kritis', color: AppColors.danger);
  }
}

IconData _severityIcon(IncidentSeverity severity) {
  switch (severity) {
    case IncidentSeverity.info:
      return Icons.info_outline;
    case IncidentSeverity.warning:
      return Icons.warning_amber_outlined;
    case IncidentSeverity.major:
      return Icons.report_gmailerrorred;
    case IncidentSeverity.critical:
      return Icons.crisis_alert;
  }
}

String _categoryLabel(IncidentCategory category) {
  switch (category) {
    case IncidentCategory.hygiene:
      return 'Higienitas';
    case IncidentCategory.distributionDelay:
      return 'Distribusi terlambat';
    case IncidentCategory.reconciliationMismatch:
      return 'Selisih rekonsiliasi';
    case IncidentCategory.fraudSignal:
      return 'Indikasi penipuan';
    case IncidentCategory.feedbackComplaint:
      return 'Keluhan';
    case IncidentCategory.other:
      return 'Lainnya';
  }
}

String _timeAgo(DateTime then, DateTime now) {
  final diff = now.difference(then);
  if (diff.inMinutes < 1) return 'baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  return '${diff.inDays} hari lalu';
}
