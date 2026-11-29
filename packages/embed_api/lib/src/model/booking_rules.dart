//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/no_show_deposit_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'booking_rules.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BookingRules {
  /// Returns a new [BookingRules] instance.
  BookingRules({

    required  this.slotMinutes,

    required  this.lateCancellationHours,

    required  this.depositHoldHours,

    required  this.noShowRuleEnabled,

     this.noShowRuleCount,

     this.noShowRuleMonths,

     this.noShowDepositType,

     this.noShowDepositValue,

     this.remindersEnabled = true,

     this.reminderSendTime = '10:00',
  });

      /// Paso de la rejilla de la agenda, en minutos. Vale 5, 10, 15, 20, 30 o 60. Los huecos que se proponen van sobre ella. 
          // minimum: 5
          // maximum: 60
  @JsonKey(
    
    name: r'slotMinutes',
    required: true,
    includeIfNull: false,
  )


  final int slotMinutes;



      /// Antelacion minima para cancelar o reprogramar sin que cuente como falta
          // minimum: 0
          // maximum: 720
  @JsonKey(
    
    name: r'lateCancellationHours',
    required: true,
    includeIfNull: false,
  )


  final int lateCancellationHours;



      /// Horas que se guarda el hueco de una cita pendiente de adelanto
          // minimum: 1
          // maximum: 720
  @JsonKey(
    
    name: r'depositHoldHours',
    required: true,
    includeIfNull: false,
  )


  final int depositHoldHours;



      /// Regla de adelanto por faltas. Activa, exige adelanto a la clienta que la cumple aunque el servicio no lo pida. Para activarla hacen falta sus cuatro datos. 
  @JsonKey(
    
    name: r'noShowRuleEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool noShowRuleEnabled;



      /// Faltas no justificadas que activan la regla
          // minimum: 1
  @JsonKey(
    
    name: r'noShowRuleCount',
    required: false,
    includeIfNull: false,
  )


  final int? noShowRuleCount;



      /// Periodo reciente, en meses, en el que se cuentan
          // minimum: 1
          // maximum: 60
  @JsonKey(
    
    name: r'noShowRuleMonths',
    required: false,
    includeIfNull: false,
  )


  final int? noShowRuleMonths;



  @JsonKey(
    
    name: r'noShowDepositType',
    required: false,
    includeIfNull: false,
  )


  final NoShowDepositType? noShowDepositType;



      /// Importe si FIXED; porcentaje hasta 100 si PERCENT
  @JsonKey(
    
    name: r'noShowDepositValue',
    required: false,
    includeIfNull: false,
  )


  final num? noShowDepositValue;



      /// El centro recuerda sus citas a las clientas la vispera
  @JsonKey(
    defaultValue: true,
    name: r'remindersEnabled',
    required: false,
    includeIfNull: false,
  )


  final bool? remindersEnabled;



      /// Hora local a la que sale el email de recordatorio, el dia anterior a la cita
  @JsonKey(
    defaultValue: '10:00',
    name: r'reminderSendTime',
    required: false,
    includeIfNull: false,
  )


  final String? reminderSendTime;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BookingRules &&
      other.slotMinutes == slotMinutes &&
      other.lateCancellationHours == lateCancellationHours &&
      other.depositHoldHours == depositHoldHours &&
      other.noShowRuleEnabled == noShowRuleEnabled &&
      other.noShowRuleCount == noShowRuleCount &&
      other.noShowRuleMonths == noShowRuleMonths &&
      other.noShowDepositType == noShowDepositType &&
      other.noShowDepositValue == noShowDepositValue &&
      other.remindersEnabled == remindersEnabled &&
      other.reminderSendTime == reminderSendTime;

    @override
    int get hashCode =>
        slotMinutes.hashCode +
        lateCancellationHours.hashCode +
        depositHoldHours.hashCode +
        noShowRuleEnabled.hashCode +
        noShowRuleCount.hashCode +
        noShowRuleMonths.hashCode +
        noShowDepositType.hashCode +
        noShowDepositValue.hashCode +
        remindersEnabled.hashCode +
        reminderSendTime.hashCode;

  factory BookingRules.fromJson(Map<String, dynamic> json) => _$BookingRulesFromJson(json);

  Map<String, dynamic> toJson() => _$BookingRulesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

