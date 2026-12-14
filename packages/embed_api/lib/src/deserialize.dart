import 'package:embed_api/src/model/activity_page_response.dart';
import 'package:embed_api/src/model/activity_response.dart';
import 'package:embed_api/src/model/affected_appointment_response.dart';
import 'package:embed_api/src/model/agenda_changes_response.dart';
import 'package:embed_api/src/model/allergy_test_request.dart';
import 'package:embed_api/src/model/allergy_test_response.dart';
import 'package:embed_api/src/model/app_version_policy_response.dart';
import 'package:embed_api/src/model/appointment_cancellation_request.dart';
import 'package:embed_api/src/model/appointment_client.dart';
import 'package:embed_api/src/model/appointment_flow_response.dart';
import 'package:embed_api/src/model/appointment_line_request.dart';
import 'package:embed_api/src/model/appointment_line_response.dart';
import 'package:embed_api/src/model/appointment_not_performed_request.dart';
import 'package:embed_api/src/model/appointment_phase.dart';
import 'package:embed_api/src/model/appointment_request.dart';
import 'package:embed_api/src/model/appointment_response.dart';
import 'package:embed_api/src/model/appointment_slot_response.dart';
import 'package:embed_api/src/model/appointment_warning.dart';
import 'package:embed_api/src/model/attendance_incident_response.dart';
import 'package:embed_api/src/model/availability_line_quote.dart';
import 'package:embed_api/src/model/availability_line_request.dart';
import 'package:embed_api/src/model/availability_request.dart';
import 'package:embed_api/src/model/availability_response.dart';
import 'package:embed_api/src/model/awaiting_consent_response.dart';
import 'package:embed_api/src/model/base_catalog_adoption_request.dart';
import 'package:embed_api/src/model/base_catalog_adoption_request_services_inner.dart';
import 'package:embed_api/src/model/base_catalog_adoption_response.dart';
import 'package:embed_api/src/model/base_service_response.dart';
import 'package:embed_api/src/model/base_template_response.dart';
import 'package:embed_api/src/model/booking_rules.dart';
import 'package:embed_api/src/model/branch_day_response.dart';
import 'package:embed_api/src/model/branch_holiday_decision_request.dart';
import 'package:embed_api/src/model/branch_holiday_response.dart';
import 'package:embed_api/src/model/branch_response.dart';
import 'package:embed_api/src/model/branch_update_request.dart';
import 'package:embed_api/src/model/business_data.dart';
import 'package:embed_api/src/model/business_data_options.dart';
import 'package:embed_api/src/model/buyer_document_type_option.dart';
import 'package:embed_api/src/model/cash_breakdown.dart';
import 'package:embed_api/src/model/cash_closing_request.dart';
import 'package:embed_api/src/model/cash_method_total.dart';
import 'package:embed_api/src/model/cash_movement_request.dart';
import 'package:embed_api/src/model/cash_movement_response.dart';
import 'package:embed_api/src/model/cash_opening_request.dart';
import 'package:embed_api/src/model/cash_rules.dart';
import 'package:embed_api/src/model/cash_sale_entry.dart';
import 'package:embed_api/src/model/cash_session_response.dart';
import 'package:embed_api/src/model/cash_session_summary.dart';
import 'package:embed_api/src/model/category_create_request.dart';
import 'package:embed_api/src/model/category_response.dart';
import 'package:embed_api/src/model/category_update_request.dart';
import 'package:embed_api/src/model/center_logo_request.dart';
import 'package:embed_api/src/model/center_type_option.dart';
import 'package:embed_api/src/model/client_alert_request.dart';
import 'package:embed_api/src/model/client_alert_response.dart';
import 'package:embed_api/src/model/client_attendance_response.dart';
import 'package:embed_api/src/model/client_authorization_request.dart';
import 'package:embed_api/src/model/client_authorization_response.dart';
import 'package:embed_api/src/model/client_booking_response.dart';
import 'package:embed_api/src/model/client_credit_response.dart';
import 'package:embed_api/src/model/client_document_type_response.dart';
import 'package:embed_api/src/model/client_fiscal_data.dart';
import 'package:embed_api/src/model/client_import_confirmation_request.dart';
import 'package:embed_api/src/model/client_import_request.dart';
import 'package:embed_api/src/model/client_import_response.dart';
import 'package:embed_api/src/model/client_import_row_response.dart';
import 'package:embed_api/src/model/client_merge_request.dart';
import 'package:embed_api/src/model/client_mode_response.dart';
import 'package:embed_api/src/model/client_page_response.dart';
import 'package:embed_api/src/model/client_request.dart';
import 'package:embed_api/src/model/client_response.dart';
import 'package:embed_api/src/model/client_summary_response.dart';
import 'package:embed_api/src/model/client_tag_request.dart';
import 'package:embed_api/src/model/client_tag_response.dart';
import 'package:embed_api/src/model/client_term_option.dart';
import 'package:embed_api/src/model/client_visit_response.dart';
import 'package:embed_api/src/model/client_visit_service.dart';
import 'package:embed_api/src/model/client_visits_response.dart';
import 'package:embed_api/src/model/clinical_access_page_response.dart';
import 'package:embed_api/src/model/clinical_access_response.dart';
import 'package:embed_api/src/model/clinical_questionnaire.dart';
import 'package:embed_api/src/model/clinical_record_response.dart';
import 'package:embed_api/src/model/clinical_rules.dart';
import 'package:embed_api/src/model/clinical_summary_response.dart';
import 'package:embed_api/src/model/closure_create_request.dart';
import 'package:embed_api/src/model/closure_response.dart';
import 'package:embed_api/src/model/consent_cover.dart';
import 'package:embed_api/src/model/consent_form.dart';
import 'package:embed_api/src/model/consent_signature_request.dart';
import 'package:embed_api/src/model/consent_validity_request.dart';
import 'package:embed_api/src/model/credit_movement_response.dart';
import 'package:embed_api/src/model/credit_refund_request.dart';
import 'package:embed_api/src/model/data_export_response.dart';
import 'package:embed_api/src/model/day_hours_slot.dart';
import 'package:embed_api/src/model/day_review_item_response.dart';
import 'package:embed_api/src/model/deposit_deadline_request.dart';
import 'package:embed_api/src/model/deposit_response.dart';
import 'package:embed_api/src/model/device_link_request.dart';
import 'package:embed_api/src/model/device_link_response.dart';
import 'package:embed_api/src/model/device_response.dart';
import 'package:embed_api/src/model/discount.dart';
import 'package:embed_api/src/model/employee_block_request.dart';
import 'package:embed_api/src/model/employee_block_response.dart';
import 'package:embed_api/src/model/employee_create_request.dart';
import 'package:embed_api/src/model/employee_level_request.dart';
import 'package:embed_api/src/model/employee_level_response.dart';
import 'package:embed_api/src/model/employee_pin_request.dart';
import 'package:embed_api/src/model/employee_response.dart';
import 'package:embed_api/src/model/employee_services_request.dart';
import 'package:embed_api/src/model/employee_services_response.dart';
import 'package:embed_api/src/model/employee_update_request.dart';
import 'package:embed_api/src/model/equipment_request.dart';
import 'package:embed_api/src/model/equipment_response.dart';
import 'package:embed_api/src/model/field_error.dart';
import 'package:embed_api/src/model/fiscal_document_response.dart';
import 'package:embed_api/src/model/flow_authorization_request.dart';
import 'package:embed_api/src/model/flow_line.dart';
import 'package:embed_api/src/model/flow_step.dart';
import 'package:embed_api/src/model/guardian_signature.dart';
import 'package:embed_api/src/model/handover_left_response.dart';
import 'package:embed_api/src/model/handover_request.dart';
import 'package:embed_api/src/model/handover_response.dart';
import 'package:embed_api/src/model/handover_summary_response.dart';
import 'package:embed_api/src/model/health_questionnaire_request.dart';
import 'package:embed_api/src/model/incident_justification_request.dart';
import 'package:embed_api/src/model/level_price.dart';
import 'package:embed_api/src/model/line_not_performed_request.dart';
import 'package:embed_api/src/model/line_start_request.dart';
import 'package:embed_api/src/model/message_template_request.dart';
import 'package:embed_api/src/model/message_template_response.dart';
import 'package:embed_api/src/model/offline_action_request.dart';
import 'package:embed_api/src/model/offline_action_result.dart';
import 'package:embed_api/src/model/offline_sync_request.dart';
import 'package:embed_api/src/model/offline_sync_response.dart';
import 'package:embed_api/src/model/onboarding_response.dart';
import 'package:embed_api/src/model/onboarding_step_mark_request.dart';
import 'package:embed_api/src/model/onboarding_step_response.dart';
import 'package:embed_api/src/model/opening_hours_slot.dart';
import 'package:embed_api/src/model/own_center_response.dart';
import 'package:embed_api/src/model/page_metadata.dart';
import 'package:embed_api/src/model/payment_method_fee_request.dart';
import 'package:embed_api/src/model/payment_method_order_request.dart';
import 'package:embed_api/src/model/payment_method_response.dart';
import 'package:embed_api/src/model/payment_method_update_request.dart';
import 'package:embed_api/src/model/pending_charge_response.dart';
import 'package:embed_api/src/model/pin_change_request.dart';
import 'package:embed_api/src/model/pin_employee_response.dart';
import 'package:embed_api/src/model/pin_login_request.dart';
import 'package:embed_api/src/model/pin_screen_response.dart';
import 'package:embed_api/src/model/problem_detail.dart';
import 'package:embed_api/src/model/product_request.dart';
import 'package:embed_api/src/model/product_response.dart';
import 'package:embed_api/src/model/professional_price.dart';
import 'package:embed_api/src/model/professional_response.dart';
import 'package:embed_api/src/model/questionnaire_answer.dart';
import 'package:embed_api/src/model/questionnaire_form.dart';
import 'package:embed_api/src/model/quick_sale_request.dart';
import 'package:embed_api/src/model/recurring_appointment_request.dart';
import 'package:embed_api/src/model/recurring_appointment_response.dart';
import 'package:embed_api/src/model/refund_request.dart';
import 'package:embed_api/src/model/reminder_response.dart';
import 'package:embed_api/src/model/report_column.dart';
import 'package:embed_api/src/model/report_metric.dart';
import 'package:embed_api/src/model/report_period.dart';
import 'package:embed_api/src/model/report_response.dart';
import 'package:embed_api/src/model/report_table.dart';
import 'package:embed_api/src/model/reschedule_notice_response.dart';
import 'package:embed_api/src/model/resource_block_create_request.dart';
import 'package:embed_api/src/model/resource_block_response.dart';
import 'package:embed_api/src/model/room_request.dart';
import 'package:embed_api/src/model/room_response.dart';
import 'package:embed_api/src/model/sale_client.dart';
import 'package:embed_api/src/model/sale_client_request.dart';
import 'package:embed_api/src/model/sale_document_options_response.dart';
import 'package:embed_api/src/model/sale_document_request.dart';
import 'package:embed_api/src/model/sale_document_type_option.dart';
import 'package:embed_api/src/model/sale_extra_service_request.dart';
import 'package:embed_api/src/model/sale_line_response.dart';
import 'package:embed_api/src/model/sale_payment_item.dart';
import 'package:embed_api/src/model/sale_payment_request.dart';
import 'package:embed_api/src/model/sale_payment_response.dart';
import 'package:embed_api/src/model/sale_product_line.dart';
import 'package:embed_api/src/model/sale_refund_line_response.dart';
import 'package:embed_api/src/model/sale_refund_request.dart';
import 'package:embed_api/src/model/sale_refund_response.dart';
import 'package:embed_api/src/model/sale_response.dart';
import 'package:embed_api/src/model/sale_service_discount.dart';
import 'package:embed_api/src/model/sale_update_request.dart';
import 'package:embed_api/src/model/sale_void_request.dart';
import 'package:embed_api/src/model/schedule_exception_request.dart';
import 'package:embed_api/src/model/schedule_exception_response.dart';
import 'package:embed_api/src/model/schedule_pattern_day.dart';
import 'package:embed_api/src/model/schedule_pattern_request.dart';
import 'package:embed_api/src/model/schedule_pattern_response.dart';
import 'package:embed_api/src/model/screen_lock_request.dart';
import 'package:embed_api/src/model/service_phase.dart';
import 'package:embed_api/src/model/service_request.dart';
import 'package:embed_api/src/model/service_response.dart';
import 'package:embed_api/src/model/service_summary_response.dart';
import 'package:embed_api/src/model/service_variant.dart';
import 'package:embed_api/src/model/session_employee_response.dart';
import 'package:embed_api/src/model/session_note_field.dart';
import 'package:embed_api/src/model/session_note_form_response.dart';
import 'package:embed_api/src/model/session_note_request.dart';
import 'package:embed_api/src/model/session_note_response.dart';
import 'package:embed_api/src/model/session_note_template_request.dart';
import 'package:embed_api/src/model/session_note_template_response.dart';
import 'package:embed_api/src/model/session_note_value.dart';
import 'package:embed_api/src/model/session_photo_request.dart';
import 'package:embed_api/src/model/session_photo_response.dart';
import 'package:embed_api/src/model/session_token_response.dart';
import 'package:embed_api/src/model/shift_template_request.dart';
import 'package:embed_api/src/model/shift_template_response.dart';
import 'package:embed_api/src/model/signed_document_response.dart';
import 'package:embed_api/src/model/skip_reason_request.dart';
import 'package:embed_api/src/model/skip_reason_response.dart';
import 'package:embed_api/src/model/skip_reason_update_request.dart';
import 'package:embed_api/src/model/skipped_occurrence.dart';
import 'package:embed_api/src/model/slot_response.dart';
import 'package:embed_api/src/model/special_day_request.dart';
import 'package:embed_api/src/model/special_day_response.dart';
import 'package:embed_api/src/model/step_skip_request.dart';
import 'package:embed_api/src/model/tax_regime_option.dart';
import 'package:embed_api/src/model/tax_type_response.dart';
import 'package:embed_api/src/model/template_content.dart';
import 'package:embed_api/src/model/template_create_request.dart';
import 'package:embed_api/src/model/template_publication_request.dart';
import 'package:embed_api/src/model/template_question.dart';
import 'package:embed_api/src/model/template_response.dart';
import 'package:embed_api/src/model/template_update_request.dart';
import 'package:embed_api/src/model/template_version_response.dart';
import 'package:embed_api/src/model/ticket_delivery_request.dart';
import 'package:embed_api/src/model/ticket_delivery_response.dart';
import 'package:embed_api/src/model/ticket_printer_setup.dart';
import 'package:embed_api/src/model/ticket_whatsapp_request.dart';
import 'package:embed_api/src/model/ticket_whatsapp_response.dart';
import 'package:embed_api/src/model/time_range.dart';
import 'package:embed_api/src/model/treatment_answers.dart';
import 'package:embed_api/src/model/treatment_questions.dart';
import 'package:embed_api/src/model/undecided_deposit_response.dart';
import 'package:embed_api/src/model/visit_answers_response.dart';
import 'package:embed_api/src/model/waitlist_booking_request.dart';
import 'package:embed_api/src/model/waitlist_entry_request.dart';
import 'package:embed_api/src/model/waitlist_entry_response.dart';
import 'package:embed_api/src/model/weekly_opening_hours.dart';
import 'package:embed_api/src/model/work_day_response.dart';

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
        case 'ActivityActor':
          
          
        case 'ActivityPageResponse':
          return ActivityPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActivityResponse':
          return ActivityResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AffectedAppointmentResponse':
          return AffectedAppointmentResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AffectedReason':
          
          
        case 'AgendaChangesResponse':
          return AgendaChangesResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AllergyTestRequest':
          return AllergyTestRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AllergyTestResponse':
          return AllergyTestResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppPlatform':
          
          
        case 'AppVersionPolicyResponse':
          return AppVersionPolicyResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentCancellationCause':
          
          
        case 'AppointmentCancellationRequest':
          return AppointmentCancellationRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentClient':
          return AppointmentClient.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentFlowResponse':
          return AppointmentFlowResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentLineRequest':
          return AppointmentLineRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentLineResponse':
          return AppointmentLineResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentLineStatus':
          
          
        case 'AppointmentNotPerformedRequest':
          return AppointmentNotPerformedRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentOrigin':
          
          
        case 'AppointmentPaymentStatus':
          
          
        case 'AppointmentPhase':
          return AppointmentPhase.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentRequest':
          return AppointmentRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentResponse':
          return AppointmentResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentSlotResponse':
          return AppointmentSlotResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentWarning':
          return AppointmentWarning.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentWarningCode':
          
          
        case 'AttendanceIncidentResponse':
          return AttendanceIncidentResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AttendanceIncidentType':
          
          
        case 'AuthorizationDecision':
          
          
        case 'AuthorizationType':
          
          
        case 'AvailabilityLineQuote':
          return AvailabilityLineQuote.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AvailabilityLineRequest':
          return AvailabilityLineRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AvailabilityRequest':
          return AvailabilityRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AvailabilityResponse':
          return AvailabilityResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AwaitingConsentResponse':
          return AwaitingConsentResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseCatalogAdoptionRequest':
          return BaseCatalogAdoptionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseCatalogAdoptionRequestServicesInner':
          return BaseCatalogAdoptionRequestServicesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseCatalogAdoptionResponse':
          return BaseCatalogAdoptionResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseServiceResponse':
          return BaseServiceResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BaseTemplateResponse':
          return BaseTemplateResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BookingRules':
          return BookingRules.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BranchDayResponse':
          return BranchDayResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BranchDayStatus':
          
          
        case 'BranchHolidayDecisionRequest':
          return BranchHolidayDecisionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BranchHolidayResponse':
          return BranchHolidayResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BranchResponse':
          return BranchResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BranchUpdateRequest':
          return BranchUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BusinessData':
          return BusinessData.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BusinessDataOptions':
          return BusinessDataOptions.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BuyerDocumentTypeOption':
          return BuyerDocumentTypeOption.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashBreakdown':
          return CashBreakdown.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashClosingRequest':
          return CashClosingRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashMethodTotal':
          return CashMethodTotal.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashMovementRequest':
          return CashMovementRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashMovementResponse':
          return CashMovementResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashMovementType':
          
          
        case 'CashOpeningRequest':
          return CashOpeningRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashRules':
          return CashRules.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashSaleEntry':
          return CashSaleEntry.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashSessionResponse':
          return CashSessionResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashSessionSummary':
          return CashSessionSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CategoryCreateRequest':
          return CategoryCreateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CategoryKind':
          
          
        case 'CategoryResponse':
          return CategoryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CategoryUpdateRequest':
          return CategoryUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterLogoRequest':
          return CenterLogoRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CenterTypeOption':
          return CenterTypeOption.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientAlertRequest':
          return ClientAlertRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientAlertResponse':
          return ClientAlertResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientAlertType':
          
          
        case 'ClientAttendanceResponse':
          return ClientAttendanceResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientAuthorizationRequest':
          return ClientAuthorizationRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientAuthorizationResponse':
          return ClientAuthorizationResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientBookingResponse':
          return ClientBookingResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientCreditResponse':
          return ClientCreditResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientDocumentTypeResponse':
          return ClientDocumentTypeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientFiscalData':
          return ClientFiscalData.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientImportConfirmationRequest':
          return ClientImportConfirmationRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientImportRequest':
          return ClientImportRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientImportResponse':
          return ClientImportResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientImportRowResponse':
          return ClientImportRowResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientImportRowStatus':
          
          
        case 'ClientImportStatus':
          
          
        case 'ClientMergeRequest':
          return ClientMergeRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientModeResponse':
          return ClientModeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientPageResponse':
          return ClientPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientRegistrationLevel':
          
          
        case 'ClientRequest':
          return ClientRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientResponse':
          return ClientResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientStatus':
          
          
        case 'ClientSummaryResponse':
          return ClientSummaryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientTagRequest':
          return ClientTagRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientTagResponse':
          return ClientTagResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientTermOption':
          return ClientTermOption.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientVisitResponse':
          return ClientVisitResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientVisitService':
          return ClientVisitService.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClientVisitStatus':
          
          
        case 'ClientVisitsResponse':
          return ClientVisitsResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClinicalAccessPageResponse':
          return ClinicalAccessPageResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClinicalAccessResponse':
          return ClinicalAccessResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClinicalQuestionnaire':
          return ClinicalQuestionnaire.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClinicalRecordResponse':
          return ClinicalRecordResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClinicalResource':
          
          
        case 'ClinicalRules':
          return ClinicalRules.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClinicalSummaryResponse':
          return ClinicalSummaryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClosureCreateRequest':
          return ClosureCreateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClosureResponse':
          return ClosureResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConsentCover':
          return ConsentCover.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConsentForm':
          return ConsentForm.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConsentSignatureRequest':
          return ConsentSignatureRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConsentValidityRequest':
          return ConsentValidityRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreditMovementResponse':
          return CreditMovementResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreditOrigin':
          
          
        case 'CreditRefundRequest':
          return CreditRefundRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DataExportResponse':
          return DataExportResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DataExportScope':
          
          
        case 'DayHoursSlot':
          return DayHoursSlot.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DayReviewItemResponse':
          return DayReviewItemResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DayReviewPending':
          
          
        case 'DepositAppointmentEnding':
          
          
        case 'DepositDeadlineRequest':
          return DepositDeadlineRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DepositResponse':
          return DepositResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DepositStatus':
          
          
        case 'DepositType':
          
          
        case 'DeviceLinkRequest':
          return DeviceLinkRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeviceLinkResponse':
          return DeviceLinkResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeviceResponse':
          return DeviceResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeviceStatus':
          
          
        case 'DeviceType':
          
          
        case 'Discount':
          return Discount.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DiscountType':
          
          
        case 'EmployeeBlockRequest':
          return EmployeeBlockRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EmployeeBlockResponse':
          return EmployeeBlockResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EmployeeCreateRequest':
          return EmployeeCreateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EmployeeLevelRequest':
          return EmployeeLevelRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EmployeeLevelResponse':
          return EmployeeLevelResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EmployeePinRequest':
          return EmployeePinRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EmployeeResponse':
          return EmployeeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EmployeeRole':
          
          
        case 'EmployeeServicesRequest':
          return EmployeeServicesRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EmployeeServicesResponse':
          return EmployeeServicesResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EmployeeUpdateRequest':
          return EmployeeUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EquipmentRequest':
          return EquipmentRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EquipmentResponse':
          return EquipmentResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FieldError':
          return FieldError.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FiscalDocumentKind':
          
          
        case 'FiscalDocumentResponse':
          return FiscalDocumentResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FiscalDocumentStatus':
          
          
        case 'FlowAuthorizationRequest':
          return FlowAuthorizationRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FlowLine':
          return FlowLine.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FlowStep':
          return FlowStep.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FlowStepActor':
          
          
        case 'FlowStepStatus':
          
          
        case 'FlowStepType':
          
          
        case 'GuardianSignature':
          return GuardianSignature.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HandoverLeftResponse':
          return HandoverLeftResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HandoverRequest':
          return HandoverRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HandoverResponse':
          return HandoverResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HandoverSummaryResponse':
          return HandoverSummaryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HealthQuestionnaireRequest':
          return HealthQuestionnaireRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'IncidentJustificationRequest':
          return IncidentJustificationRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LateCancellationPolicy':
          
          
        case 'LevelPrice':
          return LevelPrice.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LineNotPerformedRequest':
          return LineNotPerformedRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LineStartRequest':
          return LineStartRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessageChannel':
          
          
        case 'MessageKind':
          
          
        case 'MessageTemplateRequest':
          return MessageTemplateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessageTemplateResponse':
          return MessageTemplateResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NoShowDepositType':
          
          
        case 'NoteFieldType':
          
          
        case 'OfflineActionRequest':
          return OfflineActionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OfflineActionResult':
          return OfflineActionResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OfflineActionType':
          
          
        case 'OfflineSyncRequest':
          return OfflineSyncRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OfflineSyncResponse':
          return OfflineSyncResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OnboardingResponse':
          return OnboardingResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OnboardingStep':
          
          
        case 'OnboardingStepMarkRequest':
          return OnboardingStepMarkRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OnboardingStepResponse':
          return OnboardingStepResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OnboardingStepStatus':
          
          
        case 'OpeningHoursSlot':
          return OpeningHoursSlot.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OwnCenterModule':
          
          
        case 'OwnCenterResponse':
          return OwnCenterResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OwnCenterStatus':
          
          
        case 'PageMetadata':
          return PageMetadata.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PaymentDirection':
          
          
        case 'PaymentMethodFeeRequest':
          return PaymentMethodFeeRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PaymentMethodKind':
          
          
        case 'PaymentMethodOrderRequest':
          return PaymentMethodOrderRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PaymentMethodResponse':
          return PaymentMethodResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PaymentMethodUpdateRequest':
          return PaymentMethodUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PendingChargeResponse':
          return PendingChargeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PhaseType':
          
          
        case 'PhotoMoment':
          
          
        case 'PhotosPolicy':
          
          
        case 'PinChangeRequest':
          return PinChangeRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PinEmployeeResponse':
          return PinEmployeeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PinLoginRequest':
          return PinLoginRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PinScreenResponse':
          return PinScreenResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PriceSource':
          
          
        case 'ProblemDetail':
          return ProblemDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductRequest':
          return ProductRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductResponse':
          return ProductResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProfessionalPrice':
          return ProfessionalPrice.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProfessionalResponse':
          return ProfessionalResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'QuestionType':
          
          
        case 'QuestionnaireAnswer':
          return QuestionnaireAnswer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'QuestionnaireAnswersKind':
          
          
        case 'QuestionnaireForm':
          return QuestionnaireForm.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'QuestionnaireMode':
          
          
        case 'QuestionnaireState':
          
          
        case 'QuickSaleRequest':
          return QuickSaleRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RecurringAppointmentRequest':
          return RecurringAppointmentRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RecurringAppointmentResponse':
          return RecurringAppointmentResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RefundRequest':
          return RefundRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RegistrationLevel':
          
          
        case 'ReminderResponse':
          return ReminderResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReportBlock':
          
          
        case 'ReportColumn':
          return ReportColumn.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReportMetric':
          return ReportMetric.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReportPeriod':
          return ReportPeriod.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReportResponse':
          return ReportResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReportSpan':
          
          
        case 'ReportTable':
          return ReportTable.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReportUnit':
          
          
        case 'RescheduleNoticeResponse':
          return RescheduleNoticeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ResourceBlockCreateRequest':
          return ResourceBlockCreateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ResourceBlockResponse':
          return ResourceBlockResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ResourceType':
          
          
        case 'RoomRequest':
          return RoomRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RoomResponse':
          return RoomResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleClient':
          return SaleClient.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleClientRequest':
          return SaleClientRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleDocumentOptionsResponse':
          return SaleDocumentOptionsResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleDocumentRequest':
          return SaleDocumentRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleDocumentTypeOption':
          return SaleDocumentTypeOption.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleExtraServiceRequest':
          return SaleExtraServiceRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleKind':
          
          
        case 'SaleLineResponse':
          return SaleLineResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleLineType':
          
          
        case 'SalePaymentItem':
          return SalePaymentItem.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SalePaymentRequest':
          return SalePaymentRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SalePaymentResponse':
          return SalePaymentResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleProductLine':
          return SaleProductLine.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleRefundLineResponse':
          return SaleRefundLineResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleRefundRequest':
          return SaleRefundRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleRefundResponse':
          return SaleRefundResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleResponse':
          return SaleResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleServiceDiscount':
          return SaleServiceDiscount.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleStatus':
          
          
        case 'SaleUpdateRequest':
          return SaleUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SaleVoidRequest':
          return SaleVoidRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ScheduleExceptionRequest':
          return ScheduleExceptionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ScheduleExceptionResponse':
          return ScheduleExceptionResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ScheduleExceptionType':
          
          
        case 'SchedulePatternDay':
          return SchedulePatternDay.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SchedulePatternRequest':
          return SchedulePatternRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SchedulePatternResponse':
          return SchedulePatternResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ScreenLockRequest':
          return ScreenLockRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServicePhase':
          return ServicePhase.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServiceRequest':
          return ServiceRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServiceResponse':
          return ServiceResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServiceSummaryResponse':
          return ServiceSummaryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServiceVariant':
          return ServiceVariant.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionEmployeeResponse':
          return SessionEmployeeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionNoteField':
          return SessionNoteField.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionNoteFormResponse':
          return SessionNoteFormResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionNoteRequest':
          return SessionNoteRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionNoteResponse':
          return SessionNoteResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionNoteTemplateRequest':
          return SessionNoteTemplateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionNoteTemplateResponse':
          return SessionNoteTemplateResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionNoteValue':
          return SessionNoteValue.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionPhotoRequest':
          return SessionPhotoRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionPhotoResponse':
          return SessionPhotoResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionTokenResponse':
          return SessionTokenResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ShiftTemplateRequest':
          return ShiftTemplateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ShiftTemplateResponse':
          return ShiftTemplateResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SignedDocumentResponse':
          return SignedDocumentResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SignedDocumentType':
          
          
        case 'SkipReasonRequest':
          return SkipReasonRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SkipReasonResponse':
          return SkipReasonResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SkipReasonUpdateRequest':
          return SkipReasonUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SkippedOccurrence':
          return SkippedOccurrence.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SlotResponse':
          return SlotResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SpecialDayRequest':
          return SpecialDayRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SpecialDayResponse':
          return SpecialDayResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StepSkipRequest':
          return StepSkipRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TaxRegimeOption':
          return TaxRegimeOption.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TaxTypeResponse':
          return TaxTypeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateContent':
          return TemplateContent.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateCreateRequest':
          return TemplateCreateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateOrigin':
          
          
        case 'TemplatePublicationRequest':
          return TemplatePublicationRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateQuestion':
          return TemplateQuestion.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateResponse':
          return TemplateResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateType':
          
          
        case 'TemplateUpdateRequest':
          return TemplateUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateVersionResponse':
          return TemplateVersionResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TicketDeliveryRequest':
          return TicketDeliveryRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TicketDeliveryResponse':
          return TicketDeliveryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TicketFormat':
          
          
        case 'TicketPaper':
          
          
        case 'TicketPrinterSetup':
          return TicketPrinterSetup.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TicketWhatsappRequest':
          return TicketWhatsappRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TicketWhatsappResponse':
          return TicketWhatsappResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TimeRange':
          return TimeRange.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TreatmentAnswers':
          return TreatmentAnswers.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TreatmentQuestions':
          return TreatmentQuestions.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UndecidedDepositResponse':
          return UndecidedDepositResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VisitAnswersResponse':
          return VisitAnswersResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VisitStatus':
          
          
        case 'WaitlistBookingRequest':
          return WaitlistBookingRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistEntryRequest':
          return WaitlistEntryRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistEntryResponse':
          return WaitlistEntryResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistStatus':
          
          
        case 'WeeklyOpeningHours':
          return WeeklyOpeningHours.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WorkDayResponse':
          return WorkDayResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WorkDayStatus':
          
          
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