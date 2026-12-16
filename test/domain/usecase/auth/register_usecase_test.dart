import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/usecase/auth/register_usecase.dart';

import '../../../helpers/test_helper.mocks.dart';

void main() {
  late RegisterUsecase usecase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    usecase = RegisterUsecase(mockAuthRepository);
  });

  const name = 'Arif';
  const email = 'arif@mail.com';
  const password = 'password123';

  test('should return success message from the repository', () async {
    when(
      mockAuthRepository.register(name: name, email: email, password: password),
    ).thenAnswer((_) async => const Right('User Created'));

    final result = await usecase.execute(
      name: name,
      email: email,
      password: password,
    );

    expect(result, const Right('User Created'));
  });

  test('should return failure from the repository', () async {
    when(
      mockAuthRepository.register(name: name, email: email, password: password),
    ).thenAnswer(
      (_) async => const Left(ServerFailure('Email is already taken')),
    );

    final result = await usecase.execute(
      name: name,
      email: email,
      password: password,
    );

    expect(result, const Left(ServerFailure('Email is already taken')));
  });
}
