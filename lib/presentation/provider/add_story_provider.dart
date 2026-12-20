import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:story_app/domain/usecase/story/add_story_usecase.dart';

class AddStoryProvider extends ChangeNotifier {
  final AddStoryUsecase addStoryUsecase;

  AddStoryProvider({required this.addStoryUsecase});

  XFile? _image;
  XFile? get image => _image;

  bool _isUploading = false;
  bool get isUploading => _isUploading;

  bool _isDisposed = false;

  void setImage(XFile? image) {
    _image = image;
    notifyListeners();
  }

  // Returns the error message, or null when the story is uploaded.
  Future<String?> upload(String description, {double? lat, double? lon}) async {
    final image = _image;
    if (image == null) return null;

    _isUploading = true;
    notifyListeners();

    final result = await addStoryUsecase.execute(
      description: description,
      photoBytes: await image.readAsBytes(),
      fileName: image.name,
      lat: lat,
      lon: lon,
    );
    _isUploading = false;
    if (result.isRight()) _image = null;
    if (!_isDisposed) notifyListeners();

    return result.fold((failure) => failure.message, (_) => null);
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
