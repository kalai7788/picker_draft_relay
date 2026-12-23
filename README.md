# picker_draft_relay

Coordinate interrupted image selection with persistent draft identifiers and retryable recovery callbacks.

## Install from GitHub

Add this entry to your app’s dependencies in pubspec.yaml and run `flutter pub get`. Pin a reviewed commit instead of main for reproducible builds.

~~~yaml
dependencies:
  picker_draft_relay:
    git:
      url: https://github.com/kalai7788/picker_draft_relay.git
      ref: main
~~~

## Using it with [image_picker](https://pub.dev/packages/image_picker)

This is an independent helper. Add the plugin separately and import `package:picker_draft_relay/picker_draft_relay.dart`. The snippet uses app-specific callbacks and assumes the plugin is imported.

~~~dart
final relay = PickerDraftRelay<XFile>(
  pending: readPendingDraftId,
  retrieve: recoverSingleFile,
  staged: readSavedFile,
  stage: persistFile,
  apply: attachOnce,
  finish: clearMatchingDraft,
);
await relay.recover();
~~~

Save one pending draft ID before opening the Android picker. On startup, wrap retrieveLostData() in recoverSingleFile and handle errors or empty results. Persist a durable copy before attaching. Make attachOnce idempotent and clear only the matching ID. Clean up cancelled drafts explicitly. Recovery depends on the picker retaining the file until staging succeeds.

## Tests

Run `dart pub get` and `dart test` in this repository. See the [test cases](test/picker_draft_relay_test.dart) for executable examples.

[MIT license](LICENSE)
