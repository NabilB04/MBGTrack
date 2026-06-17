// MBGTrack — Incident category.
//
// What kind of issue the reporter is raising. Phase 6 ships the five
// SLAs called out in the brief; the architecture (§6.10 Anomaly Center
// + §6.7 Distribution + §6.8 School Reception) treats these as the
// primary fault classes the program needs to track.
//
// The wire string is stable for Firestore storage; the display name +
// helper copy live in Indonesian since field roles type-trigger most of
// these reports.

enum IncidentCategory {
  /// Logistics / driver delivered the batch outside the SLA window.
  /// Common cause: traffic, fleet shortage, weather. Triaged by Logistics
  /// + Regional Admin.
  lateDelivery,

  /// Reported portion count is below the manifest. Typically caught at
  /// school reception or during end-of-day reconciliation.
  missingMeals,

  /// Taste, texture, freshness, or temperature complaint. Triaged by
  /// Nutritionist + SPPG Manager.
  foodQuality,

  /// HACCP / hygiene / cross-contamination concern raised at the kitchen,
  /// in transit, or at the school.
  hygiene,

  /// Sealed packaging arrived torn / leaking / tampered with.
  /// Triggers seal-verification workflow per architecture §12.7.
  damagedPackaging;

  /// Stable wire string for Firestore.
  String get wire {
    switch (this) {
      case IncidentCategory.lateDelivery:
        return 'late_delivery';
      case IncidentCategory.missingMeals:
        return 'missing_meals';
      case IncidentCategory.foodQuality:
        return 'food_quality';
      case IncidentCategory.hygiene:
        return 'hygiene';
      case IncidentCategory.damagedPackaging:
        return 'damaged_packaging';
    }
  }

  static IncidentCategory? fromWire(String? wire) {
    switch (wire) {
      case 'late_delivery':
        return IncidentCategory.lateDelivery;
      case 'missing_meals':
        return IncidentCategory.missingMeals;
      case 'food_quality':
        return IncidentCategory.foodQuality;
      case 'hygiene':
        return IncidentCategory.hygiene;
      case 'damaged_packaging':
        return IncidentCategory.damagedPackaging;
      default:
        return null;
    }
  }

  String get displayName {
    switch (this) {
      case IncidentCategory.lateDelivery:
        return 'Keterlambatan Pengiriman';
      case IncidentCategory.missingMeals:
        return 'Porsi Kurang';
      case IncidentCategory.foodQuality:
        return 'Kualitas Makanan';
      case IncidentCategory.hygiene:
        return 'Higienitas';
      case IncidentCategory.damagedPackaging:
        return 'Kemasan Rusak';
    }
  }

  /// Short helper copy for the create-report category picker.
  String get helperText {
    switch (this) {
      case IncidentCategory.lateDelivery:
        return 'Makanan tiba di luar jadwal SLA.';
      case IncidentCategory.missingMeals:
        return 'Jumlah porsi yang diterima kurang dari manifest.';
      case IncidentCategory.foodQuality:
        return 'Rasa, tekstur, atau suhu makanan tidak sesuai.';
      case IncidentCategory.hygiene:
        return 'Indikasi kontaminasi atau praktik kebersihan.';
      case IncidentCategory.damagedPackaging:
        return 'Kemasan robek, bocor, atau segel rusak.';
    }
  }
}
