// MBGTrack — Age band.
//
// Age cohort that drives AKG (Angka Kecukupan Gizi) targets per
// architecture §6.2 (master data: AKG rule sets per age band, per region)
// and §6.3 (menu planning + AKG validator). Used as a key into
// [`AkgTargetRegistry`](../../data/fixtures/akg_targets.dart) so a single
// menu can be evaluated against the right cohort.

enum AgeBand {
  /// 4–6 years (PAUD / TK).
  earlyChildhood,

  /// 7–12 years (SD / MI).
  primary,

  /// 13–15 years (SMP / MTs).
  juniorSecondary,

  /// 16–18 years (SMA / SMK / MA).
  seniorSecondary,

  /// Pregnant women (Ibu Hamil).
  pregnant,

  /// Breastfeeding women (Ibu Menyusui).
  lactating;

  /// Wire value used in Firestore (`menus/{id}.ageBand`). Stable identifier
  /// independent of the enum's source order.
  String get wire {
    switch (this) {
      case AgeBand.earlyChildhood:
        return 'early_childhood';
      case AgeBand.primary:
        return 'primary';
      case AgeBand.juniorSecondary:
        return 'junior_secondary';
      case AgeBand.seniorSecondary:
        return 'senior_secondary';
      case AgeBand.pregnant:
        return 'pregnant';
      case AgeBand.lactating:
        return 'lactating';
    }
  }

  static AgeBand? fromWire(String? wire) {
    if (wire == null) return null;
    for (final AgeBand band in AgeBand.values) {
      if (band.wire == wire) return band;
    }
    return null;
  }

  /// Indonesian display label for UI.
  String get displayName {
    switch (this) {
      case AgeBand.earlyChildhood:
        return 'PAUD / TK (4–6 thn)';
      case AgeBand.primary:
        return 'SD / MI (7–12 thn)';
      case AgeBand.juniorSecondary:
        return 'SMP / MTs (13–15 thn)';
      case AgeBand.seniorSecondary:
        return 'SMA / SMK (16–18 thn)';
      case AgeBand.pregnant:
        return 'Ibu Hamil';
      case AgeBand.lactating:
        return 'Ibu Menyusui';
    }
  }
}
