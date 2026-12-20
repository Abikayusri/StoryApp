import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:mockito/mockito.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/data/repositories/location_repository_impl.dart';

import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGeocoding geocoding;
  late LocationRepositoryImpl repository;

  setUp(() {
    geocoding = MockGeocoding();
    repository = LocationRepositoryImpl(geocoding: geocoding);
  });

  test('should join the address parts without blanks or repeats', () async {
    when(geocoding.placemarkFromCoordinates(-6.9, 107.6)).thenAnswer(
      (_) async => const [
        Placemark(
          street: 'Jl. Batik Kumeli',
          subLocality: '',
          locality: 'Bandung',
          administrativeArea: 'Bandung',
          country: 'Indonesia',
        ),
      ],
    );

    expect(
      await repository.getAddress(-6.9, 107.6),
      const Right('Jl. Batik Kumeli, Bandung, Indonesia'),
    );
  });

  test('should not repeat parts when street is the whole address', () async {
    const street =
        'Jl. Batik Kumeli No.50, Sukaluyu, Kec. Cibeunying Kaler, '
        'Kota Bandung, Jawa Barat 40123, Indonesia';
    when(geocoding.placemarkFromCoordinates(-6.9, 107.6)).thenAnswer(
      (_) async => const [
        Placemark(
          street: street,
          subLocality: 'Sukaluyu',
          locality: 'Kecamatan Cibeunying Kaler',
          administrativeArea: 'Jawa Barat',
          country: 'Indonesia',
        ),
      ],
    );

    expect(await repository.getAddress(-6.9, 107.6), const Right(street));
  });

  test('should fail when the place has no address', () async {
    when(geocoding.placemarkFromCoordinates(0, 0)).thenAnswer((_) async => []);

    expect(
      await repository.getAddress(0, 0),
      const Left(ServerFailure('Address not found')),
    );
  });

  test('should fail when the platform geocoder throws', () async {
    when(geocoding.placemarkFromCoordinates(0, 0))
        .thenThrow(PlatformException(code: 'IO_ERROR', message: 'Rate limit'));

    expect(
      await repository.getAddress(0, 0),
      const Left(ServerFailure('Rate limit')),
    );
  });
}
