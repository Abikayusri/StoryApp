import 'package:dartz/dartz.dart';
import 'package:story_app/common/failure.dart';

abstract class LocationRepository {
  Future<Either<Failure, String>> getAddress(double lat, double lon);
}
