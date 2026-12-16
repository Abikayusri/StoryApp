import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/domain/usecase/auth/get_session_usecase.dart';

import '../../../dummy_data/dummy_objects.dart';
import '../../../helpers/test_helper.mocks.dart';

void main() {
  late GetSessionUsecase usecase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    usecase = GetSessionUsecase(mockAuthRepository);
  });

  test('should return the saved session', () async {
    when(mockAuthRepository.getSession()).thenAnswer((_) async => testSession);

    final result = await usecase.execute();

    expect(result, testSession);
  });

  test('should return null when not logged in', () async {
    when(mockAuthRepository.getSession()).thenAnswer((_) async => null);

    final result = await usecase.execute();

    expect(result, isNull);
  });
}
