// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Dicoding Story';

  @override
  String get languageName => 'English';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get loginTitle => 'Log in';

  @override
  String get registerTitle => 'Create account';

  @override
  String get nameLabel => 'Name';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginButton => 'Log in';

  @override
  String get registerButton => 'Register';

  @override
  String get noAccount => 'Don\'t have an account? Register';

  @override
  String get haveAccount => 'Already have an account? Log in';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get registerSuccess => 'Account created, please log in';

  @override
  String get storiesTitle => 'Stories';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirm => 'Log out of your account?';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Try again';

  @override
  String get emptyStories => 'No stories yet';

  @override
  String get addStory => 'Add story';

  @override
  String get addStoryTitle => 'New story';

  @override
  String get gallery => 'Gallery';

  @override
  String get camera => 'Camera';

  @override
  String get noPhoto => 'No photo selected';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get uploadButton => 'Upload';

  @override
  String get pickPhotoFirst => 'Choose a photo first';

  @override
  String get uploadSuccess => 'Story uploaded';

  @override
  String get storyDetailTitle => 'Story detail';

  @override
  String get tapMarkerForAddress => 'Tap the marker to see the address';

  @override
  String get loadingAddress => 'Loading address…';

  @override
  String get addressNotFound => 'Address not found';

  @override
  String get addLocation => 'Add location (optional)';

  @override
  String get locationAdded => 'Location added';

  @override
  String get removeLocation => 'Remove location';

  @override
  String get pickLocationTitle => 'Pick a location';

  @override
  String get tapMapToPick => 'Tap the map to pick a location';

  @override
  String get useThisLocation => 'Use this location';

  @override
  String storyPhotoBy(String name) {
    return 'Photo by $name';
  }
}
