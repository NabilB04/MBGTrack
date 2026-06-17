// MBGTrack — DashboardCard primitive.
//
// Shared shell every concrete dashboard card composes inside. Centralizes
// the spacing, radius, surface treatment, and the optional title/trailing
// row so individual cards focus on their own content (architecture §6.14
// design-system tokens).

import 'package:flutter/material.dart';

import 'package:mbgtrack/app/theme/app_tokens.dart';

class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.accentColor,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.semanticLabel,
  });

  /// Card body content.
  final Widget child;

  /// Optional title rendered in the header row.
  final String? title;

  /// Optional one-line caption under the title.
  final String? subtitle;

  /// Optional leading widget (icon, status dot) to the left of the title.
  final Widget? leading;

  /// Optional trailing widget (chip, action button).
  final Widget? trailing;

  /// Tints the leading edge of the card (4px stripe). Used to encode
  /// severity / tone without shouting through the whole surface.
  final Color? accentColor;

  /// Optional tap target — the card becomes a clickable surface.
  final VoidCallback? onTap;

  final EdgeInsetsGeometry padding;

  /// Semantic label spoken by screen readers for the entire card.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final borderRadius = BorderRadius.circular(AppRadius.lg);
    final card = Material(
      color: colorScheme.surface,
      elevation: AppElevation.level1,
      surfaceTintColor: colorScheme.surfaceTint,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
      borderRadius: borderRadius,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: Stack(
          children: <Widget>[
            if (accentColor != null)
              Positioned.fill(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: const BorderRadiusDirectional.only(
                        topStart: Radius.circular(AppRadius.lg),
                        bottomStart: Radius.circular(AppRadius.lg),
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (title != null || leading != null || trailing != null)
                    _CardHeader(
                      title: title,
                      subtitle: subtitle,
                      leading: leading,
                      trailing: trailing,
                    ),
                  if (title != null || leading != null || trailing != null)
                    const SizedBox(height: AppSpacing.md),
                  child,
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (semanticLabel == null) return card;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: card,
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.trailing,
  });

  final String? title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (leading != null) ...<Widget>[
          leading!,
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (title != null)
                Text(
                  title!,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: AppSpacing.sm),
          trailing!,
        ],
      ],
    );
  }
}

/// Compact informational chip used inside card trailing slots.
class DashboardChip extends StatelessWidget {
  const DashboardChip({
    super.key,
    required this.label,
    this.icon,
    this.color,
  });

  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = color ?? theme.colorScheme.primary;
    final bg = fg.withValues(alpha: 0.12);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
