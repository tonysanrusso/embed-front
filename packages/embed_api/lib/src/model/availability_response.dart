//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_slot_response.dart';
import 'package:embed_api/src/model/client_booking_response.dart';
import 'package:embed_api/src/model/availability_line_quote.dart';
import 'package:json_annotation/json_annotation.dart';

part 'availability_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AvailabilityResponse {
  /// Returns a new [AvailabilityResponse] instance.
  AvailabilityResponse({

    required  this.currency,

    required  this.totalAmount,

    required  this.startsNow,

    required  this.walkInMaxWaitMinutes,

    required  this.depositRequired,

    required  this.depositHoldHours,

    required  this.lines,

    required  this.slots,

    required  this.clientBookings,
  });

  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'totalAmount',
    required: true,
    includeIfNull: false,
  )


  final num totalAmount;



      /// Con `fromNow`: la cita cabe empezando en este mismo minuto, y ese es el primer hueco de `slots`. Si no, la clienta tendria que esperar al primero que haya. 
  @JsonKey(
    
    name: r'startsNow',
    required: true,
    includeIfNull: false,
  )


  final bool startsNow;



      /// Lo que una atencion sin cita puede separarse de este momento, en minutos: con `fromNow`, ninguna hora de `slots` empieza mas tarde. 
  @JsonKey(
    
    name: r'walkInMaxWaitMinutes',
    required: true,
    includeIfNull: false,
  )


  final int walkInMaxWaitMinutes;



      /// Adelanto que la cita pediria al reservarla. Cero si no pide.
  @JsonKey(
    
    name: r'depositRequired',
    required: true,
    includeIfNull: false,
  )


  final num depositRequired;



      /// Horas que el centro guarda el hueco de una cita a la espera de su adelanto
  @JsonKey(
    
    name: r'depositHoldHours',
    required: true,
    includeIfNull: false,
  )


  final int depositHoldHours;



      /// Precio y duracion de cada servicio, en el orden en que se pidieron
  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<AvailabilityLineQuote> lines;



      /// Vacia si ese dia la cita no cabe a ninguna hora
  @JsonKey(
    
    name: r'slots',
    required: true,
    includeIfNull: false,
  )


  final List<AppointmentSlotResponse> slots;



      /// Las otras citas que la clienta ya tiene ese dia, sin la que se esta cambiando, con sus servicios por hacer o hechos: los no realizados no cuentan, y una cita sin ninguno no sale. Una hora que se cruce con alguna no se impide (dos servicios a la vez, con dos personas), pero conviene avisar: puede ser una cita repetida. Vacia sin clienta. 
  @JsonKey(
    
    name: r'clientBookings',
    required: true,
    includeIfNull: false,
  )


  final List<ClientBookingResponse> clientBookings;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AvailabilityResponse &&
      other.currency == currency &&
      other.totalAmount == totalAmount &&
      other.startsNow == startsNow &&
      other.walkInMaxWaitMinutes == walkInMaxWaitMinutes &&
      other.depositRequired == depositRequired &&
      other.depositHoldHours == depositHoldHours &&
      other.lines == lines &&
      other.slots == slots &&
      other.clientBookings == clientBookings;

    @override
    int get hashCode =>
        currency.hashCode +
        totalAmount.hashCode +
        startsNow.hashCode +
        walkInMaxWaitMinutes.hashCode +
        depositRequired.hashCode +
        depositHoldHours.hashCode +
        lines.hashCode +
        slots.hashCode +
        clientBookings.hashCode;

  factory AvailabilityResponse.fromJson(Map<String, dynamic> json) => _$AvailabilityResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AvailabilityResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

