/// App-wide configuration.
class AppConfig {
  AppConfig._();

  /// Default warehouse (Hub Cakung).
  static const defaultWhId = 'WH-CKG-01';

  /// Session lifetime before automatic sign-out.
  static const sessionLifetime = Duration(hours: 24);

  static const appVersion = '1.0.0';
  static const appBuild = '1';
}
