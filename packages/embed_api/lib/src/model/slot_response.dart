//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'slot_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SlotResponse {
  /// Returns a new [SlotResponse] instance.
  SlotResponse({

    required  this.startsAt,

    required  this.endsAt,

    required  this.professionalId,

     this.roomId,

     this.roomName,
  });

  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



      /// Fin del servicio, sin la limpieza
  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime endsAt;



  @JsonKey(
    
    name: r'professionalId',
    required: true,
    includeIfNull: false,
  )


  final String professionalId;



      /// Cabina libre que se propone. Falta si el servicio no usa cabina.
  @JsonKey(
    
    name: r'roomId',
    required: false,
    includeIfNull: false,
  )


  final String? roomId;



      /// Como se llama ese espacio, para decirlo al elegir la hora
  @JsonKey(
    
    name: r'roomName',
    required: false,
    includeIfNull: false,
  )


  final String? roomName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SlotResponse &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.professionalId == professionalId &&
      other.roomId == roomId &&
      other.roomName == roomName;

    @override
    int get hashCode =>
        startsAt.hashCode +
        endsAt.hashCode +
        professionalId.hashCode +
        roomId.hashCode +
        roomName.hashCode;

  factory SlotResponse.fromJson(Map<String, dynamic> json) => _$SlotResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SlotResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

