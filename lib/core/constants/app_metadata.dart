/// Centralized build, engine, and storage metadata shared across exports and UI.
abstract final class AppMetadata {
  static const String appName = 'TIDNB';
  static const String version = '1.0.0';
  static const int buildNumber = 2;
  static const String versionLabel = '$version (BUILD $buildNumber)';
  static const String fullVersionTag = '$version+$buildNumber';
  static const String engineLabel = 'DETERMINISTIC V1';
  static const String engineTitleCase = 'Deterministic V1';
  static const int schemaVersion = 2;
  static const String storageLabel = 'SQLITE SCHEMA V$schemaVersion';
  static const String storageTitleCase = 'SQLite V$schemaVersion';
}
