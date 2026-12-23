import 'package:test/test.dart';
import 'package:picker_draft_relay/picker_draft_relay.dart';

void main() {
  test('failed apply retries from staged data without retrieving twice', () async {
    String? draft = 'd1';
    String? cached;
    var reads = 0, attempts = 0;
    final relay = PickerDraftRelay<String>(
      pending: () async => draft,
      retrieve: () async { reads++; return 'photo'; },
      staged: (_) async => cached,
      stage: (_, value) async { cached = value; },
      apply: (_, value) async {
        expect(value, 'photo');
        if (++attempts == 1) throw StateError('offline');
      },
      finish: (_) async { draft = null; },
    );
    final first = relay.recover();
    expect(identical(first, relay.recover()), isTrue);
    await expectLater(first, throwsStateError);
    expect(await relay.recover(), isTrue);
    expect(await relay.recover(), isFalse);
    expect(reads, 1);
  });
}
