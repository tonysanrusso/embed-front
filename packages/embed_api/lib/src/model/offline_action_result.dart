//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'offline_action_result.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OfflineActionResult {
  /// Returns a new [OfflineActionResult] instance.
  OfflineActionResult({

    required  this.id,

    required  this.status,

     this.errorCode,

     this.errorMessage,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// APPLIED: se aplico, o ya estaba hecho desde otra tablet. REJECTED: no pudo aplicarse; la app avisa. 
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final OfflineActionResultStatusEnum status;



      /// Codigo del motivo si no pudo aplicarse; los de la tabla de errores
  @JsonKey(
    
    name: r'errorCode',
    required: false,
    includeIfNull: false,
  )


  final String? errorCode;



      /// El motivo, para mostrarlo en la tablet
  @JsonKey(
    
    name: r'errorMessage',
    required: false,
    includeIfNull: false,
  )


  final String? errorMessage;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OfflineActionResult &&
      other.id == id &&
      other.status == status &&
      other.errorCode == errorCode &&
      other.errorMessage == errorMessage;

    @override
    int get hashCode =>
        id.hashCode +
        status.hashCode +
        errorCode.hashCode +
        errorMessage.hashCode;

  factory OfflineActionResult.fromJson(Map<String, dynamic> json) => _$OfflineActionResultFromJson(json);

  Map<String, dynamic> toJson() => _$OfflineActionResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// APPLIED: se aplico, o ya estaba hecho desde otra tablet. REJECTED: no pudo aplicarse; la app avisa. 
enum OfflineActionResultStatusEnum {
@JsonValue(r'APPLIED')
APPLIED(r'APPLIED'),
@JsonValue(r'REJECTED')
REJECTED(r'REJECTED');

const OfflineActionResultStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


