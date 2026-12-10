/// Build-time backend selection, shared by code outside `main.dart`.
///
/// Set with `--dart-define=BACKEND=firebase` (default: `memory`). `main.dart`
/// reads the same define to choose `AppRepositories.firebase` or
/// `AppRepositories.inMemory`.
library;

const String appBackend = String.fromEnvironment(
  'BACKEND',
  defaultValue: 'memory',
);

const bool isFirebaseBackend = appBackend == 'firebase';
