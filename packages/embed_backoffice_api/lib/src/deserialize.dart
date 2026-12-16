import 'package:embed_backoffice_api/src/model/administrator_invitation_request.dart';
import 'package:embed_backoffice_api/src/model/administrator_login_email_request.dart';
import 'package:embed_backoffice_api/src/model/app_version_request.dart';
import 'package:embed_backoffice_api/src/model/app_version_response.dart';
import 'package:embed_backoffice_api/src/model/base_catalog_request.dart';
import 'package:embed_backoffice_api/src/model/base_catalog_response.dart';
import 'package:embed_backoffice_api/src/model/base_catalog_service.dart';
import 'package:embed_backoffice_api/src/model/base_template_content.dart';
import 'package:embed_backoffice_api/src/model/base_template_create_request.dart';
import 'package:embed_backoffice_api/src/model/base_template_question.dart';
import 'package:embed_backoffice_api/src/model/base_template_response.dart';
import 'package:embed_backoffice_api/src/model/base_template_update_request.dart';
import 'package:embed_backoffice_api/src/model/base_template_version_request.dart';
import 'package:embed_backoffice_api/src/model/center_administrator_response.dart';
import 'package:embed_backoffice_api/src/model/center_create_request.dart';
import 'package:embed_backoffice_api/src/model/center_deletion_account.dart';
import 'package:embed_backoffice_api/src/model/center_deletion_request.dart';
import 'package:embed_backoffice_api/src/model/center_deletion_response.dart';
import 'package:embed_backoffice_api/src/model/center_module.dart';
import 'package:embed_backoffice_api/src/model/center_modules_update_request.dart';
import 'package:embed_backoffice_api/src/model/center_page_response.dart';
import 'package:embed_backoffice_api/src/model/center_response.dart';
import 'package:embed_backoffice_api/src/model/center_status_change_request.dart';
import 'package:embed_backoffice_api/src/model/center_summary_response.dart';
import 'package:embed_backoffice_api/src/model/center_type_request.dart';
import 'package:embed_backoffice_api/src/model/center_type_response.dart';
import 'package:embed_backoffice_api/src/model/center_update_request.dart';
import 'package:embed_backoffice_api/src/model/center_usage_response.dart';
import 'package:embed_backoffice_api/src/model/client_term_request.dart';
import 'package:embed_backoffice_api/src/model/client_term_response.dart';
import 'package:embed_backoffice_api/src/model/country_response.dart';
import 'package:embed_backoffice_api/src/model/field_error.dart';
import 'package:embed_backoffice_api/src/model/page_metadata.dart';
import 'package:embed_backoffice_api/src/model/platform_user_invite_request.dart';
import 'package:embed_backoffice_api/src/model/platform_user_invited_response.dart';
import 'package:embed_backoffice_api/src/model/platform_user_response.dart';
import 'package:embed_backoffice_api/src/model/platform_user_status_request.dart';
import 'package:embed_backoffice_api/src/model/problem_detail.dart';
import 'package:embed_backoffice_api/src/model/token_response.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

  ReturnType deserialize<ReturnType, BaseType>(dynamic value, String targetType, {bool growable= true}) {
      switch (targetType) {
        case 'String':
          return '$value' as ReturnType;
        case 'int':
          return (value is int ? value : int.parse('$value')) as ReturnType;
        case 'bool':
          if (value is bool) {
            return value as ReturnType;
          }
          final valueString = '$value'.toLowerCase();
          return (valueString == 'true' || valueString == '1') as ReturnType;
        case 'double':
          return (value is double ? value : double.parse('$value')) as ReturnType;
        case 'AdministratorInvitationRequest':
          return AdministratorInvitationRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdministratorLoginEmailRequest':
          return AdministratorLoginEmailRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppVersionPlatform':
          
          
        case 'AppVersionRequest':
          return AppVersionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppVersionResponse':
          return AppVersionResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseCatalogRequest':
          return BaseCatalogRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseCatalogResponse':
          return BaseCatalogResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseCatalogService':
          return BaseCatalogService.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseTemplateContent':
          return BaseTemplateContent.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseTemplateCreateRequest':
          return BaseTemplateCreateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseTemplateQuestion':
          return BaseTemplateQuestion.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseTemplateResponse':
          return BaseTemplateResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseTemplateType':
          
          
        case 'BaseTemplateUpdateRequest':
          return BaseTemplateUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseTemplateVersionRequest':
          return BaseTemplateVersionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BillingMode':
          
          
        case 'CenterAdministratorResponse':
          return CenterAdministratorResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterCreateRequest':
          return CenterCreateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterDeletionAccount':
          return CenterDeletionAccount.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterDeletionRequest':
          return CenterDeletionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterDeletionResponse':
          return CenterDeletionResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterModule':
          return CenterModule.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterModuleCode':
          
          
        case 'CenterModulesUpdateRequest':
          return CenterModulesUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterPageResponse':
          return CenterPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterResponse':
          return CenterResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterStatus':
          
          
        case 'CenterStatusChangeRequest':
          return CenterStatusChangeRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterSummaryResponse':
          return CenterSummaryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterTypeRequest':
          return CenterTypeRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterTypeResponse':
          return CenterTypeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterUpdateRequest':
          return CenterUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterUsageResponse':
          return CenterUsageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientTermRequest':
          return ClientTermRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientTermResponse':
          return ClientTermResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CountryResponse':
          return CountryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FieldError':
          return FieldError.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PageMetadata':
          return PageMetadata.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PlatformUserInviteRequest':
          return PlatformUserInviteRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PlatformUserInvitedResponse':
          return PlatformUserInvitedResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PlatformUserResponse':
          return PlatformUserResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PlatformUserRole':
          
          
        case 'PlatformUserStatusRequest':
          return PlatformUserStatusRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProblemDetail':
          return ProblemDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TokenResponse':
          return TokenResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        default:
          RegExpMatch? match;

          if (value is List && (match = _regList.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toList(growable: growable) as ReturnType;
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toSet() as ReturnType;
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
            targetType = match![1]!.trim(); // ignore: parameter_assignments
            return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable)),
            ) as ReturnType;
          }
          break;
    }
    throw Exception('Cannot deserialize');
  }