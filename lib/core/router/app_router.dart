// ไฟล์: app_router.dart
// คำอธิบาย: กำหนด Routing ด้วย auto_route
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/fallacy_entity.dart';
import '../../presentation/pages/home_page.dart';
import '../../presentation/pages/scanner_page.dart';
import '../../presentation/pages/analysis_form_page.dart';
import '../../presentation/pages/result_page.dart';
import '../../presentation/pages/history_page.dart';
import '../../presentation/pages/settings_page.dart';
import '../../presentation/pages/detail_page.dart';

part 'app_router.gr.dart';

/// App Router สำหรับจัดการ Navigation
@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends _$AppRouter {
  @override
  List<AutoRoute> get routes => [
        /// หน้า Home
        AutoRoute(page: HomeRoute.page, path: '/', initial: true),

        /// หน้า Scanner
        AutoRoute(page: ScannerRoute.page, path: '/scanner'),

        /// หน้า Analysis Form (รับ parameter rawText)
        AutoRoute(page: AnalysisFormRoute.page, path: '/analysis-form'),

        /// หน้า Result
        AutoRoute(page: ResultRoute.page, path: '/result'),

        /// หน้า History
        AutoRoute(page: HistoryRoute.page, path: '/history'),

        /// หน้า Settings
        AutoRoute(page: SettingsRoute.page, path: '/settings'),

        /// หน้า Detail
        AutoRoute(page: DetailRoute.page, path: '/detail'),
      ];
}