// MBGTrack — AuthMethod entity.
//
// Identity surface area enumerated per architecture §6.1 and §8.1:
//   - phoneOtp     — primary for field roles (kitchen, logistics, school)
//   - emailPassword — admin / nutritionist / auditor / vendor desktop use
//   - govSso        — Pusat IT SSO (custom token bridge), wired in Phase 10
//   - biometric     — local re-auth only; cannot establish a session
//
// The presentation layer chooses the method; the domain layer never bakes
// in a single auth flow.

enum AuthMethod {
  phoneOtp,
  emailPassword,
  govSso,
  biometric;

  bool get establishesSession => this != AuthMethod.biometric;
}
