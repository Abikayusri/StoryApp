import 'package:flutter/foundation.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/domain/usecase/location/get_address_usecase.dart';

class AddressProvider extends ChangeNotifier {
  final GetAddressUsecase getAddressUsecase;

  AddressProvider({required this.getAddressUsecase});

  ResultState<String> _state = const ResultInitial();
  ResultState<String> get state => _state;

  // Changes on every request and on dispose, so a late answer is ignored.
  int _requestId = 0;

  Future<void> fetchAddress(double lat, double lon) async {
    final requestId = ++_requestId;
    _state = const ResultLoading();
    notifyListeners();

    final result = await getAddressUsecase.execute(lat, lon);
    if (requestId != _requestId) return;

    _state = result.fold(
      (failure) => ResultError(failure.message),
      (address) => ResultLoaded(address),
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _requestId++;
    super.dispose();
  }
}
