import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Registers the bundled font licenses (SIL OFL 1.1) so they appear on
/// Flutter's license page. Read lazily from local assets, never the network.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Inter',
    ], await rootBundle.loadString('assets/fonts/licenses/Inter-OFL.txt'));
    yield LicenseEntryWithLineBreaks(const [
      'Noto Sans Arabic',
      'Noto Naskh Arabic',
    ], await rootBundle.loadString('assets/fonts/licenses/Noto-OFL.txt'));
    yield LicenseEntryWithLineBreaks(const [
      'Amiri',
    ], await rootBundle.loadString('assets/fonts/licenses/Amiri-OFL.txt'));
    yield LicenseEntryWithLineBreaks(
      const ['Scheherazade New'],
      await rootBundle.loadString(
        'assets/fonts/licenses/ScheherazadeNew-OFL.txt',
      ),
    );
  });
}
