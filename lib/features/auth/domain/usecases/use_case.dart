// MBGTrack — UseCase base.
//
// Tiny contract shared by every use case in the auth feature. Keeps the
// dependency from controllers → use cases → repositories explicit and
// makes test doubles trivial (override `call`).

abstract interface class UseCase<Result, Params> {
  Future<Result> call(Params params);
}

/// Marker for params-less use cases.
class NoParams {
  const NoParams();
}
