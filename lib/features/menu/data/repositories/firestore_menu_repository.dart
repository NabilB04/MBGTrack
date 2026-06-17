// MBGTrack — FirestoreMenuRepository.
//
// Production [MenuRepository] implementation. Phase 4 doesn't bind it as
// the active repo (mock is bound by default — see `menu_providers.dart`),
// but the class lives here so Phase 5's wiring lands as a one-line change
// and the contract is exercised end-to-end by `fake_cloud_firestore` tests.
//
// The repo stays SDK-aware on purpose: only the [MenuRemoteDatasource]
// holds `cloud_firestore` types; this class translates DTO results into
// domain entities and maps Firestore exceptions to [Failure] subclasses.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/menu/data/datasources/menu_remote_datasource.dart';
import 'package:mbgtrack/features/menu/data/dtos/menu_dto.dart';
import 'package:mbgtrack/features/menu/data/mappers/menu_mapper.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_period.dart';
import 'package:mbgtrack/features/menu/domain/entities/menu_plan.dart' as plan;
import 'package:mbgtrack/features/menu/domain/entities/menu_scope.dart';
import 'package:mbgtrack/features/menu/domain/menu_failures.dart';
import 'package:mbgtrack/features/menu/domain/repositories/menu_repository.dart';

class FirestoreMenuRepository implements MenuRepository {
  FirestoreMenuRepository({required MenuRemoteDatasource datasource})
      : _datasource = datasource;

  final MenuRemoteDatasource _datasource;

