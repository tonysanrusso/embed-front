//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_warning_code.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_warning.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentWarning {
  /// Returns a new [AppointmentWarning] instance.
  AppointmentWarning({

    required  this.code,

    required  this.lineId,

    required  this.message,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final AppointmentWarningCode code;



      /// El servicio de la cita al que se refiere
  @JsonKey(
    
    name: r'lineId',
    required: true,
    includeIfNull: false,
  )


  final String lineId;



  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentWarning &&
      other.code == code &&
      other.lineId == lineId &&
      other.message == message;

    @override
    int get hashCode =>
        code.hashCode +
        lineId.hashCode +
        message.hashCode;

  factory AppointmentWarning.fromJson(Map<String, dynamic> json) => _$AppointmentWarningFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentWarningToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

