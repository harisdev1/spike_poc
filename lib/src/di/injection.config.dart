// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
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
import 'package:spike_poc/src/core/services/nutrition_stream_service.dart'
    as _i541;
import 'package:spike_poc/src/core/services/session_service.dart' as _i50;
import 'package:spike_poc/src/core/utils/image_picker_service.dart' as _i927;
import 'package:spike_poc/src/core/utils/permission_service.dart' as _i323;
import 'package:spike_poc/src/di/app_module.dart' as _i604;
import 'package:spike_poc/src/features/auth/data/datasources/auth_remote_data_source.dart'
    as _i188;
import 'package:spike_poc/src/features/auth/data/repositories/auth_repository_impl.dart'
    as _i559;
import 'package:spike_poc/src/features/auth/domain/repositories/auth_repository.dart'
    as _i1069;
import 'package:spike_poc/src/features/auth/domain/usecases/login_use_case.dart'
    as _i848;
import 'package:spike_poc/src/features/auth/domain/usecases/logout_use_case.dart'
    as _i87;
import 'package:spike_poc/src/features/auth/presentation/bloc/auth_bloc.dart'
    as _i202;
import 'package:spike_poc/src/features/ble_scanner/data/datasources/ble_data_source.dart'
    as _i601;
import 'package:spike_poc/src/features/ble_scanner/data/repositories/ble_repository_impl.dart'
    as _i46;
import 'package:spike_poc/src/features/ble_scanner/domain/repositories/ble_repository.dart'
    as _i471;
import 'package:spike_poc/src/features/ble_scanner/domain/usecases/start_ble_scan_use_case.dart'
    as _i566;
import 'package:spike_poc/src/features/ble_scanner/domain/usecases/stop_ble_scan_use_case.dart'
    as _i610;
import 'package:spike_poc/src/features/ble_scanner/domain/usecases/watch_ble_devices_use_case.dart'
    as _i47;
import 'package:spike_poc/src/features/ble_scanner/domain/usecases/watch_ble_status_use_case.dart'
    as _i281;
import 'package:spike_poc/src/features/ble_scanner/presentation/bloc/ble_scan_cubit.dart'
    as _i754;
import 'package:spike_poc/src/features/nutrition_analysis/data/datasources/nutrition_remote_data_source.dart'
    as _i697;
import 'package:spike_poc/src/features/nutrition_analysis/data/repositories/nutrition_repository_impl.dart'
    as _i590;
import 'package:spike_poc/src/features/nutrition_analysis/domain/repositories/nutrition_repository.dart'
    as _i408;
import 'package:spike_poc/src/features/nutrition_analysis/domain/usecases/get_nutrition_records.dart'
    as _i116;
