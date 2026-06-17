// MBGTrack — Auth dependency providers.
//
// Pure DI: SDK instances + datasources + repository. Kept in one file so the
// wiring is easy to override in tests via ProviderContainer overrides
// (architecture §10.3 testing pattern).
//
// Plain Riverpod providers (no codegen) — matches the style of
// lib/app/router/app_router.dart and lib/shared/presentation/providers/.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:mbgtrack/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:mbgtrack/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mbgtrack/features/auth/data/datasources/user_profile_remote_datasource.dart';
import 'package:mbgtrack/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mbgtrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:mbgtrack/features/auth/domain/usecases/confirm_otp.dart';
import 'package:mbgtrack/features/auth/domain/usecases/refresh_claims.dart';
import 'package:mbgtrack/features/auth/domain/usecases/request_otp.dart';
import 'package:mbgtrack/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:mbgtrack/features/auth/domain/usecases/sign_out.dart';
import 'package:mbgtrack/features/auth/domain/usecases/switch_active_role.dart';
import 'package:mbgtrack/features/auth/domain/usecases/watch_session.dart';

// ---- Firebase SDK singletons -----------------------------------------------

final Provider<FirebaseAuth> firebaseAuthProvider = Provider<FirebaseAuth>(
  (Ref<FirebaseAuth> ref) => FirebaseAuth.instance,
  name: 'firebaseAuthProvider',
);

final Provider<FirebaseFirestore> firebaseFirestoreProvider =
    Provider<FirebaseFirestore>(
  (Ref<FirebaseFirestore> ref) => FirebaseFirestore.instance,
  name: 'firebaseFirestoreProvider',
);

final Provider<FlutterSecureStorage> secureStorageProvider =
    Provider<FlutterSecureStorage>(
  (Ref<FlutterSecureStorage> ref) => const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  ),
  name: 'secureStorageProvider',
);

// ---- Datasources -----------------------------------------------------------

final Provider<AuthRemoteDataSource> authRemoteDataSourceProvider =
    Provider<AuthRemoteDataSource>(
  (Ref<AuthRemoteDataSource> ref) =>
      AuthRemoteDataSource(ref.watch(firebaseAuthProvider)),
  name: 'authRemoteDataSourceProvider',
);

final Provider<UserProfileRemoteDataSource> userProfileRemoteDataSourceProvider =
    Provider<UserProfileRemoteDataSource>(
  (Ref<UserProfileRemoteDataSource> ref) =>
      UserProfileRemoteDataSource(ref.watch(firebaseFirestoreProvider)),
  name: 'userProfileRemoteDataSourceProvider',
);

final Provider<AuthLocalDataSource> authLocalDataSourceProvider =
    Provider<AuthLocalDataSource>(
  (Ref<AuthLocalDataSource> ref) =>
      SecureAuthLocalDataSource(ref.watch(secureStorageProvider)),
  name: 'authLocalDataSourceProvider',
);

// ---- Repository ------------------------------------------------------------

final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>(
  (Ref<AuthRepository> ref) {
    final repo = AuthRepositoryImpl(
      remote: ref.watch(authRemoteDataSourceProvider),
      profile: ref.watch(userProfileRemoteDataSourceProvider),
      cache: ref.watch(authLocalDataSourceProvider),
    );
    ref.onDispose(repo.dispose);
    return repo;
  },
  name: 'authRepositoryProvider',
);

// ---- Use cases -------------------------------------------------------------

final Provider<SignInWithEmail> signInWithEmailProvider =
    Provider<SignInWithEmail>(
  (Ref<SignInWithEmail> ref) =>
      SignInWithEmail(ref.watch(authRepositoryProvider)),
  name: 'signInWithEmailProvider',
);

final Provider<RequestOtp> requestOtpProvider = Provider<RequestOtp>(
  (Ref<RequestOtp> ref) => RequestOtp(ref.watch(authRepositoryProvider)),
  name: 'requestOtpProvider',
);

final Provider<ConfirmOtp> confirmOtpProvider = Provider<ConfirmOtp>(
  (Ref<ConfirmOtp> ref) => ConfirmOtp(ref.watch(authRepositoryProvider)),
  name: 'confirmOtpProvider',
);

final Provider<SignOut> signOutProvider = Provider<SignOut>(
  (Ref<SignOut> ref) => SignOut(ref.watch(authRepositoryProvider)),
  name: 'signOutProvider',
);

final Provider<RefreshClaims> refreshClaimsProvider = Provider<RefreshClaims>(
  (Ref<RefreshClaims> ref) => RefreshClaims(ref.watch(authRepositoryProvider)),
  name: 'refreshClaimsProvider',
);

final Provider<SwitchActiveRole> switchActiveRoleProvider =
    Provider<SwitchActiveRole>(
  (Ref<SwitchActiveRole> ref) =>
      SwitchActiveRole(ref.watch(authRepositoryProvider)),
  name: 'switchActiveRoleProvider',
);

final Provider<WatchSession> watchSessionProvider = Provider<WatchSession>(
  (Ref<WatchSession> ref) => WatchSession(ref.watch(authRepositoryProvider)),
  name: 'watchSessionProvider',
);
