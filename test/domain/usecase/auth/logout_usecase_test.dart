import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/domain/usecase/auth/logout_usecase.dart';

import '../../../helpers/test_helper.mocks.dart';

void main() {
  late LogoutUsecase usecase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    usecase = LogoutUsecase(mockAuthRepository);
  });

  test('should clear the session through the repository', () async {
    when(mockAuthRepository.logout()).thenAnswer((_) async {});

    await usecase.execute();

    verify(mockAuthRepository.logout());
  });
}
