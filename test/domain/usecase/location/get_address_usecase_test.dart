import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/domain/usecase/location/get_address_usecase.dart';

import '../../../helpers/test_helper.mocks.dart';

void main() {
  test('should return the address from the repository', () async {
    final repository = MockLocationRepository();
    when(repository.getAddress(-6.2, 106.8))
        .thenAnswer((_) async => const Right('Jakarta, Indonesia'));

    final result = await GetAddressUsecase(repository).execute(-6.2, 106.8);

    expect(result, const Right('Jakarta, Indonesia'));
  });
}
