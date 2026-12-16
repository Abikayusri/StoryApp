import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/usecase/auth/login_usecase.dart';

import '../../../dummy_data/dummy_objects.dart';
import '../../../helpers/test_helper.mocks.dart';

void main() {
  late LoginUsecase usecase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    usecase = LoginUsecase(mockAuthRepository);
  });

  const email = 'arif@mail.com';
  const password = 'password123';

  test('should return session from the repository', () async {
    when(mockAuthRepository.login(email: email, password: password))
        .thenAnswer((_) async => const Right(testSession));

    final result = await usecase.execute(email: email, password: password);

    expect(result, const Right(testSession));
  });

  test('should return failure when credentials are wrong', () async {
    when(mockAuthRepository.login(email: email, password: password))
        .thenAnswer((_) async => const Left(ServerFailure('Invalid password')));

    final result = await usecase.execute(email: email, password: password);

    expect(result, const Left(ServerFailure('Invalid password')));
  });
}
