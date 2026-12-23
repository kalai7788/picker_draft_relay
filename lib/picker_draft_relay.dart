/// Links an interrupted image picker to a saved draft. Persist recovered
/// selections in [stage] before calling the application handler.
class PickerDraftRelay<T extends Object> {
  PickerDraftRelay({required this.pending, required this.retrieve,
    required this.staged, required this.stage, required this.apply,
    required this.finish});

  final Future<String?> Function() pending;
  final Future<T?> Function() retrieve;
  final Future<T?> Function(String id) staged;
  final Future<void> Function(String id, T selection) stage;
  final Future<void> Function(String id, T selection) apply;
  final Future<void> Function(String id) finish;
  Future<bool>? _active;

  /// Concurrent callers share one recovery. False leaves the draft pending.
  Future<bool> recover() => _active ??= Future.microtask(_recover)
      .whenComplete(() => _active = null);

  Future<bool> _recover() async {
    final id = await pending();
    if (id == null) return false;
    var selection = await staged(id);
    if (selection == null) {
      final recovered = await retrieve();
      if (recovered == null) return false;
      await stage(id, recovered);
      selection = recovered;
    }
    if (await pending() != id) return false;
    await apply(id, selection);
    await finish(id);
    return true;
  }
}
