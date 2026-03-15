// ไฟล์: injection.dart
// คำอธิบาย: Dependency Injection ด้วย get_it
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/dio_client.dart';
import '../core/router/app_router.dart';
import '../data/database/app_database.dart';
import '../data/datasources/local/fallacy_local_data_source.dart';
import '../data/datasources/remote/fallacy_remote_data_source.dart';
import '../data/datasources/remote/sentiment_remote_data_source.dart';
import '../data/repositories/fallacy_repository_impl.dart';
import '../data/repositories/sentiment_repository_impl.dart';
import '../domain/repositories/fallacy_repository.dart';
import '../domain/repositories/sentiment_repository.dart';
import '../domain/usecases/analyze_fallacy_usecase.dart';
import '../domain/usecases/analyze_sentiment_usecase.dart';
import '../presentation/bloc/analyzer/analyzer_bloc.dart';
import '../presentation/bloc/scanner/scanner_bloc.dart';
import '../presentation/bloc/sentiment/sentiment_bloc.dart';
import '../presentation/bloc/theme/theme_cubit.dart';

/// Service Locator instance
final GetIt getIt = GetIt.instance;

/// เริ่มต้น Dependency Injection
Future<void> initializeDependencies() async {
  print('เริ่มต้น Dependency Injection...');

  // ==================== Core ====================
  
  /// Dio Client
  getIt.registerSingleton<DioClient>(DioClient());

  /// SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  /// Hive Cache Box (สำหรับ Caching ผลลัพธ์ AI)
  await Hive.initFlutter();
  final cacheBox = await Hive.openBox<dynamic>('fallacy_cache_box');
  getIt.registerSingleton<Box<dynamic>>(cacheBox);

  /// Drift Database (ฐานข้อมูลหลักสำหรับเก็บประวัติ)
  final database = AppDatabase();
  getIt.registerSingleton<AppDatabase>(database);

  // ==================== Data Sources ====================
  
  /// Remote Data Source
  getIt.registerFactory<FallacyRemoteDataSource>(
    () => FallacyRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  /// Local Data Source (ใช้ Drift + Hive)
  getIt.registerFactory<FallacyLocalDataSource>(
    () => FallacyLocalDataSourceImpl(
      database: getIt<AppDatabase>(),
      cacheBox: getIt<Box<dynamic>>(),
    ),
  );

  /// Sentiment Remote Data Source
  getIt.registerFactory<SentimentRemoteDataSource>(
    () => SentimentRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // ==================== Repositories ====================
  
  /// Fallacy Repository
  getIt.registerFactory<FallacyRepository>(
    () => FallacyRepositoryImpl(
      remoteDataSource: getIt<FallacyRemoteDataSource>(),
      localDataSource: getIt<FallacyLocalDataSource>(),
    ),
  );

  /// Sentiment Repository
  getIt.registerFactory<SentimentRepository>(
    () => SentimentRepositoryImpl(
      remoteDataSource: getIt<SentimentRemoteDataSource>(),
    ),
  );

  // ==================== Use Cases ====================
  
  /// Analyze Fallacy UseCase
  getIt.registerFactory<AnalyzeFallacyUseCase>(
    () => AnalyzeFallacyUseCase(getIt<FallacyRepository>()),
  );

  /// Get History UseCase
  getIt.registerFactory<GetHistoryUseCase>(
    () => GetHistoryUseCase(getIt<FallacyRepository>()),
  );

  /// Get Analysis By ID UseCase
  getIt.registerFactory<GetAnalysisByIdUseCase>(
    () => GetAnalysisByIdUseCase(getIt<FallacyRepository>()),
  );

  /// Delete Analysis UseCase
  getIt.registerFactory<DeleteAnalysisUseCase>(
    () => DeleteAnalysisUseCase(getIt<FallacyRepository>()),
  );

  /// Clear Cache UseCase
  getIt.registerFactory<ClearCacheUseCase>(
    () => ClearCacheUseCase(getIt<FallacyRepository>()),
  );

  /// Analyze Sentiment UseCase
  getIt.registerFactory<AnalyzeSentimentUseCase>(
    () => AnalyzeSentimentUseCase(getIt<SentimentRepository>()),
  );

  // ==================== BLoCs ====================
  
  /// Analyzer Bloc
  getIt.registerFactory<AnalyzerBloc>(
    () => AnalyzerBloc(analyzeFallacyUseCase: getIt<AnalyzeFallacyUseCase>()),
  );

  /// Scanner Bloc
  getIt.registerFactory<ScannerBloc>(ScannerBloc.new);

  /// Sentiment Bloc
  getIt.registerFactory<SentimentBloc>(
    () => SentimentBloc(analyzeSentimentUseCase: getIt<AnalyzeSentimentUseCase>()),
  );

  /// Theme Cubit
  getIt.registerSingleton<ThemeCubit>(
    ThemeCubit(prefs: getIt<SharedPreferences>()),
  );

  // ==================== Router ====================
  
  /// App Router
  getIt.registerSingleton<AppRouter>(AppRouter());

  print('Dependency Injection เสร็จสมบูรณ์');
}