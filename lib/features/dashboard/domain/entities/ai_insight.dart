// MBGTrack — AI Insight card entity.
//
// Narrative summary produced by the analytics pipeline (architecture §6.10
// + §12.6 active learning loop). The card receives the canonical text +
// metadata; copywriting decisions belong to the backend so the model can
// be retrained centrally without a client release.

import 'package:equatable/equatable.dart';

enum InsightTone {
  positive,
  neutral,
  warning,
  critical,
}

enum InsightCategory {
  nutrition,
  distribution,
  cost,
  fraud,
  forecast,
  other,
}

class AiInsight extends Equatable {
  const AiInsight({
    required this.id,
    required this.tone,
    required this.category,
    required this.title,
    required this.body,
    required this.confidence,
    required this.modelVersion,
    required this.generatedAt,
    this.callToAction,
    this.callToActionRoute,
  });

  final String id;
  final InsightTone tone;
  final InsightCategory category;
  final String title;
  final String body;

  /// 0..1 confidence; cards below 0.6 should render with a "Tinjau"
  /// disclaimer per architecture §12.6 drift control.
  final double confidence;

  /// `modelVersion` stamped on the insight so we can correlate user
  /// telemetry with the model that produced it.
  final String modelVersion;

  final DateTime generatedAt;

  /// Optional CTA + go_router named-route for the user to act on the
  /// insight.
  final String? callToAction;
  final String? callToActionRoute;

  @override
  List<Object?> get props => <Object?>[
        id,
        tone,
        category,
        title,
        body,
        confidence,
        modelVersion,
        generatedAt,
        callToAction,
        callToActionRoute,
      ];
}
