// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Dicoding Story';

  @override
  String get languageName => 'Bahasa Indonesia';

  @override
  String get changeLanguage => 'Ganti bahasa';

  @override
  String get loginTitle => 'Masuk';

  @override
  String get registerTitle => 'Buat akun';

  @override
  String get nameLabel => 'Nama';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Kata sandi';

  @override
  String get showPassword => 'Tampilkan kata sandi';

  @override
  String get hidePassword => 'Sembunyikan kata sandi';

  @override
  String get loginButton => 'Masuk';

  @override
  String get registerButton => 'Daftar';

  @override
  String get noAccount => 'Belum punya akun? Daftar';

  @override
  String get haveAccount => 'Sudah punya akun? Masuk';

  @override
  String get fieldRequired => 'Wajib diisi';

  @override
  String get invalidEmail => 'Masukkan email yang valid';

  @override
  String get passwordTooShort => 'Kata sandi minimal 8 karakter';

  @override
  String get registerSuccess => 'Akun berhasil dibuat, silakan masuk';

  @override
  String get storiesTitle => 'Cerita';

  @override
  String get logout => 'Keluar';

  @override
  String get logoutConfirm => 'Keluar dari akun?';

  @override
  String get cancel => 'Batal';

  @override
  String get retry => 'Coba lagi';

  @override
  String get emptyStories => 'Belum ada cerita';

  @override
  String get addStory => 'Tambah cerita';

  @override
  String get addStoryTitle => 'Cerita baru';

  @override
  String get gallery => 'Galeri';

  @override
  String get camera => 'Kamera';

  @override
  String get noPhoto => 'Belum ada foto';

  @override
  String get descriptionLabel => 'Deskripsi';

  @override
  String get uploadButton => 'Unggah';

  @override
  String get pickPhotoFirst => 'Pilih foto dulu';

  @override
  String get uploadSuccess => 'Cerita berhasil diunggah';

  @override
  String get storyDetailTitle => 'Detail cerita';

  @override
  String get tapMarkerForAddress => 'Tekan marker untuk melihat alamat';

  @override
  String get loadingAddress => 'Memuat alamat…';

  @override
  String get addressNotFound => 'Alamat tidak ditemukan';

  @override
  String get addLocation => 'Tambah lokasi (opsional)';

  @override
  String get locationAdded => 'Lokasi ditambahkan';

  @override
  String get removeLocation => 'Hapus lokasi';

  @override
  String get pickLocationTitle => 'Pilih lokasi';

  @override
  String get tapMapToPick => 'Tekan peta untuk memilih lokasi';

  @override
  String get useThisLocation => 'Pakai lokasi ini';

  @override
  String storyPhotoBy(String name) {
    return 'Foto oleh $name';
  }
}
