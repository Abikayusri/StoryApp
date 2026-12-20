import 'package:dartz/dartz.dart';
import 'package:story_app/common/failure.dart';
import 'package:story_app/domain/repositories/location_repository.dart';

class GetAddressUsecase {
  final LocationRepository repository;

  GetAddressUsecase(this.repository);

  Future<Either<Failure, String>> execute(double lat, double lon) {
    return repository.getAddress(lat, lon);
  }
}
