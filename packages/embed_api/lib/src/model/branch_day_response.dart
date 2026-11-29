//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/day_hours_slot.dart';
import 'package:embed_api/src/model/branch_day_status.dart';
import 'package:json_annotation/json_annotation.dart';

part 'branch_day_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BranchDayResponse {
  /// Returns a new [BranchDayResponse] instance.
  BranchDayResponse({

    required  this.date,

    required  this.status,

    required  this.slots,

    required  this.ownHours,

     this.occasion,
  });

  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: false,
  )


  final String date;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final BranchDayStatus status;



      /// Los tramos en los que abre, en orden. Vacio si no abre.
  @JsonKey(
    
    name: r'slots',
    required: true,
    includeIfNull: false,
  )


  final List<DayHoursSlot> slots;



      /// Abre con un horario propio de esa fecha, y no con el de su dia de la semana
  @JsonKey(
    
    name: r'ownHours',
    required: true,
    includeIfNull: false,
  )


  final bool ownHours;



      /// Como se llama lo que ese dia tiene de particular: el motivo del cierre, el del horario propio o el nombre del feriado, abra o no. No viene en un dia corriente ni si no se le dio motivo. 
  @JsonKey(
    
    name: r'occasion',
    required: false,
    includeIfNull: false,
  )


  final String? occasion;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BranchDayResponse &&
      other.date == date &&
      other.status == status &&
      other.slots == slots &&
      other.ownHours == ownHours &&
      other.occasion == occasion;

    @override
    int get hashCode =>
        date.hashCode +
        status.hashCode +
        slots.hashCode +
        ownHours.hashCode +
        occasion.hashCode;

  factory BranchDayResponse.fromJson(Map<String, dynamic> json) => _$BranchDayResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BranchDayResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

