import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/presentation/provider/address_provider.dart';

import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetAddressUsecase usecase;
  late AddressProvider provider;
  late List<ResultState<String>> states;

  setUp(() {
    usecase = MockGetAddressUsecase();
    provider = AddressProvider(getAddressUsecase: usecase);
    states = [];
    provider.addListener(() => states.add(provider.state));
  });

  test('should go loading then loaded with the address', () async {
    when(usecase.execute(1, 2)).thenAnswer((_) async => const Right('Bandung'));

    await provider.fetchAddress(1, 2);

    expect(states, const [
      ResultState<String>.loading(),
      ResultState<String>.loaded('Bandung'),
    ]);
  });

  test('should go loading then error', () async {
    when(usecase.execute(1, 2))
        .thenAnswer((_) async => const Left(ServerFailure('Not found')));

    await provider.fetchAddress(1, 2);

    expect(states, const [
      ResultState<String>.loading(),
      ResultState<String>.error('Not found'),
    ]);
  });
}
