## Description
<!-- Provide a brief summary of the changes introduced by this pull request. -->

## Changes Checklist
- [ ] Conforms to **"Quiet Surface, Heavy Engine"** philosophy (no UI clutter added to primary surface).
- [ ] Pure Dart domain logic: No UI or storage packages imported into `lib/domain/`.
- [ ] Offline-first & local-first: Zero server telemetry or remote network dependency added for user data.
- [ ] Unit tests added / updated for new logic (Domain Engine, Models, or Repositories).
- [ ] `flutter analyze` passes with 0 warnings or errors.
- [ ] `flutter test` passes 100%.
- [ ] `dart format .` applied.

## Testing Steps
<!-- Describe the specific steps to test and verify these changes. -->
1. Run `flutter test`
2. Run `flutter analyze`
3. Manual verification steps: ...

## Verdict / UI Impact
<!-- If UI was modified, specify which surface was affected (Surface 1, 2, or 3) and attach screenshots/recordings if relevant. -->
- [ ] Surface 1: Home Screen
- [ ] Surface 2: Vault & Trends Drawer
- [ ] Surface 3: 15-Second Logging Modal
- [ ] Platform Native (Android/iOS)
- [ ] Non-UI / Internal Engine / Data Layer
