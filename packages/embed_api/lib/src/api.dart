//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'package:dio/dio.dart';
import 'package:embed_api/src/auth/api_key_auth.dart';
import 'package:embed_api/src/auth/basic_auth.dart';
import 'package:embed_api/src/auth/bearer_auth.dart';
import 'package:embed_api/src/auth/oauth.dart';
import 'package:embed_api/src/api/app_agenda_api.dart';
import 'package:embed_api/src/api/app_agenda_review_api.dart';
import 'package:embed_api/src/api/app_appointments_api.dart';
import 'package:embed_api/src/api/app_auth_api.dart';
import 'package:embed_api/src/api/app_branches_api.dart';
import 'package:embed_api/src/api/app_cash_api.dart';
import 'package:embed_api/src/api/app_catalog_api.dart';
import 'package:embed_api/src/api/app_center_api.dart';
import 'package:embed_api/src/api/app_client_maintenance_api.dart';
import 'package:embed_api/src/api/app_clients_api.dart';
import 'package:embed_api/src/api/app_clinical_api.dart';
import 'package:embed_api/src/api/app_devices_api.dart';
import 'package:embed_api/src/api/app_employees_api.dart';
import 'package:embed_api/src/api/app_exports_api.dart';
import 'package:embed_api/src/api/app_flow_api.dart';
import 'package:embed_api/src/api/app_messages_api.dart';
import 'package:embed_api/src/api/app_offline_api.dart';
import 'package:embed_api/src/api/app_onboarding_api.dart';
import 'package:embed_api/src/api/app_reports_api.dart';
import 'package:embed_api/src/api/app_resources_api.dart';
import 'package:embed_api/src/api/app_sale_follow_up_api.dart';
import 'package:embed_api/src/api/app_sales_api.dart';
import 'package:embed_api/src/api/app_schedules_api.dart';
import 'package:embed_api/src/api/app_templates_api.dart';
import 'package:embed_api/src/api/app_version_api.dart';

class EmbedApi {
  static const String basePath = r'http://localhost';

  final Dio dio;
  EmbedApi({
    Dio? dio,
    String? basePathOverride,
    List<Interceptor>? interceptors,
  })  : 
        this.dio = dio ??
            Dio(BaseOptions(
              baseUrl: basePathOverride ?? basePath,
              connectTimeout: const Duration(milliseconds: 5000),
              receiveTimeout: const Duration(milliseconds: 3000),
            )) {
    if (interceptors == null) {
      this.dio.interceptors.addAll([
        OAuthInterceptor(),
        BasicAuthInterceptor(),
        BearerAuthInterceptor(),
        ApiKeyAuthInterceptor(),
      ]);
    } else {
      this.dio.interceptors.addAll(interceptors);
    }
  }

