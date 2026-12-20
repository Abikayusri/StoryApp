import 'dart:async';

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

  test('should keep the newest address when an older one is late', () async {
    final slow = Completer<Either<Failure, String>>();
    when(usecase.execute(1, 1)).thenAnswer((_) => slow.future);
    when(usecase.execute(2, 2)).thenAnswer((_) async => const Right('Baru'));

    final older = provider.fetchAddress(1, 1);
    await provider.fetchAddress(2, 2);
    slow.complete(const Right('Lama'));
    await older;

    expect(provider.state, const ResultState<String>.loaded('Baru'));
  });

  test('should ignore an address that arrives after dispose', () async {
    final slow = Completer<Either<Failure, String>>();
    when(usecase.execute(1, 1)).thenAnswer((_) => slow.future);

    final request = provider.fetchAddress(1, 1);
    provider.dispose();
    slow.complete(const Right('Lama'));

    await expectLater(request, completes);
  });
}