import 'package:spike_poc/src/features/nutrition_analysis/domain/usecases/upload_food_image_use_case.dart'
    as _i626;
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
    gh.lazySingleton<_i323.PermissionService>(() => _i323.PermissionService());
    gh.lazySingleton<_i14.AppLogger>(() => appModule.logger);
    gh.lazySingleton<_i183.ImagePicker>(() => appModule.imagePicker);
    gh.lazySingleton<_i558.FlutterSecureStorage>(() => appModule.secureStorage);
    await gh.factoryAsync<_i280.AppSecrets>(
      () => appModule.appSecrets(gh<_i280.AppSecretsLoader>()),
      preResolve: true,
    );
    gh.lazySingleton<_i601.BleDataSource>(() => _i601.BleDataSourceImpl());
    gh.lazySingleton<_i66.AppBlocObserver>(
      () => _i66.AppBlocObserver(gh<_i14.AppLogger>()),
    );
    gh.lazySingleton<_i296.AppNavigatorObserver>(
      () => _i296.AppNavigatorObserver(gh<_i14.AppLogger>()),
    );
    gh.lazySingleton<_i927.ImagePickerService>(
      () => _i927.ImagePickerServiceImpl(gh<_i183.ImagePicker>()),
    );
    gh.lazySingleton<_i50.SessionService>(
      () => _i50.SessionService(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i538.LoggingInterceptor>(
      () => appModule.loggingInterceptor(gh<_i14.AppLogger>()),
    );
    gh.lazySingleton<_i498.AuthInterceptor>(
      () => appModule.authInterceptor(gh<_i50.SessionService>()),
    );
    gh.lazySingleton<_i471.BleRepository>(
      () => _i46.BleRepositoryImpl(gh<_i601.BleDataSource>()),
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
    gh.lazySingleton<_i566.StartBleScanUseCase>(
      () => _i566.StartBleScanUseCase(gh<_i471.BleRepository>()),
    );
    gh.lazySingleton<_i610.StopBleScanUseCase>(
      () => _i610.StopBleScanUseCase(gh<_i471.BleRepository>()),
    );
    gh.lazySingleton<_i47.WatchBleDevicesUseCase>(
      () => _i47.WatchBleDevicesUseCase(gh<_i471.BleRepository>()),
    );
    gh.lazySingleton<_i281.WatchBleStatusUseCase>(
      () => _i281.WatchBleStatusUseCase(gh<_i471.BleRepository>()),
    );
    gh.lazySingleton<_i188.AuthRemoteDataSource>(
      () => _i188.AuthRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.factory<_i754.BleScanCubit>(
      () => _i754.BleScanCubit(
        startBleScanUseCase: gh<_i566.StartBleScanUseCase>(),
        stopBleScanUseCase: gh<_i610.StopBleScanUseCase>(),
        watchBleDevicesUseCase: gh<_i47.WatchBleDevicesUseCase>(),
        watchBleStatusUseCase: gh<_i281.WatchBleStatusUseCase>(),
        permissionService: gh<_i323.PermissionService>(),
      ),
    );
    gh.lazySingleton<_i697.NutritionRemoteDataSource>(
      () => _i697.NutritionRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1069.AuthRepository>(
      () => _i559.AuthRepositoryImpl(
        gh<_i188.AuthRemoteDataSource>(),
        gh<_i50.SessionService>(),
      ),
    );
    gh.lazySingleton<_i541.NutritionStreamService>(
      () => _i541.NutritionStreamService(
        gh<_i361.Dio>(),
        gh<_i50.SessionService>(),
      ),
    );
    gh.lazySingleton<_i408.NutritionRepository>(
      () =>
          _i590.NutritionRepositoryImpl(gh<_i697.NutritionRemoteDataSource>()),
    );
    gh.lazySingleton<_i116.GetNutritionRecordsUseCase>(
      () => _i116.GetNutritionRecordsUseCase(gh<_i408.NutritionRepository>()),
    );
    gh.lazySingleton<_i626.UploadFoodImageUseCase>(
      () => _i626.UploadFoodImageUseCase(gh<_i408.NutritionRepository>()),
    );
    gh.lazySingleton<_i848.LoginUseCase>(
      () => _i848.LoginUseCase(gh<_i1069.AuthRepository>()),
    );
    gh.lazySingleton<_i87.LogoutUseCase>(
      () => _i87.LogoutUseCase(gh<_i1069.AuthRepository>()),
    );
    gh.factory<_i738.NutritionRecordsCubit>(
      () => _i738.NutritionRecordsCubit(
        getNutritionRecordsUseCase: gh<_i116.GetNutritionRecordsUseCase>(),
      ),
    );
    gh.factory<_i202.AuthBloc>(
      () => _i202.AuthBloc(
        loginUseCase: gh<_i848.LoginUseCase>(),
        logoutUseCase: gh<_i87.LogoutUseCase>(),
        sessionService: gh<_i50.SessionService>(),
      ),
    );
    gh.factory<_i1061.NutritionUploadCubit>(
      () => _i1061.NutritionUploadCubit(
        uploadFoodImageUseCase: gh<_i626.UploadFoodImageUseCase>(),
        streamService: gh<_i541.NutritionStreamService>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i604.AppModule {}
