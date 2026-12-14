import 'package:material_ui/material_ui.dart';

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

/// Our strings plus the Material, Cupertino and widgets ones, for MaterialApp.
///
/// Not [AppLocalizations.localizationsDelegates]: gen-l10n still lists
/// flutter_localizations' Material delegate, whose MaterialLocalizations is not
/// the one material_ui widgets look up. In French they would find none and
/// fail to build (the navigation bar showed as a grey box).
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension L10nContext on BuildContext {
  /// The UI text in the user's language (English or French).
  AppLocalizations get l10n => AppLocalizations.of(this);
}
