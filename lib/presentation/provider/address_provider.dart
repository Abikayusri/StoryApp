import 'package:flutter/foundation.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/domain/usecase/location/get_address_usecase.dart';

class AddressProvider extends ChangeNotifier {
  final GetAddressUsecase getAddressUsecase;

  AddressProvider({required this.getAddressUsecase});

  ResultState<String> _state = const ResultInitial();
  ResultState<String> get state => _state;

  Future<void> fetchAddress(double lat, double lon) async {
    _state = const ResultLoading();
    notifyListeners();

    final result = await getAddressUsecase.execute(lat, lon);
    _state = result.fold(
      (failure) => ResultError(failure.message),
      (address) => ResultLoaded(address),
    );
    notifyListeners();
  }
}
