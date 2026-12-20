import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:story_app/data/data_source/auth_local_data_source.dart';
import 'package:story_app/data/data_source/auth_remote_data_source.dart';
import 'package:story_app/data/data_source/story_remote_data_source.dart';
import 'package:story_app/domain/repositories/auth_repository.dart';
import 'package:story_app/domain/repositories/location_repository.dart';
import 'package:story_app/domain/repositories/story_repository.dart';
import 'package:story_app/domain/usecase/auth/get_session_usecase.dart';
import 'package:story_app/domain/usecase/auth/login_usecase.dart';
import 'package:story_app/domain/usecase/auth/logout_usecase.dart';
import 'package:story_app/domain/usecase/auth/register_usecase.dart';
import 'package:story_app/domain/usecase/location/get_address_usecase.dart';
import 'package:story_app/domain/usecase/story/add_story_usecase.dart';
import 'package:story_app/domain/usecase/story/get_stories_usecase.dart';
import 'package:story_app/domain/usecase/story/get_story_detail_by_id_usecase.dart';

@GenerateMocks(
  [
    AuthRepository,
    StoryRepository,
    AuthRemoteDataSource,
    AuthLocalDataSource,
    StoryRemoteDataSource,
    LoginUsecase,
    RegisterUsecase,
    GetSessionUsecase,
    LogoutUsecase,
    GetStoriesUsecase,
    GetStoryDetailByIdUsecase,
    AddStoryUsecase,
    LocationRepository,
    GetAddressUsecase,
    Geocoding,
  ],
  customMocks: [MockSpec<http.Client>(as: #MockHttpClient)],
)
void main() {}
