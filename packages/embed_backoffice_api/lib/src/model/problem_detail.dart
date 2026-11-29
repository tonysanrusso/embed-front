//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/field_error.dart';
import 'package:json_annotation/json_annotation.dart';

part 'problem_detail.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProblemDetail {
  /// Returns a new [ProblemDetail] instance.
  ProblemDetail({

     this.type,

     this.title,

     this.status,

     this.detail,

     this.instance,

     this.code,

     this.timestamp,

     this.correlationId,

     this.fieldErrors,
  });

  @JsonKey(
    
    name: r'type',
    required: false,
    includeIfNull: false,
  )


  final String? type;



  @JsonKey(
    
    name: r'title',
    required: false,
    includeIfNull: false,
  )


  final String? title;



  @JsonKey(
    
    name: r'status',
    required: false,
    includeIfNull: false,
  )


  final int? status;



  @JsonKey(
    
    name: r'detail',
    required: false,
    includeIfNull: false,
  )


  final String? detail;



  @JsonKey(
    
    name: r'instance',
    required: false,
    includeIfNull: false,
  )


  final String? instance;



      /// Codigo de error. Es sobre lo que ramifica el cliente, no sobre el status. Los `ERR-CORE-NNN` son transversales; el resto estan en la tabla de cada API. 
  @JsonKey(
    
    name: r'code',
    required: false,
    includeIfNull: false,
  )


  final String? code;



  @JsonKey(
    
    name: r'timestamp',
    required: false,
    includeIfNull: false,
  )


  final DateTime? timestamp;



      /// Identificador de la peticion. Es el valor de la cabecera X-Correlation-Id y aparece en los logs.
  @JsonKey(
    
    name: r'correlationId',
    required: false,
    includeIfNull: false,
  )


  final String? correlationId;



      /// Solo en errores de validacion
  @JsonKey(
    
    name: r'fieldErrors',
    required: false,
    includeIfNull: false,
  )


  final List<FieldError>? fieldErrors;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProblemDetail &&
      other.type == type &&
      other.title == title &&
      other.status == status &&
      other.detail == detail &&
      other.instance == instance &&
      other.code == code &&
      other.timestamp == timestamp &&
      other.correlationId == correlationId &&
      other.fieldErrors == fieldErrors;

    @override
    int get hashCode =>
        type.hashCode +
        title.hashCode +
        status.hashCode +
        detail.hashCode +
        instance.hashCode +
        code.hashCode +
        timestamp.hashCode +
        correlationId.hashCode +
        fieldErrors.hashCode;

  factory ProblemDetail.fromJson(Map<String, dynamic> json) => _$ProblemDetailFromJson(json);

  Map<String, dynamic> toJson() => _$ProblemDetailToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