  void setOAuthToken(String name, String token) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor) as OAuthInterceptor).tokens[name] = token;
    }
  }

  /// Removes the OAuth token associated with the given [name].
  ///
  /// If no [OAuthInterceptor] is registered or no token exists for the given
  /// [name], this method has no effect.
  void removeOAuthToken(String name) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor) as OAuthInterceptor).tokens.remove(name);
    }
  }

  void setBearerAuth(String name, String token) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor) as BearerAuthInterceptor).tokens[name] = token;
    }
  }

  /// Removes the bearer authentication token associated with the given [name].
  ///
  /// If no [BearerAuthInterceptor] is registered or no token exists for the
  /// given [name], this method has no effect.
  void removeBearerAuth(String name) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor) as BearerAuthInterceptor).tokens.remove(name);
    }
  }

  void setBasicAuth(String name, String username, String password) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor) as BasicAuthInterceptor).authInfo[name] = BasicAuthInfo(username, password);
    }
  }

  /// Removes the basic authentication credentials associated with the given [name].
  ///
  /// If no [BasicAuthInterceptor] is registered or no credentials exist for the
  /// given [name], this method has no effect.
  void removeBasicAuth(String name) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor) as BasicAuthInterceptor).authInfo.remove(name);
    }
  }

  void setApiKey(String name, String apiKey) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((element) => element is ApiKeyAuthInterceptor) as ApiKeyAuthInterceptor).apiKeys[name] = apiKey;
    }
  }

  /// Removes the API key associated with the given [name].
  ///
  /// If no [ApiKeyAuthInterceptor] is registered or no API key exists for the
  /// given [name], this method has no effect.
  void removeApiKey(String name) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((element) => element is ApiKeyAuthInterceptor) as ApiKeyAuthInterceptor).apiKeys.remove(name);
    }
  }

  /// Get AppAgendaApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppAgendaApi getAppAgendaApi() {
    return AppAgendaApi(dio);
  }

  /// Get AppAgendaReviewApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppAgendaReviewApi getAppAgendaReviewApi() {
    return AppAgendaReviewApi(dio);
  }

  /// Get AppAppointmentsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppAppointmentsApi getAppAppointmentsApi() {
    return AppAppointmentsApi(dio);
  }

  /// Get AppAuthApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppAuthApi getAppAuthApi() {
    return AppAuthApi(dio);
  }

  /// Get AppBranchesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppBranchesApi getAppBranchesApi() {
    return AppBranchesApi(dio);
  }

  /// Get AppCashApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppCashApi getAppCashApi() {
    return AppCashApi(dio);
  }

  /// Get AppCatalogApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppCatalogApi getAppCatalogApi() {
    return AppCatalogApi(dio);
  }

  /// Get AppCenterApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppCenterApi getAppCenterApi() {
    return AppCenterApi(dio);
  }

  /// Get AppClientMaintenanceApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppClientMaintenanceApi getAppClientMaintenanceApi() {
    return AppClientMaintenanceApi(dio);
  }

  /// Get AppClientsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppClientsApi getAppClientsApi() {
    return AppClientsApi(dio);
  }

  /// Get AppClinicalApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppClinicalApi getAppClinicalApi() {
    return AppClinicalApi(dio);
  }

  /// Get AppDevicesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppDevicesApi getAppDevicesApi() {
    return AppDevicesApi(dio);
  }

  /// Get AppEmployeesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppEmployeesApi getAppEmployeesApi() {
    return AppEmployeesApi(dio);
  }

  /// Get AppExportsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppExportsApi getAppExportsApi() {
    return AppExportsApi(dio);
  }

  /// Get AppFlowApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppFlowApi getAppFlowApi() {
    return AppFlowApi(dio);
  }

  /// Get AppMessagesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppMessagesApi getAppMessagesApi() {
    return AppMessagesApi(dio);
  }

  /// Get AppOfflineApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppOfflineApi getAppOfflineApi() {
    return AppOfflineApi(dio);
  }

  /// Get AppOnboardingApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppOnboardingApi getAppOnboardingApi() {
    return AppOnboardingApi(dio);
  }

  /// Get AppReportsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppReportsApi getAppReportsApi() {
    return AppReportsApi(dio);
  }

  /// Get AppResourcesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppResourcesApi getAppResourcesApi() {
    return AppResourcesApi(dio);
  }

  /// Get AppSaleFollowUpApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppSaleFollowUpApi getAppSaleFollowUpApi() {
    return AppSaleFollowUpApi(dio);
  }

  /// Get AppSalesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppSalesApi getAppSalesApi() {
    return AppSalesApi(dio);
  }

  /// Get AppSchedulesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppSchedulesApi getAppSchedulesApi() {
    return AppSchedulesApi(dio);
  }

  /// Get AppTemplatesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppTemplatesApi getAppTemplatesApi() {
    return AppTemplatesApi(dio);
  }

  /// Get AppVersionApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppVersionApi getAppVersionApi() {
    return AppVersionApi(dio);
  }
}
