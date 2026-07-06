import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LedgerLeap';

  @override
  String get tabDashboard => 'Dashboard';

  @override
  String get tabParties => 'Parties';

  @override
  String get tabNewTxn => 'New';

  @override
  String get tabItems => 'Items';

  @override
  String get tabMenu => 'Menu';

  @override
  String get comingSoon => 'Coming soon';
}
