import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:story_app/data/data_source/auth_local_data_source.dart';

import '../../dummy_data/dummy_objects.dart';

void main() {
  late AuthLocalDataSourceImpl dataSource;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dataSource = AuthLocalDataSourceImpl(
      preferences: await SharedPreferences.getInstance(),
    );
  });

  test('should return null when no session is saved', () async {
    expect(await dataSource.getSession(), isNull);
  });

  test('should return the session that was saved', () async {
    await dataSource.saveSession(testSessionModel);

    expect(await dataSource.getSession(), testSessionModel);
  });

  test('should remove the session on clear', () async {
    await dataSource.saveSession(testSessionModel);

    await dataSource.clearSession();

    expect(await dataSource.getSession(), isNull);
  });
}
