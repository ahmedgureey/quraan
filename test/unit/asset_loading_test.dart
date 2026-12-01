import 'package:flutter_test/flutter_test.dart';
import 'package:hanuunkaquraanka/core/constants/app_constants.dart';
import 'package:hanuunkaquraanka/data/services/asset_json_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled setup-check JSON loads from assets', () async {
    final json = await AssetJsonLoader().loadObject(AssetPaths.setupCheck);
    expect(json['kind'], 'setup-check');
    expect(json['schemaVersion'], 1);
  });

  test('missing asset throws', () async {
    await expectLater(
      AssetJsonLoader().loadObject('assets/data/does_not_exist.json'),
      throwsA(anything),
    );
  });
}
