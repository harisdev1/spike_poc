// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:image_picker/image_picker.dart' as _i183;
import 'package:injectable/injectable.dart' as _i526;
import 'package:spike_poc/src/core/config/app_secrets.dart' as _i280;
import 'package:spike_poc/src/core/logger/app_logger.dart' as _i14;
import 'package:spike_poc/src/core/network/dio/dio_factory.dart' as _i12;
import 'package:spike_poc/src/core/network/interceptors/auth_interceptor.dart'
    as _i498;
import 'package:spike_poc/src/core/network/interceptors/logging_interceptor.dart'
    as _i538;
import 'package:spike_poc/src/core/observers/app_bloc_observer.dart' as _i66;
import 'package:spike_poc/src/core/observers/app_navigator_observer.dart'
    as _i296;
import 'package:spike_poc/src/core/utils/image_picker_service.dart' as _i927;
import 'package:spike_poc/src/di/app_module.dart' as _i604;
import 'package:spike_poc/src/features/nutrition_analysis/data/datasources/nutrition_remote_data_source.dart'
    as _i697;
import 'package:spike_poc/src/features/nutrition_analysis/data/repositories/nutrition_repository_impl.dart'
    as _i590;
import 'package:spike_poc/src/features/nutrition_analysis/domain/repositories/nutrition_repository.dart'
    as _i408;
import 'package:spike_poc/src/features/nutrition_analysis/domain/usecases/analyze_food_image.dart'
    as _i404;
import 'package:spike_poc/src/features/nutrition_analysis/domain/usecases/get_nutrition_records.dart'
    as _i116;
import 'package:spike_poc/src/features/nutrition_analysis/presentation/bloc/records/nutrition_records_cubit.dart'
    as _i738;
import 'package:spike_poc/src/features/nutrition_analysis/presentation/bloc/upload/nutrition_upload_cubit.dart'
    as _i1061;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    gh.lazySingleton<_i280.AppSecretsLoader>(() => _i280.AppSecretsLoader());
    gh.lazySingleton<_i14.AppLogger>(() => appModule.logger);
    gh.lazySingleton<_i183.ImagePicker>(() => appModule.imagePicker);
    await gh.factoryAsync<_i280.AppSecrets>(
      () => appModule.appSecrets(gh<_i280.AppSecretsLoader>()),
      preResolve: true,
    );
    gh.lazySingleton<_i66.AppBlocObserver>(
      () => _i66.AppBlocObserver(gh<_i14.AppLogger>()),
    );
    gh.lazySingleton<_i296.AppNavigatorObserver>(
      () => _i296.AppNavigatorObserver(gh<_i14.AppLogger>()),
    );
    gh.lazySingleton<_i927.ImagePickerService>(
      () => _i927.ImagePickerServiceImpl(gh<_i183.ImagePicker>()),
    );
    gh.lazySingleton<_i498.AuthInterceptor>(
      () => appModule.authInterceptor(gh<_i280.AppSecrets>()),
    );
    gh.lazySingleton<_i538.LoggingInterceptor>(
      () => appModule.loggingInterceptor(gh<_i14.AppLogger>()),
    );
    gh.lazySingleton<_i12.DioFactory>(
      () => appModule.dioFactory(
        gh<_i498.AuthInterceptor>(),
        gh<_i538.LoggingInterceptor>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => appModule.dio(gh<_i12.DioFactory>(), gh<_i280.AppSecrets>()),
    );
    gh.lazySingleton<_i697.NutritionRemoteDataSource>(
      () => _i697.NutritionRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i408.NutritionRepository>(
      () =>
          _i590.NutritionRepositoryImpl(gh<_i697.NutritionRemoteDataSource>()),
    );
    gh.lazySingleton<_i404.AnalyzeFoodImageUseCase>(
      () => _i404.AnalyzeFoodImageUseCase(gh<_i408.NutritionRepository>()),
    );
    gh.lazySingleton<_i116.GetNutritionRecordsUseCase>(
      () => _i116.GetNutritionRecordsUseCase(gh<_i408.NutritionRepository>()),
    );
    gh.factory<_i738.NutritionRecordsCubit>(
      () => _i738.NutritionRecordsCubit(
        getNutritionRecordsUseCase: gh<_i116.GetNutritionRecordsUseCase>(),
      ),
    );
    gh.factory<_i1061.NutritionUploadCubit>(
      () => _i1061.NutritionUploadCubit(
        analyzeFoodImageUseCase: gh<_i404.AnalyzeFoodImageUseCase>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i604.AppModule {}