  @override
  Stream<Either<Failure, plan.MenuPlan>> watchPlan({
    required MenuScope scope,
    required MenuPeriod period,
  }) async* {
    try {
      yield* _datasource
          .watchPlan(
            orgPath: scope.orgPath,
            startDateOps: period.startDateOps,
            endDateOps: period.endDateOps,
            sppgId: scope.sppgId,
          )
          .map<Either<Failure, plan.MenuPlan>>((List<MenuDto> dtos) {
        return Right<Failure, plan.MenuPlan>(
          _composePlan(dtos: dtos, scope: scope, period: period),
        );
      }).handleError((Object error, StackTrace stack) {
        return Left<Failure, plan.MenuPlan>(_mapError(error));
      });
    } on FirebaseException catch (e, st) {
      yield Left<Failure, plan.MenuPlan>(_mapFirebaseError(e, st));
    } on Object catch (e) {
      yield Left<Failure, plan.MenuPlan>(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, plan.MenuPlan>> loadPlan({
    required MenuScope scope,
    required MenuPeriod period,
  }) async {
    try {
      final dtos = await _datasource.loadPlan(
        orgPath: scope.orgPath,
        startDateOps: period.startDateOps,
        endDateOps: period.endDateOps,
        sppgId: scope.sppgId,
      );
      return Right<Failure, plan.MenuPlan>(
        _composePlan(dtos: dtos, scope: scope, period: period),
      );
    } on FirebaseException catch (e, st) {
      return Left<Failure, plan.MenuPlan>(_mapFirebaseError(e, st));
    } on Object catch (e) {
      return Left<Failure, plan.MenuPlan>(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, plan.MenuPlan>> refreshPlan({
    required MenuScope scope,
    required MenuPeriod period,
  }) async {
    try {
      final dtos = await _datasource.loadPlan(
        orgPath: scope.orgPath,
        startDateOps: period.startDateOps,
        endDateOps: period.endDateOps,
        sppgId: scope.sppgId,
        source: Source.server,
      );
      return Right<Failure, plan.MenuPlan>(
        _composePlan(dtos: dtos, scope: scope, period: period),
      );
    } on FirebaseException catch (e, st) {
      return Left<Failure, plan.MenuPlan>(_mapFirebaseError(e, st));
    } on Object catch (e) {
      return Left<Failure, plan.MenuPlan>(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, Menu>> loadMenu({
    required MenuScope scope,
    required String menuId,
  }) async {
    try {
      final dto = await _datasource.loadMenu(menuId);
      if (dto == null) {
        return Left<Failure, Menu>(
          MenuNotFoundFailure(
            message: 'Menu $menuId tidak ditemukan',
            code: 'menu/not-found',
          ),
        );
      }
      // Defense in depth: enforce scope on the client too — security
      // rules already enforce server-side.
      if (!dto.orgPath.startsWith(scope.orgPath)) {
        return Left<Failure, Menu>(
          MenuScopeForbiddenFailure(
            message:
                'Menu ${dto.id} (${dto.orgPath}) di luar scope ${scope.orgPath}',
            code: 'menu/scope-forbidden',
          ),
        );
      }
      return Right<Failure, Menu>(menuFromDto(dto));
    } on FirebaseException catch (e, st) {
      return Left<Failure, Menu>(_mapFirebaseError(e, st));
    } on Object catch (e) {
      return Left<Failure, Menu>(_mapError(e));
    }
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  plan.MenuPlan _composePlan({
    required List<MenuDto> dtos,
    required MenuScope scope,
    required MenuPeriod period,
  }) {
    final menus = dtos.map(menuFromDto).toList()
      ..sort((Menu a, Menu b) => a.dateOps.compareTo(b.dateOps));

    var totalKcal = 0.0;
    var totalProtein = 0.0;
    var totalFat = 0.0;
    var totalCarb = 0.0;
    var totalScore = 0.0;
    var green = 0;
    var yellow = 0;
    var red = 0;
    for (final Menu m in menus) {
      final n = m.totalNutrition;
      totalKcal += n.kcal;
      totalProtein += n.proteinG;
      totalFat += n.fatG;
      totalCarb += n.carbohydrateG;
      totalScore += m.akg.score;
      switch (m.akg.indicator.wire) {
        case 'green':
          green++;
        case 'yellow':
          yellow++;
        case 'red':
          red++;
      }
    }
    final daysWithMenu = menus.length;
    final daysCovered = _daysCovered(period);
    final summary = plan.MenuPlanSummary(
      daysCovered: daysCovered,
      daysWithMenu: daysWithMenu,
      greenCount: green,
      yellowCount: yellow,
      redCount: red,
      avgKcal: daysWithMenu == 0 ? 0 : totalKcal / daysWithMenu,
      avgProteinG: daysWithMenu == 0 ? 0 : totalProtein / daysWithMenu,
      avgFatG: daysWithMenu == 0 ? 0 : totalFat / daysWithMenu,
      avgCarbohydrateG: daysWithMenu == 0 ? 0 : totalCarb / daysWithMenu,
      avgScore: daysWithMenu == 0 ? null : totalScore / daysWithMenu,
    );

    return plan.MenuPlan(
      period: period,
      scope: scope,
      menus: menus,
      summary: summary,
      refreshedAt: DateTime.now(),
    );
  }

  int _daysCovered(MenuPeriod period) {
    final start = _parseDateOps(period.startDateOps);
    final end = _parseDateOps(period.endDateOps);
    return end.difference(start).inDays + 1;
  }

  DateTime _parseDateOps(String s) {
    final parts = s.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  Failure _mapFirebaseError(FirebaseException e, [StackTrace? st]) {
    switch (e.code) {
      case 'permission-denied':
        return MenuScopeForbiddenFailure(
          message: 'Akses ke menu ditolak oleh aturan keamanan',
          code: 'menu/scope-forbidden',
          cause: e,
        );
      case 'not-found':
        return MenuNotFoundFailure(
          message: 'Menu tidak ditemukan',
          code: 'menu/not-found',
          cause: e,
        );
      case 'unavailable':
      case 'cancelled':
      case 'deadline-exceeded':
        return NetworkFailure(
          message: 'Tidak dapat menjangkau Firestore',
          code: e.code,
          cause: e,
        );
      default:
        return ServerFailure(
          message: e.message ?? 'Kesalahan Firestore',
          code: e.code,
          cause: e,
        );
    }
  }

  Failure _mapError(Object e) {
    if (e is FirebaseException) return _mapFirebaseError(e);
    if (e is Failure) return e;
    return UnknownFailure(message: e.toString(), cause: e);
  }
}
