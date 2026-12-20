import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  final Geocoding geocoding;

  LocationRepositoryImpl({required this.geocoding});

  @override
  Future<Either<Failure, String>> getAddress(double lat, double lon) async {
    try {
      final placemarks = await geocoding.placemarkFromCoordinates(lat, lon);
      final address = placemarks.isEmpty ? '' : _format(placemarks.first);
      if (address.isNotEmpty) return Right(address);
      return const Left(ServerFailure('Address not found'));
    } on PlatformException catch (e) {
      return Left(ServerFailure(e.message ?? 'Address not found'));
    }
  }

  String _format(Placemark placemark) {
    final street = placemark.street ?? '';
    final country = placemark.country ?? '';
    // Android often puts the whole address in street.
    if (country.isNotEmpty && street.contains(country)) return street;

    return {
      street,
      placemark.subLocality,
      placemark.locality,
      placemark.administrativeArea,
      country,
    }.nonNulls.where((part) => part.isNotEmpty).join(', ');
  }
}
