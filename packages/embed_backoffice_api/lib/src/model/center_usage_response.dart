//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'center_usage_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterUsageResponse {
  /// Returns a new [CenterUsageResponse] instance.
  CenterUsageResponse({

    required  this.centerId,

    required  this.users,

    required  this.activeDevices,

    required  this.monthStart,

    required  this.appointments,

    required  this.sales,

    required  this.salesAmount,

    required  this.currency,
  });

  @JsonKey(
    
    name: r'centerId',
    required: true,
    includeIfNull: false,
  )


  final String centerId;



      /// Empleados en activo
  @JsonKey(
    
    name: r'users',
    required: true,
    includeIfNull: false,
  )


  final int users;



      /// Tablets y navegadores vinculados
  @JsonKey(
    
    name: r'activeDevices',
    required: true,
    includeIfNull: false,
  )


  final int activeDevices;



      /// Primer dia del mes que se cuenta, en la hora local de la sede
  @JsonKey(
    
    name: r'monthStart',
    required: true,
    includeIfNull: false,
  )


  final String monthStart;



      /// Citas del mes que no se cancelaron ni se quedaron sin presentarse
  @JsonKey(
    
    name: r'appointments',
    required: true,
    includeIfNull: false,
  )


  final int appointments;



      /// Ventas cobradas en el mes, sin contar el cobro de adelantos
  @JsonKey(
    
    name: r'sales',
    required: true,
    includeIfNull: false,
  )


  final int sales;



  @JsonKey(
    
    name: r'salesAmount',
    required: true,
    includeIfNull: false,
  )


  final num salesAmount;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterUsageResponse &&
      other.centerId == centerId &&
      other.users == users &&
      other.activeDevices == activeDevices &&
      other.monthStart == monthStart &&
      other.appointments == appointments &&
      other.sales == sales &&
      other.salesAmount == salesAmount &&
      other.currency == currency;

    @override
    int get hashCode =>
        centerId.hashCode +
        users.hashCode +
        activeDevices.hashCode +
        monthStart.hashCode +
        appointments.hashCode +
        sales.hashCode +
        salesAmount.hashCode +
        currency.hashCode;

  factory CenterUsageResponse.fromJson(Map<String, dynamic> json) => _$CenterUsageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CenterUsageResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

